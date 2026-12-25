package com.vpnhmpri.vpn_hm_pri.receiver

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.VpnService
import androidx.core.content.ContextCompat
import com.vpnhmpri.vpn_hm_pri.vpn.HmPriVpnService
import com.vpnhmpri.vpn_hm_pri.vpn.SecurePrefsStore

/**
 * Restores the encrypted tunnel after reboot or app upgrade when an active config
 * was stored and Android VPN permission is still granted.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        if (action != Intent.ACTION_BOOT_COMPLETED &&
            action != Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            return
        }

        val prefs = SecurePrefsStore(context.applicationContext)
        val stored = prefs.getActiveTunnelConfig() ?: return
        if (!stored.killSwitchEnabled) return
        if (VpnService.prepare(context) != null) return

        val startIntent = Intent(context, HmPriVpnService::class.java).apply {
            this.action = HmPriVpnService.ACTION_START
            putExtra(HmPriVpnService.EXTRA_LABEL, stored.serverLabel)
            putExtra(HmPriVpnService.EXTRA_PROTOCOL, stored.protocol)
            putExtra(HmPriVpnService.EXTRA_DNS_LEAK_PROTECT, stored.dnsLeakProtection)
            putExtra(HmPriVpnService.EXTRA_BLOCK_IPV6, stored.blockIpv6Leaks)
            putExtra(HmPriVpnService.EXTRA_KILL_SWITCH, stored.killSwitchEnabled)
            putStringArrayListExtra(
                HmPriVpnService.EXTRA_BYPASS_PACKAGES,
                ArrayList(stored.bypassPackages),
            )
        }
        ContextCompat.startForegroundService(context, startIntent)
    }
}
