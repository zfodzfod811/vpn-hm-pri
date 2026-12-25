package com.vpnhmpri.vpn_hm_pri.worker

import android.content.Context
import android.os.Handler
import android.os.Looper
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import com.vpnhmpri.vpn_hm_pri.vpn.SecurePrefsStore
import io.flutter.plugin.common.EventChannel
import okhttp3.CertificatePinner
import okhttp3.ConnectionSpec
import okhttp3.HttpUrl.Companion.toHttpUrlOrNull
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.TlsVersion
import java.security.MessageDigest
import java.util.concurrent.TimeUnit

/**
 * Thread-safe bridge pushing background GitHub subscription update notifications
 * directly to Flutter via `EventChannel("com.vpnhmpri.vpn_hm_pri/sync_events")`.
 */
object SubscriptionEventBus {
    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile
    private var sink: EventChannel.EventSink? = null

    fun attach(eventSink: EventChannel.EventSink?) {
        sink = eventSink
    }

    fun detach() {
        sink = null
    }

    fun emitUpdated(
        status: String,
        updatedAtMs: Long,
        etag: String? = null,
        sha256Hex: String? = null,
    ) {
        val payload = mapOf(
            "status" to status,
            "updatedAtMs" to updatedAtMs,
            "etag" to etag,
            "sha256Hex" to sha256Hex,
        )
        mainHandler.post {
            sink?.success(payload)
        }
    }
}

/**
 * Event-driven & scheduled GitHub-backed subscription worker powered by WorkManager.
 *
 * Capabilities:
 * - Conditional HTTP requests (`If-None-Match` with `ETag`, `If-Modified-Since` with `Last-Modified`).
 * - Handles `304 Not Modified` with zero unnecessary parsing or cache writes.
 * - TLS 1.2 / 1.3 only + optional SPKI SHA-256 `CertificatePinner` + strict 2 MB payload cap.
 * - Computes & verifies SHA-256 checksum (constant-time compare if `X-Checksum-SHA256` header present).
 * - Atomic update into `EncryptedSharedPreferences` and live notification to Flutter via [SubscriptionEventBus].
 * - Optional FCM/WebPush silent data wake-up calls [enqueueImmediateSync] without trusting push payloads.
 */
class SubscriptionSyncWorker(
    appContext: Context,
    params: WorkerParameters,
) : CoroutineWorker(appContext, params) {

    override suspend fun doWork(): Result {
        val prefs = SecurePrefsStore(applicationContext)
        val rawUrl = prefs.getSubscriptionUrl() ?: return Result.success()
        val parsedUrl = rawUrl.toHttpUrlOrNull() ?: return Result.failure()

        if (!parsedUrl.isHttps) {
            return Result.failure()
        }

        return try {
            val client = buildHardenedClient(
                host = parsedUrl.host,
                pinSha256 = prefs.getSubscriptionCertPin().orEmpty(),
            )

            val requestBuilder = Request.Builder()
                .url(parsedUrl)
                .header("Accept", "application/json")
                .header("User-Agent", "VPN-HM-PRI/1.0")
                .header("Cache-Control", "no-cache")
                .get()

            prefs.getSubscriptionEtag()?.takeIf { it.isNotBlank() }?.let {
                requestBuilder.header("If-None-Match", it)
            }
            prefs.getSubscriptionLastModified()?.takeIf { it.isNotBlank() }?.let {
                requestBuilder.header("If-Modified-Since", it)
            }

            client.newCall(requestBuilder.build()).execute().use { response ->
                val nowMs = System.currentTimeMillis()

                // Unchanged repository content — save battery & bandwidth.
                if (response.code == 304) {
                    prefs.touchSubscriptionSyncTimestamp(nowMs)
                    SubscriptionEventBus.emitUpdated("not_modified", nowMs)
                    return Result.success()
                }

                if (!response.isSuccessful) {
                    return Result.retry()
                }

                val body = response.body ?: return Result.retry()
                if (body.contentLength() > MAX_PAYLOAD_BYTES) {
                    return Result.failure()
                }

                val bytes = body.bytes()
                if (bytes.isEmpty() || bytes.size > MAX_PAYLOAD_BYTES) {
                    return Result.failure()
                }

                val computedSha = sha256Hex(bytes)
                val headerSha = response.header("X-Checksum-SHA256")
                    ?.trim()
                    ?.lowercase()
                    ?.removePrefix("sha256:")
                    ?.removePrefix("sha256/")

                if (!headerSha.isNullOrBlank() &&
                    !MessageDigest.isEqual(computedSha.toByteArray(), headerSha.toByteArray())
                ) {
                    SubscriptionEventBus.emitUpdated("checksum_mismatch", nowMs)
                    return Result.failure()
                }

                val previousSha = prefs.getSubscriptionSha256()
                if (computedSha == previousSha) {
                    prefs.touchSubscriptionSyncTimestamp(nowMs)
                    SubscriptionEventBus.emitUpdated("not_modified", nowMs, sha256Hex = computedSha)
                    return Result.success()
                }

                val text = String(bytes, Charsets.UTF_8)
                val etag = response.header("ETag")
                val lastModified = response.header("Last-Modified")

                prefs.saveCachedSubscriptionPayload(
                    payload = text,
                    timestampMs = nowMs,
                    etag = etag,
                    lastModified = lastModified,
                    sha256Hex = computedSha,
                )
                SubscriptionEventBus.emitUpdated(
                    status = "updated",
                    updatedAtMs = nowMs,
                    etag = etag,
                    sha256Hex = computedSha,
                )
                Result.success()
            }
        } catch (_: Exception) {
            Result.retry()
        }
    }

    private fun buildHardenedClient(host: String, pinSha256: String): OkHttpClient {
        val modernTls = ConnectionSpec.Builder(ConnectionSpec.MODERN_TLS)
            .tlsVersions(TlsVersion.TLS_1_3, TlsVersion.TLS_1_2)
            .build()

        val builder = OkHttpClient.Builder()
            .connectionSpecs(listOf(modernTls))
            .followRedirects(true)
            .followSslRedirects(false)
            .connectTimeout(15, TimeUnit.SECONDS)
            .readTimeout(20, TimeUnit.SECONDS)
            .retryOnConnectionFailure(true)

        if (pinSha256.startsWith("sha256/")) {
            val pinner = CertificatePinner.Builder()
                .add(host, pinSha256)
                .build()
            builder.certificatePinner(pinner)
        }

        return builder.build()
    }

    private fun sha256Hex(bytes: ByteArray): String {
        val digest = MessageDigest.getInstance("SHA-256").digest(bytes)
        return digest.joinToString("") { "%02x".format(it) }
    }

    companion object {
        private const val UNIQUE_WORK_NAME = "vpn_hm_pri_sub_sync"
        private const val UNIQUE_NOW_WORK_NAME = "vpn_hm_pri_sub_sync_now"
        private const val MAX_PAYLOAD_BYTES = 2 * 1024 * 1024 // 2 MB cap

        fun schedule(context: Context, intervalHours: Long) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .setRequiresBatteryNotLow(true)
                .build()

            val request = PeriodicWorkRequestBuilder<SubscriptionSyncWorker>(
                intervalHours.coerceIn(1L, 24L),
                TimeUnit.HOURS,
            )
                .setConstraints(constraints)
                .build()

            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                UNIQUE_WORK_NAME,
                ExistingPeriodicWorkPolicy.UPDATE,
                request,
            )
        }

        /**
         * Wakes WorkManager immediately (e.g., on app resume or authenticated silent push).
         * Never accepts raw config payloads from push messages.
         */
        fun enqueueImmediateSync(context: Context) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()

            val request = OneTimeWorkRequestBuilder<SubscriptionSyncWorker>()
                .setConstraints(constraints)
                .build()

            WorkManager.getInstance(context).enqueueUniqueWork(
                UNIQUE_NOW_WORK_NAME,
                ExistingWorkPolicy.KEEP,
                request,
            )
        }

        fun cancel(context: Context) {
            WorkManager.getInstance(context).cancelUniqueWork(UNIQUE_WORK_NAME)
        }
    }
}
