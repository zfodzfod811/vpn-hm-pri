# VPN HM PRI

Lightweight, hardened Android VPN client built with **Flutter (Clean Architecture + Riverpod)**, **Kotlin (`VpnService`)**, and **`sing-box` (`libbox.aar`)** supporting:

- **VLESS + XTLS-Vision + REALITY**
- **Hysteria 2** (QUIC / UDP)
- **Trojan**
- **WireGuard**

## Key Capabilities

- **Hierarchical Server Selector:** Country → City → Node with flag emojis, concurrent TCP ping indicators, load badges, favorites, search, and **Smart Auto-Connect (Fastest Server)**.
- **Auto-Updating Subscriptions:** Supports VPN HM PRI hierarchical JSON (`docs/sample_subscription.json`), Base64 URI bundles, Clash-compatible YAML, and manual URI/JSON/QR payload import. Periodic background refresh uses Android `WorkManager` (TLS 1.2+ only, optional SPKI SHA-256 certificate pinning).
- **Security Hardening Baseline:**
  - Encrypted storage via `flutter_secure_storage` (Android Keystore / `EncryptedSharedPreferences`) and native `SecurePrefsStore`.
  - Release-silent, secret-redacting logger + R8 `Log.v/d/i` stripping.
  - DNS leak protection (DoH inside tunnel) & IPv6 leak blocking (`::/0` captured in TUN).
  - Kill Switch & Android Always-On VPN support (`android.net.VpnService.SUPPORTS_ALWAYS_ON`).
  - `cleartextTrafficPermitted="false"`, `android:allowBackup="false"`, `backup_rules.xml` exclusion rules, strict input validation (`ConfigValidator`), and locked component exports.
  - Per-app Split Tunneling with validated package names.
- **9 Languages with Automatic RTL/LTR Mirroring:** `ar`, `en`, `tr`, `fa`, `ru`, `fr`, `es`, `de`, `ur`.
- **Ultra-Lightweight Release Builds:** R8/ProGuard shrinking, resource shrinking, `arm64-v8a` / `armeabi-v7a` ABI splits, minimal dependencies, dark-first low-GPU theme.

## Native Core Setup (`libbox.aar`)

Place your compiled `sing-box` Android library inside:

```text
android/app/libs/libbox.aar
```

See `android/app/libs/README.md` for build instructions. Without `libbox.aar`, the app runs cleanly in diagnostic stub mode (`coreStub`) so UI, localization, parsers, and tests can be developed safely.

## Build Hardened Split APKs

```bash
flutter gen-l10n
flutter test
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
```

Provide signing credentials via `android/key.properties` or environment variables:
`ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.

## Security Diagnostics

The **Settings → Diagnostics & Security Posture** screen shows only non-sensitive build/runtime posture (`nativeCoreBundled`, `cleartextAllowed=false`, `backupAllowed=false`, `debuggable`, ABIs) and never exposes UUIDs, keys, tokens, or subscription URLs.
