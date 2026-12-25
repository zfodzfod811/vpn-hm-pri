package com.vpnhmpri.vpn_hm_pri.bridge

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import androidx.core.content.ContextCompat
import com.vpnhmpri.vpn_hm_pri.BuildConfig
import com.vpnhmpri.vpn_hm_pri.vpn.HmPriVpnService
import com.vpnhmpri.vpn_hm_pri.vpn.InstalledAppsProvider
import com.vpnhmpri.vpn_hm_pri.vpn.SecurePrefsStore
import com.vpnhmpri.vpn_hm_pri.vpn.VpnStateBus
import com.vpnhmpri.vpn_hm_pri.worker.SubscriptionSyncWorker
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/**
 * Validates all IPC arguments arriving from Flutter before invoking the VpnService
 * or WorkManager. Never logs raw proxy configs, UUIDs, or subscription tokens.
 */
class VpnMethodBridge(
    private val activity: Activity,
    private val onRequestVpnPermission: (Map<String, Any?>, MethodChannel.Result) -> Unit,
) : MethodChannel.MethodCallHandler {

    private val context: Context = activity.applicationContext
    private val prefs = SecurePrefsStore(context)

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "connect" -> handleConnect(call, result)
            "disconnect" -> handleDisconnect(result)
            "getState" -> result.success(VpnStateBus.snapshot())
            "getInstalledApps" -> {
                val apps = InstalledAppsProvider.listUserApps(context)
                result.success(apps)
            }
            "scheduleSubscriptionSync" -> handleScheduleSync(call, result)
            "cancelSubscriptionSync" -> {
                SubscriptionSyncWorker.cancel(context)
                result.success(true)
            }
            "triggerImmediateSync" -> {
                SubscriptionSyncWorker.enqueueImmediateSync(context)
                result.success(true)
            }
            "consumeCachedSubscription" -> {
                val cached = prefs.getCachedSubscriptionPayload()
                result.success(cached)
            }
            "openVpnSettings" -> {
                openSystemVpnSettings()
                result.success(true)
            }
            "getDiagnostics" -> {
                result.success(collectSafeDiagnostics())
            }
            else -> result.notImplemented()
        }
    }

    private fun handleConnect(call: MethodCall, result: MethodChannel.Result) {
        val coreConfigJson = call.argument<String>("configJson")
        val serverLabel = call.argument<String>("serverLabel")?.take(80) ?: "VPN HM PRI"
        val protocol = call.argument<String>("protocol")?.take(24) ?: "vless"
        val dnsLeakProtection = call.argument<Boolean>("dnsLeakProtection") ?: true
        val blockIpv6Leaks = call.argument<Boolean>("blockIpv6Leaks") ?: true
        val killSwitchEnabled = call.argument<Boolean>("killSwitchEnabled") ?: true
        val bypassPackages = (call.argument<List<*>>("bypassPackages") ?: emptyList<Any>())
            .mapNotNull { it as? String }
            .filter { PACKAGE_NAME_REGEX.matches(it) }
            .distinct()

        if (coreConfigJson.isNullOrBlank() || coreConfigJson.length > MAX_CONFIG_BYTES) {
            result.error("INVALID_CONFIG", "Tunnel configuration payload is missing or too large.", null)
            return
        }

        // Strict JSON validation before forwarding to the native tunneling engine.
        val validJson = try {
            JSONObject(coreConfigJson)
            true
        } catch (_: Exception) {
            false
        }
        if (!validJson) {
            result.error("INVALID_JSON", "Tunnel configuration is not valid JSON.", null)
            return
        }

        val payload = mapOf(
            "configJson" to coreConfigJson,
            "serverLabel" to serverLabel,
            "protocol" to protocol,
            "dnsLeakProtection" to dnsLeakProtection,
            "blockIpv6Leaks" to blockIpv6Leaks,
            "killSwitchEnabled" to killSwitchEnabled,
            "bypassPackages" to bypassPackages,
        )

        onRequestVpnPermission(payload, result)
    }

    fun startTunnelService(payload: Map<String, Any?>) {
        val configJson = payload["configJson"] as? String ?: return
        val serverLabel = payload["serverLabel"] as? String ?: "VPN HM PRI"
        val protocol = payload["protocol"] as? String ?: "vless"
        val dnsLeakProtection = payload["dnsLeakProtection"] as? Boolean ?: true
        val blockIpv6Leaks = payload["blockIpv6Leaks"] as? Boolean ?: true
        val killSwitchEnabled = payload["killSwitchEnabled"] as? Boolean ?: true
        @Suppress("UNCHECKED_CAST")
        val bypassPackages = (payload["bypassPackages"] as? List<String>) ?: emptyList()

        // Store latest encrypted config so Always-On / BootReceiver can recover cleanly.
        prefs.saveActiveTunnelConfig(
            configJson = configJson,
            serverLabel = serverLabel,
            protocol = protocol,
            dnsLeakProtection = dnsLeakProtection,
            blockIpv6Leaks = blockIpv6Leaks,
            killSwitchEnabled = killSwitchEnabled,
            bypassPackages = bypassPackages,
        )

        val intent = Intent(context, HmPriVpnService::class.java).apply {
            action = HmPriVpnService.ACTION_START
            putExtra(HmPriVpnService.EXTRA_LABEL, serverLabel)
            putExtra(HmPriVpnService.EXTRA_PROTOCOL, protocol)
            putExtra(HmPriVpnService.EXTRA_DNS_LEAK_PROTECT, dnsLeakProtection)
            putExtra(HmPriVpnService.EXTRA_BLOCK_IPV6, blockIpv6Leaks)
            putExtra(HmPriVpnService.EXTRA_KILL_SWITCH, killSwitchEnabled)
            putStringArrayListExtra(HmPriVpnService.EXTRA_BYPASS_PACKAGES, ArrayList(bypassPackages))
        }
        ContextCompat.startForegroundService(context, intent)
    }

    private fun handleDisconnect(result: MethodChannel.Result) {
        prefs.clearActiveTunnelConfig()
        val intent = Intent(context, HmPriVpnService::class.java).apply {
            action = HmPriVpnService.ACTION_STOP
        }
        context.startService(intent)
        result.success(true)
    }

    private fun handleScheduleSync(call: MethodCall, result: MethodChannel.Result) {
        val url = call.argument<String>("url") ?: ""
        val intervalHours = (call.argument<Int>("intervalHours") ?: 6).coerceIn(1, 24)
        val certPinSha256 = call.argument<String>("certPinSha256")?.trim().orEmpty()

        if (!url.startsWith("https://") || url.length > 1024) {
            result.error("INVALID_URL", "Subscription URL must strictly use HTTPS.", null)
            return
        }

        prefs.saveSubscriptionConfig(url, intervalHours, certPinSha256)
        SubscriptionSyncWorker.schedule(context, intervalHours.toLong())
        result.success(true)
    }

    private fun openSystemVpnSettings() {
        val intent = Intent(Settings.ACTION_VPN_SETTINGS).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        context.startActivity(intent)
    }

    private fun collectSafeDiagnostics(): Map<String, Any> {
        val pkgInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.packageManager.getPackageInfo(
                context.packageName,
                PackageManager.PackageInfoFlags.of(0),
            )
        } else {
            @Suppress("DEPRECATION")
            context.packageManager.getPackageInfo(context.packageName, 0)
        }

        return mapOf(
            "appVersion" to (pkgInfo.versionName ?: "unknown"),
            "androidSdk" to Build.VERSION.SDK_INT,
            "supportedAbis" to Build.SUPPORTED_ABIS.toList(),
            "nativeCoreBundled" to BuildConfig.HAS_LIBBOX_AAR,
            "cleartextAllowed" to false,
            "backupAllowed" to false,
            "debuggable" to BuildConfig.DEBUG,
            "alwaysOnSupported" to true,
            "vpnState" to (VpnStateBus.snapshot()["state"] ?: "disconnected"),
        )
    }

    companion object {
        private const val MAX_CONFIG_BYTES = 256 * 1024 // 256 KB strict cap
        private val PACKAGE_NAME_REGEX = Regex("^[a-zA-Z][a-zA-Z0-9_]*(\\.[a-zA-Z0-9_]+)+$")
    }
}
