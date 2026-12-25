# Native Tunneling Core (`libbox.aar`)

Drop your compiled **sing-box** Android library (`libbox.aar`, built via `gomobile` with `arm64-v8a` and `armeabi-v7a` only to keep APK size minimal) into this directory:

```text
android/app/libs/libbox.aar
```

When present, `android/app/build.gradle.kts` automatically picks it up and sets `BuildConfig.HAS_LIBBOX_AAR = true`.

To build a minimal `libbox.aar` from `SagerNet/sing-box`:

```bash
go run ./cmd/internal/build_libbox -target android -platform android/arm64,android/arm
```

Alternatively, if using `Xray-core` (`libv2ray.aar`), place it in this directory and adapt `SingBoxCoreAdapter.kt`.
