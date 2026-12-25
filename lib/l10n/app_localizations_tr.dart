// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'VPN HM PRI';

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get navServers => 'Sunucular';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get statusDisconnected => 'Bağlı Değil';

  @override
  String get statusConnecting => 'Bağlanıyor…';

  @override
  String get statusConnected => 'Korunuyor';

  @override
  String get statusReconnecting => 'Yeniden bağlanıyor…';

  @override
  String get tapToConnect => 'Bağlanmak için dokunun';

  @override
  String get tapToDisconnect => 'Kesmek için dokunun';

  @override
  String get smartAutoConnect => 'Akıllı Otomatik Bağlan (En Hızlı)';

  @override
  String get downloadSpeed => 'İndirme';

  @override
  String get uploadSpeed => 'Yükleme';

  @override
  String get durationLabel => 'Süre';

  @override
  String get protocolLabel => 'Protokol';

  @override
  String get selectedLocation => 'Seçili Konum';

  @override
  String get noServerSelected => 'Sunucu seçilmedi';

  @override
  String get selectServerHint =>
      'Bir sunucu seçin veya Akıllı Bağlan\'a dokunun';

  @override
  String get serversTitle => 'Sunucular';

  @override
  String get searchHint => 'Ülke, şehir veya düğüm ara…';

  @override
  String get favoritesOnly => 'Favoriler';

  @override
  String get pingAll => 'Tümünü Test Et';

  @override
  String lastUpdated(String time) {
    return 'Son güncelleme: $time';
  }

  @override
  String get neverUpdated => 'Hiç güncellenmedi';

  @override
  String get refreshSubscription => 'Aboneliği Yenile';

  @override
  String get importServer => 'Sunucu İçe Aktar';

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
  String get settingsTitle => 'Ayarlar';

  @override
  String get sectionTunnel => 'Tünel ve Protokol';

  @override
  String get sectionSubscription => 'Otomatik Abonelik Güncelleme';

  @override
  String get sectionSecurity => 'Güvenlik ve Gizlilik';

  @override
  String get sectionAppearance => 'Görünüm ve Dil';

  @override
  String get sectionAbout => 'Hakkında ve Tanılama';

  @override
  String get protocolAuto => 'Otomatik (Önerilen)';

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
  String get save => 'Kaydet';

  @override
  String get cancel => 'İptal';

  @override
  String get splitTunneling => 'Bölünmüş Tünelleme';

  @override
  String splitTunnelingSubtitle(int count) {
    return '$count app(s) bypassing VPN';
  }

  @override
  String get dnsLeakProtection => 'DNS Sızıntı Koruması (DoH/DoT)';

  @override
  String get dnsLeakProtectionSubtitle =>
      'Route all DNS queries through the encrypted tunnel';

  @override
  String get ipv6LeakProtection => 'IPv6 Sızıntılarını Engelle';

  @override
  String get ipv6LeakProtectionSubtitle =>
      'Capture IPv6 inside TUN to prevent ISP bypass';

  @override
  String get killSwitch => 'Kill Switch ve Sürekli Koruma';

  @override
  String get killSwitchSubtitle =>
      'Hold TUN interface during reconnects to stop leaks';

  @override
  String get killSwitchGuide => 'Open Android Always-On VPN Settings';

  @override
  String get killSwitchGuideSubtitle =>
      'Enable \"Always-on VPN\" and \"Block connections without VPN\"';

  @override
  String get darkMode => 'Karanlık Tema';

  @override
  String get darkModeSubtitle => 'Low GPU overhead dark-first interface';

  @override
  String get language => 'Dil';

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
  String get close => 'Kapat';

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
