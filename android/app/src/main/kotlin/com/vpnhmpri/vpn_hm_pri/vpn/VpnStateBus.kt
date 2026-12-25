package com.vpnhmpri.vpn_hm_pri.vpn

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel

/**
 * Thread-safe event bus pushing VPN lifecycle transitions and RX/TX speed samples
 * to Flutter's EventChannel on the Android main thread.
 */
object VpnStateBus {
    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile
    private var eventSink: EventChannel.EventSink? = null

    @Volatile
    private var state: String = "disconnected"

    @Volatile
    private var serverLabel: String = ""

    @Volatile
    private var protocol: String = ""

    @Volatile
    private var coreMode: String = ""

    @Volatile
    private var lastError: String? = null

    @Volatile
    private var connectedAtMs: Long = 0L

    @Volatile
    private var downloadBps: Long = 0L

    @Volatile
    private var uploadBps: Long = 0L

    fun attachSink(sink: EventChannel.EventSink?) {
        eventSink = sink
    }

    fun detachSink() {
        eventSink = null
    }

    fun updateState(
        state: String,
        serverLabel: String? = null,
        protocol: String? = null,
        coreMode: String? = null,
        error: String? = null,
    ) {
        this.state = state
        if (serverLabel != null) this.serverLabel = serverLabel
        if (protocol != null) this.protocol = protocol
        if (coreMode != null) this.coreMode = coreMode
        this.lastError = error

        when (state) {
            "connected" -> if (connectedAtMs == 0L) connectedAtMs = System.currentTimeMillis()
            "disconnected" -> {
                connectedAtMs = 0L
                downloadBps = 0L
                uploadBps = 0L
            }
        }
        emit()
    }

    fun updateSpeeds(downloadBytesPerSec: Long, uploadBytesPerSec: Long) {
        downloadBps = downloadBytesPerSec
        uploadBps = uploadBytesPerSec
        emit()
    }

    fun snapshot(): Map<String, Any?> = mapOf(
        "state" to state,
        "serverLabel" to serverLabel,
        "protocol" to protocol,
        "coreMode" to coreMode,
        "error" to lastError,
        "connectedAtMs" to connectedAtMs,
        "downloadBps" to downloadBps,
        "uploadBps" to uploadBps,
    )

    private fun emit() {
        val payload = snapshot()
        mainHandler.post {
            eventSink?.success(payload)
        }
    }
}
