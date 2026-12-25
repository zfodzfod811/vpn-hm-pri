package com.vpnhmpri.vpn_hm_pri.vpn

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.TrafficStats
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import android.system.OsConstants
import androidx.core.app.NotificationCompat
import com.vpnhmpri.vpn_hm_pri.MainActivity
import com.vpnhmpri.vpn_hm_pri.R
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

/**
 * Hardened native VpnService for VPN HM PRI.
 *
 * Security invariants:
 * - Zero sensitive data logged (no UUIDs, private keys, REALITY shortIds, or URLs).
 * - DNS leak protection routes all DNS queries inside the encrypted TUN interface.
 * - IPv6 leak blocking captures `::/0` inside TUN so Android cannot bypass the tunnel via ISP IPv6.
 * - Kill Switch retains the TUN file descriptor during reconnects so packets cannot leak.
 * - Supports Android native Always-On VPN + "Block connections without VPN".
 * - Supports per-app Split Tunneling with validated package names.
 */
class HmPriVpnService : VpnService() {

    private val serviceScope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private lateinit var prefs: SecurePrefsStore
    private lateinit var coreAdapter: SingBoxCoreAdapter

    private var tunInterface: ParcelFileDescriptor? = null
    private var statsJob: Job? = null
    private var activeLabel: String = "VPN HM PRI"
    private var activeProtocol: String = "vless"
    private var killSwitchEnabled: Boolean = true

    override fun onCreate() {
        super.onCreate()
        prefs = SecurePrefsStore(applicationContext)
        coreAdapter = SingBoxCoreAdapter(
            context = applicationContext,
            protectSocket = { fd -> protect(fd) },
        )
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action

        if (action == ACTION_STOP) {
            stopTunnelGracefully(userInitiated = true)
            return START_NOT_STICKY
        }

        // Support Always-On VPN system start where intent extras may be empty.
        val storedConfig = prefs.getActiveTunnelConfig()
        val configJson = storedConfig?.configJson
        if (configJson.isNullOrBlank()) {
            VpnStateBus.updateState("disconnected", error = "no_active_config")
            stopSelf()
            return START_NOT_STICKY
        }

        activeLabel = intent?.getStringExtra(EXTRA_LABEL) ?: storedConfig.serverLabel
        activeProtocol = intent?.getStringExtra(EXTRA_PROTOCOL) ?: storedConfig.protocol
        val dnsLeakProtect = intent?.getBooleanExtra(EXTRA_DNS_LEAK_PROTECT, storedConfig.dnsLeakProtection)
            ?: storedConfig.dnsLeakProtection
        val blockIpv6 = intent?.getBooleanExtra(EXTRA_BLOCK_IPV6, storedConfig.blockIpv6Leaks)
            ?: storedConfig.blockIpv6Leaks
        killSwitchEnabled = intent?.getBooleanExtra(EXTRA_KILL_SWITCH, storedConfig.killSwitchEnabled)
            ?: storedConfig.killSwitchEnabled
        val bypassPackages = intent?.getStringArrayListExtra(EXTRA_BYPASS_PACKAGES)
            ?: ArrayList(storedConfig.bypassPackages)

        startForegroundSafely(buildNotification(getString(R.string.vpn_notification_connecting)))
        VpnStateBus.updateState("connecting", serverLabel = activeLabel, protocol = activeProtocol)

        serviceScope.launch {
            startOrReloadTunnel(
                configJson = configJson,
                dnsLeakProtect = dnsLeakProtect,
                blockIpv6 = blockIpv6,
                bypassPackages = bypassPackages,
            )
        }

        return if (killSwitchEnabled) START_REDELIVER_INTENT else START_STICKY
    }

    private fun startOrReloadTunnel(
        configJson: String,
        dnsLeakProtect: Boolean,
        blockIpv6: Boolean,
        bypassPackages: List<String>,
    ) {
        try {
            // Stop previous core instance while keeping TUN alive if killSwitchEnabled
            // so traffic cannot escape during node transitions.
            coreAdapter.stop()

            val existingTun = tunInterface
            val pfd = existingTun ?: establishTun(
                dnsLeakProtect = dnsLeakProtect,
                blockIpv6 = blockIpv6,
                bypassPackages = bypassPackages,
            )

            if (pfd == null) {
                VpnStateBus.updateState("disconnected", error = "tun_establish_failed")
                stopTunnelGracefully(userInitiated = false)
                return
            }

            tunInterface = pfd
            val coreStarted = coreAdapter.start(tunFd = pfd.fd, configJson = configJson)
            if (!coreStarted.success) {
                VpnStateBus.updateState(
                    state = if (killSwitchEnabled) "reconnecting" else "disconnected",
                    serverLabel = activeLabel,
                    protocol = activeProtocol,
                    error = coreStarted.errorCode,
                )
                if (!killSwitchEnabled) {
                    stopTunnelGracefully(userInitiated = false)
                }
                return
            }

            updateNotification(getString(R.string.vpn_notification_connected) + " • $activeLabel")
            VpnStateBus.updateState(
                state = "connected",
                serverLabel = activeLabel,
                protocol = activeProtocol,
                coreMode = coreStarted.mode,
            )
            startTrafficTelemetry()
        } catch (_: Exception) {
            VpnStateBus.updateState(
                state = if (killSwitchEnabled) "reconnecting" else "disconnected",
                serverLabel = activeLabel,
                protocol = activeProtocol,
                error = "tunnel_start_error",
            )
            if (!killSwitchEnabled) {
                stopTunnelGracefully(userInitiated = false)
            }
        }
    }

    private fun establishTun(
        dnsLeakProtect: Boolean,
        blockIpv6: Boolean,
        bypassPackages: List<String>,
    ): ParcelFileDescriptor? {
        val builder = Builder()
            .setSession("VPN HM PRI")
            .setMtu(TUN_MTU)
            .addAddress(TUN_IPV4_ADDR, 30)
            .addRoute("0.0.0.0", 0)
            .setBlocking(false)

        if (dnsLeakProtect) {
            // Virtual DNS endpoint intercepted inside sing-box and forwarded via DoH/DoT.
            builder.addDnsServer(TUN_DNS_IPV4)
        } else {
            builder.addDnsServer("1.1.1.1")
            builder.addDnsServer("9.9.9.9")
        }

        if (blockIpv6) {
            // Capture all IPv6 traffic into the TUN interface so un-tunneled IPv6 packets
            // cannot bypass the VPN directly to the carrier/ISP.
            builder.addAddress(TUN_IPV6_ADDR, 126)
            builder.addRoute("::", 0)
            if (dnsLeakProtect) {
                builder.addDnsServer(TUN_DNS_IPV6)
            }
        } else {
            builder.allowFamily(OsConstants.AF_INET6)
        }

        // Prevent routing loops by always excluding our own app package.
        try {
            builder.addDisallowedApplication(packageName)
        } catch (_: Exception) {
            // Ignored on restricted profiles.
        }

        // Apply user-configured Split Tunneling exclusions.
        for (pkg in bypassPackages) {
            if (pkg == packageName) continue
            try {
                builder.addDisallowedApplication(pkg)
            } catch (_: Exception) {
                // Skip uninstalled packages silently.
            }
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            builder.setMetered(false)
        }

        return builder.establish()
    }

    private fun startTrafficTelemetry() {
        statsJob?.cancel()
        val uid = android.os.Process.myUid()
        var lastRx = TrafficStats.getUidRxBytes(uid).coerceAtLeast(0L)
        var lastTx = TrafficStats.getUidTxBytes(uid).coerceAtLeast(0L)

        statsJob = serviceScope.launch {
            while (isActive) {
                delay(1000L)
                val nowRx = TrafficStats.getUidRxBytes(uid).coerceAtLeast(0L)
                val nowTx = TrafficStats.getUidTxBytes(uid).coerceAtLeast(0L)
                val rxRate = (nowRx - lastRx).coerceAtLeast(0L)
                val txRate = (nowTx - lastTx).coerceAtLeast(0L)
                lastRx = nowRx
                lastTx = nowTx
                VpnStateBus.updateSpeeds(downloadBytesPerSec = rxRate, uploadBytesPerSec = txRate)
            }
        }
    }

    private fun stopTunnelGracefully(userInitiated: Boolean) {
        statsJob?.cancel()
        statsJob = null

        coreAdapter.stop()

        if (userInitiated || !killSwitchEnabled) {
            try {
                tunInterface?.close()
            } catch (_: Exception) {
                // Ignore close errors.
            }
            tunInterface = null
            VpnStateBus.updateState("disconnected")
            stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf()
        } else {
            updateNotification(getString(R.string.vpn_notification_reconnecting))
            VpnStateBus.updateState("reconnecting", serverLabel = activeLabel, protocol = activeProtocol)
        }
    }

    override fun onRevoke() {
        // Android revoked VPN permission (e.g., user started another VPN).
        prefs.clearActiveTunnelConfig()
        killSwitchEnabled = false
        stopTunnelGracefully(userInitiated = true)
        super.onRevoke()
    }

    override fun onDestroy() {
        statsJob?.cancel()
        coreAdapter.stop()
        try {
            tunInterface?.close()
        } catch (_: Exception) {
            // Ignore.
        }
        tunInterface = null
        serviceScope.cancel()
        super.onDestroy()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                getString(R.string.vpn_notification_channel),
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                setShowBadge(false)
                enableLights(false)
                enableVibration(false)
            }
            getSystemService(NotificationManager::class.java)?.createNotificationChannel(channel)
        }
    }

    private fun startForegroundSafely(notification: Notification) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun updateNotification(contentText: String) {
        val manager = getSystemService(NotificationManager::class.java)
        manager?.notify(NOTIFICATION_ID, buildNotification(contentText))
    }

    private fun buildNotification(contentText: String): Notification {
        val openIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentPendingIntent = PendingIntent.getActivity(
            this,
            0,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val disconnectIntent = Intent(this, HmPriVpnService::class.java).apply {
            action = ACTION_STOP
        }
        val disconnectPendingIntent = PendingIntent.getService(
            this,
            1,
            disconnectIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentTitle(getString(R.string.app_name))
            .setContentText(contentText)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setContentIntent(contentPendingIntent)
            .addAction(0, getString(R.string.vpn_action_disconnect), disconnectPendingIntent)
            .build()
    }

    companion object {
        const val ACTION_START = "com.vpnhmpri.vpn_hm_pri.action.START"
        const val ACTION_STOP = "com.vpnhmpri.vpn_hm_pri.action.STOP"

        const val EXTRA_LABEL = "extra_label"
        const val EXTRA_PROTOCOL = "extra_protocol"
        const val EXTRA_DNS_LEAK_PROTECT = "extra_dns_leak_protect"
        const val EXTRA_BLOCK_IPV6 = "extra_block_ipv6"
        const val EXTRA_KILL_SWITCH = "extra_kill_switch"
        const val EXTRA_BYPASS_PACKAGES = "extra_bypass_packages"

        private const val CHANNEL_ID = "vpn_hm_pri_status"
        private const val NOTIFICATION_ID = 7041

        private const val TUN_MTU = 1400
        private const val TUN_IPV4_ADDR = "172.19.0.1"
        private const val TUN_DNS_IPV4 = "172.19.0.2"
        private const val TUN_IPV6_ADDR = "fdfe:dcba:9876::1"
        private const val TUN_DNS_IPV6 = "fdfe:dcba:9876::2"
    }
}
