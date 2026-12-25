# =====================================================================
# VPN HM PRI — Production ProGuard / R8 Rules
# Keeps only required native/JNI bridges while aggressively shrinking
# and obfuscating application bytecode.
# =====================================================================

-optimizationpasses 5
-allowaccessmodification
-repackageclasses 'o'
-dontusemixedcaseclassnames

# Strip verbose debug/info logs from release builds (never leak keys/UUIDs)
-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
    public static int i(...);
    public static boolean isLoggable(java.lang.String, int);
}

# Flutter embedding & plugin registrants
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn com.google.android.play.core.**

# Keep native VPN service & WorkManager entrypoints referenced in Manifest/reflection
-keep class com.vpnhmpri.vpn_hm_pri.MainActivity { *; }
-keep class com.vpnhmpri.vpn_hm_pri.vpn.HmPriVpnService { *; }
-keep class com.vpnhmpri.vpn_hm_pri.receiver.BootReceiver { *; }
-keep class com.vpnhmpri.vpn_hm_pri.worker.SubscriptionSyncWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}

# sing-box (libbox.aar) / go-mobile JNI bindings
-keep class io.nekohasekai.libbox.** { *; }
-keep class go.** { *; }
-dontwarn io.nekohasekai.libbox.**
-dontwarn go.**

# Optional Xray-core (libv2ray.aar) JNI bindings
-keep class libv2ray.** { *; }
-dontwarn libv2ray.**

# WorkManager & Room metadata
-keep class * extends androidx.work.Worker { *; }
-keep class * extends androidx.work.CoroutineWorker { *; }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }

# AndroidX Security Crypto / Tink
-keep class androidx.security.crypto.** { *; }
-keep class com.google.crypto.tink.** { *; }
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**

# OkHttp TLS 1.2+ warnings for optional JSSE providers
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn org.conscrypt.**
-dontwarn org.bouncycastle.**
-dontwarn org.openjsse.**

# Preserve stack trace line numbers only for crash triage (no local vars)
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
