package com.vpnhmpri.vpn_hm_pri

import android.app.Activity
import android.content.Intent
import android.net.VpnService
import android.os.Build
import android.Manifest
import android.content.pm.PackageManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.vpnhmpri.vpn_hm_pri.bridge.VpnMethodBridge
import com.vpnhmpri.vpn_hm_pri.vpn.VpnStateBus
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Single-activity host connecting Flutter UI to the native Android VpnService
 * via tightly scoped MethodChannel and EventChannel contracts.
 */
class MainActivity : FlutterActivity() {

    private var bridge: VpnMethodBridge? = null
    private var pendingVpnStartResult: MethodChannel.Result? = null
    private var pendingStartPayload: Map<String, Any?>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val methodBridge = VpnMethodBridge(
            activity = this,
            onRequestVpnPermission = ::requestVpnPermissionAndStart,
        )
        bridge = methodBridge

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CONTROL_CHANNEL,
        ).setMethodCallHandler(methodBridge)

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            EVENTS_CHANNEL,
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                VpnStateBus.attachSink(events)
                events?.success(VpnStateBus.snapshot())
            }

            override fun onCancel(arguments: Any?) {
                VpnStateBus.detachSink()
            }
        })

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SYNC_EVENTS_CHANNEL,
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                com.vpnhmpri.vpn_hm_pri.worker.SubscriptionEventBus.attach(events)
            }

            override fun onCancel(arguments: Any?) {
                com.vpnhmpri.vpn_hm_pri.worker.SubscriptionEventBus.detach()
            }
        })

        requestNotificationPermissionIfNeeded()
    }

    private fun requestVpnPermissionAndStart(
        payload: Map<String, Any?>,
        result: MethodChannel.Result,
    ) {
        val prepareIntent: Intent? = VpnService.prepare(this)
        if (prepareIntent != null) {
            pendingVpnStartResult = result
            pendingStartPayload = payload
            startActivityForResult(prepareIntent, REQ_VPN_PERMISSION)
        } else {
            bridge?.startTunnelService(payload)
            result.success(true)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_VPN_PERMISSION) {
            val result = pendingVpnStartResult
            val payload = pendingStartPayload
            pendingVpnStartResult = null
            pendingStartPayload = null

            if (resultCode == Activity.RESULT_OK && payload != null) {
                bridge?.startTunnelService(payload)
                result?.success(true)
            } else {
                VpnStateBus.updateState("disconnected", error = "vpn_permission_denied")
                result?.success(false)
            }
        }
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) {
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    REQ_POST_NOTIFICATIONS,
                )
            }
        }
    }

    override fun onDestroy() {
        VpnStateBus.detachSink()
        com.vpnhmpri.vpn_hm_pri.worker.SubscriptionEventBus.detach()
        super.onDestroy()
    }

    companion object {
        const val CONTROL_CHANNEL = "com.vpnhmpri.vpn_hm_pri/control"
        const val EVENTS_CHANNEL = "com.vpnhmpri.vpn_hm_pri/events"
        const val SYNC_EVENTS_CHANNEL = "com.vpnhmpri.vpn_hm_pri/sync_events"
        private const val REQ_VPN_PERMISSION = 0x5650
        private const val REQ_POST_NOTIFICATIONS = 0x4E54
    }
}
