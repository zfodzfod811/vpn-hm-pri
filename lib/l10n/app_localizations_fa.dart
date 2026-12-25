// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'VPN HM PRI';

  @override
  String get navHome => 'خانه';

  @override
  String get navServers => 'سرورها';

  @override
  String get navSettings => 'تنظیمات';

  @override
  String get statusDisconnected => 'قطع شده';

  @override
  String get statusConnecting => 'در حال اتصال…';

  @override
  String get statusConnected => 'محافظت‌شده';

  @override
  String get statusReconnecting => 'اتصال مجدد…';

  @override
  String get tapToConnect => 'برای اتصال لمس کنید';

  @override
  String get tapToDisconnect => 'برای قطع لمس کنید';

  @override
  String get smartAutoConnect => 'اتصال هوشمند خودکار (سریع‌ترین)';

  @override
  String get downloadSpeed => 'دانلود';

  @override
  String get uploadSpeed => 'آپلود';

  @override
  String get durationLabel => 'مدت زمان';

  @override
  String get protocolLabel => 'پروتکل';

  @override
  String get selectedLocation => 'موقعیت انتخاب‌شده';

  @override
  String get noServerSelected => 'سروری انتخاب نشده';

  @override
  String get selectServerHint => 'یک سرور انتخاب کنید یا اتصال هوشمند را بزنید';

  @override
  String get serversTitle => 'سرورها';

  @override
  String get searchHint => 'جستجوی کشور، شهر یا نود…';

  @override
  String get favoritesOnly => 'علاقه‌مندی‌ها';

  @override
  String get pingAll => 'تست پینگ';

  @override
  String lastUpdated(String time) {
    return 'آخرین بروزرسانی: $time';
  }

  @override
  String get neverUpdated => 'بروزرسانی نشده';

  @override
  String get refreshSubscription => 'بروزرسانی اشتراک';

  @override
  String get importServer => 'افزودن سرور';

  @override
  String get importTitle => 'Import Private Server';

  @override
  String get importHint =>
      'Paste vless://, hysteria2://, trojan://, wg:// URI, Base64, or JSON config';

  @override
  String get importAction => 'Validate & Import';

  @override
  String get scanQrHint => 'Scan QR Code';

  @override
  String get qrOptionalNote =>
      'Paste decoded QR payload or enable mobile_scanner in pubspec.yaml for live camera scanning.';

  @override
  String importSuccess(int count) {
    return 'Imported $count server(s) securely.';
  }

  @override
  String get importFailed => 'Invalid or unsupported server configuration.';

  @override
  String get noServersFound => 'No matching working servers.';

  @override
  String nodesCount(int count) {
    return '$count nodes';
  }

  @override
  String citiesCount(int count) {
    return '$count cities';
  }

  @override
  String bestLatency(int ms) {
    return '$ms ms';
  }

  @override
  String get settingsTitle => 'تنظیمات';

  @override
  String get sectionTunnel => 'تونل و پروتکل';

  @override
  String get sectionSubscription => 'بروزرسانی خودکار اشتراک';

  @override
  String get sectionSecurity => 'امنیت و حریم خصوصی';

  @override
  String get sectionAppearance => 'ظاهر و زبان';

  @override
  String get sectionAbout => 'درباره و عیب‌یابی';

  @override
  String get protocolAuto => 'خودکار (پیشنهادی)';

  @override
  String get subscriptionUrl => 'Subscription URL (HTTPS)';

  @override
  String get subscriptionPin => 'Optional SPKI SHA-256 Pin';

  @override
  String get updateInterval => 'Update Interval';

  @override
  String everyHours(int hours) {
    return 'Every $hours hours';
  }

  @override
  String get save => 'ذخیره';

  @override
  String get cancel => 'لغو';

  @override
  String get splitTunneling => 'تونل‌سازی تقسیم‌شده';

  @override
  String splitTunnelingSubtitle(int count) {
    return '$count app(s) bypassing VPN';
  }

  @override
  String get dnsLeakProtection => 'محافظت نشت DNS (DoH/DoT)';

  @override
  String get dnsLeakProtectionSubtitle =>
      'Route all DNS queries through the encrypted tunnel';

  @override
  String get ipv6LeakProtection => 'مسدودسازی نشت IPv6';

  @override
  String get ipv6LeakProtectionSubtitle =>
      'Capture IPv6 inside TUN to prevent ISP bypass';

  @override
  String get killSwitch => 'کیل‌سوییچ و اتصال همیشگی';

  @override
  String get killSwitchSubtitle =>
      'Hold TUN interface during reconnects to stop leaks';

  @override
  String get killSwitchGuide => 'Open Android Always-On VPN Settings';

  @override
  String get killSwitchGuideSubtitle =>
      'Enable \"Always-on VPN\" and \"Block connections without VPN\"';

  @override
  String get darkMode => 'تم تاریک';

  @override
  String get darkModeSubtitle => 'Low GPU overhead dark-first interface';

  @override
  String get language => 'زبان';

  @override
  String get diagnostics => 'Diagnostics & Security Posture';

  @override
  String get diagnosticsSubtitle => 'Zero sensitive data exposed';

  @override
  String get nativeCoreStatus => 'Native Core';

  @override
  String get coreBundled => 'libbox.aar bundled';

  @override
  String get coreStub => 'Stub mode (add libbox.aar)';

  @override
  String get httpsOnlyError => 'Only HTTPS URLs are permitted.';

  @override
  String syncComplete(int working) {
    return 'Synced $working working server(s).';
  }

  @override
  String get syncFailed =>
      'Subscription update failed. Keeping cached servers.';

  @override
  String get vpnPermissionDenied => 'VPN permission was denied.';

  @override
  String get loadLow => 'Low';

  @override
  String get loadMedium => 'Medium';

  @override
  String get loadHigh => 'High';

  @override
  String get offline => 'Offline';

  @override
  String get close => 'بستن';

  @override
  String get delete => 'Delete';

  @override
  String get clearAll => 'Clear';

  @override
  String get copySafe => 'Security Verified';

  @override
  String get autoSyncLabel => 'Auto-Sync';

  @override
  String repoVersionLabel(String version) {
    return 'Repo v$version';
  }

  @override
  String lastSyncedLabel(String time) {
    return 'Last synced: $time';
  }

  @override
  String get manualRefresh => 'Refresh';

  @override
  String get syncUpToDate => 'Already up to date (304)';

  @override
  String get serverUpdatedBanner =>
      'Server updated — your active node was removed from the list.';

  @override
  String get switchServerAction => 'Switch';

  @override
  String get keepCurrentAction => 'Keep current';
}
