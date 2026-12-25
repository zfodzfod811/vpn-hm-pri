// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'VPN HM PRI';

  @override
  String get navHome => 'ہوم';

  @override
  String get navServers => 'سرورز';

  @override
  String get navSettings => 'ترتیبات';

  @override
  String get statusDisconnected => 'منقطع';

  @override
  String get statusConnecting => 'منسلک ہو رہا ہے…';

  @override
  String get statusConnected => 'محفوظ';

  @override
  String get statusReconnecting => 'دوبارہ منسلک ہو رہا ہے…';

  @override
  String get tapToConnect => 'منسلک کرنے کے لیے دبائیں';

  @override
  String get tapToDisconnect => 'منقطع کرنے کے لیے دبائیں';

  @override
  String get smartAutoConnect => 'اسمارٹ آٹو کنیکٹ (تیز ترین)';

  @override
  String get downloadSpeed => 'ڈاؤن لوڈ';

  @override
  String get uploadSpeed => 'اپ لوڈ';

  @override
  String get durationLabel => 'دورانیہ';

  @override
  String get protocolLabel => 'پروٹوکول';

  @override
  String get selectedLocation => 'منتخب مقام';

  @override
  String get noServerSelected => 'کوئی سرور منتخب نہیں';

  @override
  String get selectServerHint => 'Choose a server or tap Smart Auto-Connect';

  @override
  String get serversTitle => 'سرورز';

  @override
  String get searchHint => 'ملک، شہر یا نوڈ تلاش کریں…';

  @override
  String get favoritesOnly => 'پسندیدہ';

  @override
  String get pingAll => 'پنگ چیک کریں';

  @override
  String lastUpdated(String time) {
    return 'آخری اپ ڈیٹ: $time';
  }

  @override
  String get neverUpdated => 'کبھی اپ ڈیٹ نہیں ہوا';

  @override
  String get refreshSubscription => 'سبسکرپشن اپ ڈیٹ کریں';

  @override
  String get importServer => 'سرور امپورٹ کریں';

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
  String get settingsTitle => 'ترتیبات';

  @override
  String get sectionTunnel => 'ٹنل اور پروٹوکول';

  @override
  String get sectionSubscription => 'خودکار سبسکرپشن اپ ڈیٹ';

  @override
  String get sectionSecurity => 'سیکیورٹی اور پرائیویسی';

  @override
  String get sectionAppearance => 'ظاہری شکل اور زبان';

  @override
  String get sectionAbout => 'ایپ اور تشخیص';

  @override
  String get protocolAuto => 'آٹو (تجویز کردہ)';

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
  String get save => 'محفوظ کریں';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get splitTunneling => 'اسپلٹ ٹنلنگ';

  @override
  String splitTunnelingSubtitle(int count) {
    return '$count app(s) bypassing VPN';
  }

  @override
  String get dnsLeakProtection => 'DNS لیک پروٹیکشن (DoH/DoT)';

  @override
  String get dnsLeakProtectionSubtitle =>
      'Route all DNS queries through the encrypted tunnel';

  @override
  String get ipv6LeakProtection => 'IPv6 لیکس بلاک کریں';

  @override
  String get ipv6LeakProtectionSubtitle =>
      'Capture IPv6 inside TUN to prevent ISP bypass';

  @override
  String get killSwitch => 'کل سوئچ اور مستقل تحفظ';

  @override
  String get killSwitchSubtitle =>
      'Hold TUN interface during reconnects to stop leaks';

  @override
  String get killSwitchGuide => 'Open Android Always-On VPN Settings';

  @override
  String get killSwitchGuideSubtitle =>
      'Enable \"Always-on VPN\" and \"Block connections without VPN\"';

  @override
  String get darkMode => 'ڈارک تھیم';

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
  String get close => 'بند کریں';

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
