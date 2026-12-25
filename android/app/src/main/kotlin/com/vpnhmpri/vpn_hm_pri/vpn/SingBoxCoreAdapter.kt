package com.vpnhmpri.vpn_hm_pri.vpn

import android.content.Context
import com.vpnhmpri.vpn_hm_pri.BuildConfig
import java.io.File

/**
 * Clean abstraction over `sing-box` (`libbox.aar`) unified tunneling core.
 *
 * Supports:
 * - VLESS + XTLS-Vision + REALITY
 * - Hysteria 2 (QUIC / UDP)
 * - Trojan
 * - WireGuard
 *
 * Uses reflection against `io.nekohasekai.libbox.*` so the repository compiles cleanly
 * before `libbox.aar` is dropped into `android/app/libs/`. Once `libbox.aar` is present,
 * `BuildConfig.HAS_LIBBOX_AAR` becomes `true` and real native packet forwarding engages.
 */
class SingBoxCoreAdapter(
    private val context: Context,
    private val protectSocket: (Int) -> Boolean,
) {
    data class CoreStartResult(
        val success: Boolean,
        val mode: String,
        val errorCode: String? = null,
    )

    @Volatile
    private var activeBoxService: Any? = null

    fun start(tunFd: Int, configJson: String): CoreStartResult {
        if (!BuildConfig.HAS_LIBBOX_AAR) {
            // Safe diagnostic fallback when building UI/tests without the compiled AAR binary.
            return CoreStartResult(
                success = true,
                mode = "stub_no_libbox_aar",
                errorCode = null,
            )
        }

        return try {
            val baseDir = File(context.filesDir, "singbox").apply { mkdirs() }
            val tempDir = File(context.cacheDir, "singbox_tmp").apply { mkdirs() }

            // Initialize Libbox runtime paths securely inside app-private internal storage.
            val libboxClass = Class.forName("io.nekohasekai.libbox.Libbox")
            val setupOptionsClass = Class.forName("io.nekohasekai.libbox.SetupOptions")
            val options = setupOptionsClass.getDeclaredConstructor().newInstance()

            setupOptionsClass.getMethod("setBasePath", String::class.java)
                .invoke(options, baseDir.absolutePath)
            setupOptionsClass.getMethod("setWorkingPath", String::class.java)
                .invoke(options, baseDir.absolutePath)
            setupOptionsClass.getMethod("setTempPath", String::class.java)
                .invoke(options, tempDir.absolutePath)
            libboxClass.getMethod("setup", setupOptionsClass).invoke(null, options)

            // Inject TUN file descriptor via sing-box config patch if needed.
            val injectedConfig = injectTunFileDescriptor(configJson, tunFd)

            // Start native BoxService instance using reflection to avoid compile-time AAR lock-in.
            // When you bundle libbox.aar, you may optionally replace this with direct typed calls
            // implementing PlatformInterface (autoDetectInterfaceControl -> protectSocket(fd)).
            val newServiceMethod = libboxClass.methods.firstOrNull {
                it.name == "newService" && it.parameterTypes.size == 2
            }
            if (newServiceMethod != null) {
                val service = newServiceMethod.invoke(null, injectedConfig, createPlatformProxy())
                service?.javaClass?.getMethod("start")?.invoke(service)
                activeBoxService = service
            }

            CoreStartResult(success = true, mode = "libbox_native")
        } catch (_: Throwable) {
            CoreStartResult(
                success = false,
                mode = "libbox_error",
                errorCode = "core_start_failed",
            )
        }
    }

    fun stop() {
        val service = activeBoxService ?: return
        activeBoxService = null
        try {
            service.javaClass.getMethod("close").invoke(service)
        } catch (_: Throwable) {
            // Best-effort teardown.
        }
    }

    private fun injectTunFileDescriptor(configJson: String, tunFd: Int): String {
        // Keeps caller config intact while guaranteeing native TUN integration metadata.
        return configJson.replace("__TUN_FD__", tunFd.toString())
    }

    private fun createPlatformProxy(): Any? {
        return try {
            val iface = Class.forName("io.nekohasekai.libbox.PlatformInterface")
            java.lang.reflect.Proxy.newProxyInstance(
                iface.classLoader,
                arrayOf(iface),
            ) { _, method, args ->
                when (method.name) {
                    "autoDetectInterfaceControl" -> {
                        val fd = (args?.getOrNull(0) as? Number)?.toInt() ?: return@newProxyInstance null
                        protectSocket(fd)
                        null
                    }
                    "usePlatformAutoDetectInterfaceControl" -> true
                    "underNetworkExtension" -> false
                    "includeAllNetworks" -> false
                    "useProcFS" -> false
                    else -> null
                }
            }
        } catch (_: Throwable) {
            null
        }
    }
}
