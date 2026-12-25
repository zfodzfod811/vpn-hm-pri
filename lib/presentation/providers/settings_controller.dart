import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/vpn_platform_channel.dart';
import '../../core/security/config_validator.dart';
import '../../core/security/secure_storage_service.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/vpn_server.dart';

class SettingsController extends StateNotifier<AppSettings> {
  SettingsController({
    required SecureStorageService storage,
    required VpnPlatformChannel platform,
  })  : _storage = storage,
        _platform = platform,
        super(const AppSettings()) {
    _hydrate();
  }

  final SecureStorageService _storage;
  final VpnPlatformChannel _platform;

  Future<void> _hydrate() async {
    state = await _storage.loadSettings();
  }

  Future<void> _save(AppSettings next) async {
    state = next;
    await _storage.saveSettings(next);
  }

  Future<void> setProtocol(VpnProtocol protocol) =>
      _save(state.copyWith(preferredProtocol: protocol));

  Future<void> setDnsLeakProtection(bool enabled) =>
      _save(state.copyWith(dnsLeakProtection: enabled));

  Future<void> setBlockIpv6Leaks(bool enabled) =>
      _save(state.copyWith(blockIpv6Leaks: enabled));

  Future<void> setKillSwitch(bool enabled) =>
      _save(state.copyWith(killSwitchEnabled: enabled));

  Future<void> setDarkMode(bool enabled) =>
      _save(state.copyWith(darkMode: enabled));

  Future<void> setLocale(String localeCode) =>
      _save(state.copyWith(localeCode: localeCode));

  Future<void> setLastUpdated(int timestampMs) =>
      _save(state.copyWith(lastUpdatedMs: timestampMs));

  Future<void> setBypassPackages(List<String> packages) =>
      _save(state.copyWith(bypassPackages: packages));

  Future<bool> saveSubscription({
    required String url,
    required int intervalHours,
    String certPinSha256 = '',
  }) async {
    final trimmedUrl = url.trim();
    final trimmedPin = certPinSha256.trim();

    if (trimmedUrl.isEmpty) {
      await _save(state.copyWith(
        subscriptionUrl: '',
        subscriptionCertPin: '',
        syncIntervalHours: intervalHours,
      ));
      try {
        await _platform.cancelSubscriptionSync();
      } catch (_) {}
      return true;
    }

    if (!ConfigValidator.isValidSubscriptionUrl(trimmedUrl) ||
        !ConfigValidator.isValidSpkiPin(trimmedPin)) {
      return false;
    }

    await _save(state.copyWith(
      subscriptionUrl: trimmedUrl,
      subscriptionCertPin: trimmedPin,
      syncIntervalHours: intervalHours.clamp(1, 24),
    ));

    try {
      await _platform.scheduleSubscriptionSync(
        url: trimmedUrl,
        intervalHours: intervalHours.clamp(1, 24),
        certPinSha256: trimmedPin,
      );
    } catch (_) {
      // Ignore on non-Android test environments.
    }
    return true;
  }
}
