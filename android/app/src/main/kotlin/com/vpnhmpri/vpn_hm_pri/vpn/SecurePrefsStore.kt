package com.vpnhmpri.vpn_hm_pri.vpn

import android.content.Context
import android.content.SharedPreferences
import androidx.security.crypto.EncryptedSharedPreferences
import androidx.security.crypto.MasterKey
import org.json.JSONArray

/**
 * Hardware-backed encrypted preferences wrapper using Android Keystore + AES256-GCM.
 * Persists Always-On tunnel recovery config and conditional HTTP sync metadata
 * (`ETag`, `Last-Modified`, `SHA-256`) safely.
 */
class SecurePrefsStore(context: Context) {

    data class StoredTunnelConfig(
        val configJson: String,
        val serverLabel: String,
        val protocol: String,
        val dnsLeakProtection: Boolean,
        val blockIpv6Leaks: Boolean,
        val killSwitchEnabled: Boolean,
        val bypassPackages: List<String>,
    )

    private val prefs: SharedPreferences by lazy {
        val masterKey = MasterKey.Builder(context)
            .setKeyScheme(MasterKey.KeyScheme.AES256_GCM)
            .build()

        EncryptedSharedPreferences.create(
            context,
            FILE_NAME,
            masterKey,
            EncryptedSharedPreferences.PrefKeyEncryptionScheme.AES256_SIV,
            EncryptedSharedPreferences.PrefValueEncryptionScheme.AES256_GCM,
        )
    }

    fun saveActiveTunnelConfig(
        configJson: String,
        serverLabel: String,
        protocol: String,
        dnsLeakProtection: Boolean,
        blockIpv6Leaks: Boolean,
        killSwitchEnabled: Boolean,
        bypassPackages: List<String>,
    ) {
        val pkgsJson = JSONArray().apply { bypassPackages.forEach { put(it) } }.toString()
        prefs.edit()
            .putString(KEY_CONFIG_JSON, configJson)
            .putString(KEY_LABEL, serverLabel)
            .putString(KEY_PROTOCOL, protocol)
            .putBoolean(KEY_DNS_PROTECT, dnsLeakProtection)
            .putBoolean(KEY_BLOCK_IPV6, blockIpv6Leaks)
            .putBoolean(KEY_KILL_SWITCH, killSwitchEnabled)
            .putString(KEY_BYPASS_PACKAGES, pkgsJson)
            .apply()
    }

    fun getActiveTunnelConfig(): StoredTunnelConfig? {
        val configJson = prefs.getString(KEY_CONFIG_JSON, null) ?: return null
        val rawPkgs = prefs.getString(KEY_BYPASS_PACKAGES, "[]") ?: "[]"
        val pkgs = try {
            val arr = JSONArray(rawPkgs)
            List(arr.length()) { arr.optString(it) }.filter { it.isNotBlank() }
        } catch (_: Exception) {
            emptyList()
        }

        return StoredTunnelConfig(
            configJson = configJson,
            serverLabel = prefs.getString(KEY_LABEL, "VPN HM PRI") ?: "VPN HM PRI",
            protocol = prefs.getString(KEY_PROTOCOL, "vless") ?: "vless",
            dnsLeakProtection = prefs.getBoolean(KEY_DNS_PROTECT, true),
            blockIpv6Leaks = prefs.getBoolean(KEY_BLOCK_IPV6, true),
            killSwitchEnabled = prefs.getBoolean(KEY_KILL_SWITCH, true),
            bypassPackages = pkgs,
        )
    }

    fun clearActiveTunnelConfig() {
        prefs.edit()
            .remove(KEY_CONFIG_JSON)
            .remove(KEY_LABEL)
            .remove(KEY_PROTOCOL)
            .apply()
    }

    fun saveSubscriptionConfig(url: String, intervalHours: Int, certPinSha256: String) {
        prefs.edit()
            .putString(KEY_SUB_URL, url)
            .putInt(KEY_SUB_INTERVAL, intervalHours)
            .putString(KEY_SUB_CERT_PIN, certPinSha256)
            .apply()
    }

    fun getSubscriptionUrl(): String? = prefs.getString(KEY_SUB_URL, null)
    fun getSubscriptionCertPin(): String? = prefs.getString(KEY_SUB_CERT_PIN, null)
    fun getSubscriptionEtag(): String? = prefs.getString(KEY_SUB_ETAG, null)
    fun getSubscriptionLastModified(): String? = prefs.getString(KEY_SUB_LAST_MODIFIED, null)
    fun getSubscriptionSha256(): String? = prefs.getString(KEY_SUB_SHA256, null)

    fun saveCachedSubscriptionPayload(
        payload: String,
        timestampMs: Long,
        etag: String? = null,
        lastModified: String? = null,
        sha256Hex: String? = null,
    ) {
        prefs.edit()
            .putString(KEY_SUB_PAYLOAD, payload)
            .putLong(KEY_SUB_UPDATED_AT, timestampMs)
            .apply {
                if (!etag.isNullOrBlank()) putString(KEY_SUB_ETAG, etag)
                if (!lastModified.isNullOrBlank()) putString(KEY_SUB_LAST_MODIFIED, lastModified)
                if (!sha256Hex.isNullOrBlank()) putString(KEY_SUB_SHA256, sha256Hex)
            }
            .apply()
    }

    fun touchSubscriptionSyncTimestamp(timestampMs: Long) {
        prefs.edit().putLong(KEY_SUB_UPDATED_AT, timestampMs).apply()
    }

    fun getCachedSubscriptionPayload(): Map<String, Any?>? {
        val payload = prefs.getString(KEY_SUB_PAYLOAD, null) ?: return null
        val updatedAt = prefs.getLong(KEY_SUB_UPDATED_AT, 0L)
        return mapOf(
            "payload" to payload,
            "updatedAtMs" to updatedAt,
            "etag" to prefs.getString(KEY_SUB_ETAG, null),
            "lastModified" to prefs.getString(KEY_SUB_LAST_MODIFIED, null),
            "sha256Hex" to prefs.getString(KEY_SUB_SHA256, null),
        )
    }

    companion object {
        private const val FILE_NAME = "vpn_hm_pri_secure_prefs"
        private const val KEY_CONFIG_JSON = "cfg_json"
        private const val KEY_LABEL = "cfg_label"
        private const val KEY_PROTOCOL = "cfg_protocol"
        private const val KEY_DNS_PROTECT = "cfg_dns_protect"
        private const val KEY_BLOCK_IPV6 = "cfg_block_ipv6"
        private const val KEY_KILL_SWITCH = "cfg_kill_switch"
        private const val KEY_BYPASS_PACKAGES = "cfg_bypass_pkgs"
        private const val KEY_SUB_URL = "sub_url"
        private const val KEY_SUB_INTERVAL = "sub_interval_h"
        private const val KEY_SUB_CERT_PIN = "sub_cert_pin"
        private const val KEY_SUB_PAYLOAD = "sub_payload"
        private const val KEY_SUB_UPDATED_AT = "sub_updated_at"
        private const val KEY_SUB_ETAG = "sub_etag"
        private const val KEY_SUB_LAST_MODIFIED = "sub_last_modified"
        private const val KEY_SUB_SHA256 = "sub_sha256"
    }
}
