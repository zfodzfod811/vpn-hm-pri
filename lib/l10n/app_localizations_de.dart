// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'VPN HM PRI';

  @override
  String get navHome => 'Start';

  @override
  String get navServers => 'Server';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get statusDisconnected => 'Getrennt';

  @override
  String get statusConnecting => 'Verbinde…';

  @override
  String get statusConnected => 'Geschützt';

  @override
  String get statusReconnecting => 'Verbinde erneut…';

  @override
  String get tapToConnect => 'Zum Verbinden tippen';

  @override
  String get tapToDisconnect => 'Zum Trennen tippen';

  @override
  String get smartAutoConnect => 'Smart Auto-Connect (Schnellster)';

  @override
  String get downloadSpeed => 'Download';

  @override
  String get uploadSpeed => 'Upload';

  @override
  String get durationLabel => 'Dauer';

  @override
  String get protocolLabel => 'Protokoll';

  @override
  String get selectedLocation => 'Ausgewählter Standort';

  @override
  String get noServerSelected => 'Kein Server ausgewählt';

  @override
  String get selectServerHint => 'Choose a server or tap Smart Auto-Connect';

  @override
  String get serversTitle => 'Server';

  @override
  String get searchHint => 'Land, Stadt oder Knoten suchen…';

  @override
  String get favoritesOnly => 'Favoriten';

  @override
  String get pingAll => 'Ping testen';

  @override
  String lastUpdated(String time) {
    return 'Zuletzt aktualisiert: $time';
  }

  @override
  String get neverUpdated => 'Nie aktualisiert';

  @override
  String get refreshSubscription => 'Abo aktualisieren';

  @override
  String get importServer => 'Server importieren';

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
  String get settingsTitle => 'Einstellungen';

  @override
  String get sectionTunnel => 'Tunnel & Protokoll';

  @override
  String get sectionSubscription => 'Auto-Update Abo';

  @override
  String get sectionSecurity => 'Sicherheit & Datenschutz';

  @override
  String get sectionAppearance => 'Darstellung & Sprache';

  @override
  String get sectionAbout => 'Info & Diagnose';

  @override
  String get protocolAuto => 'Auto (Empfohlen)';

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
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get splitTunneling => 'Split-Tunneling';

  @override
  String splitTunnelingSubtitle(int count) {
    return '$count app(s) bypassing VPN';
  }

  @override
  String get dnsLeakProtection => 'DNS-Leak-Schutz (DoH/DoT)';

  @override
  String get dnsLeakProtectionSubtitle =>
      'Route all DNS queries through the encrypted tunnel';

  @override
  String get ipv6LeakProtection => 'IPv6-Leaks blockieren';

  @override
  String get ipv6LeakProtectionSubtitle =>
      'Capture IPv6 inside TUN to prevent ISP bypass';

  @override
  String get killSwitch => 'Kill Switch & Dauer-Schutz';

  @override
  String get killSwitchSubtitle =>
      'Hold TUN interface during reconnects to stop leaks';

  @override
  String get killSwitchGuide => 'Open Android Always-On VPN Settings';

  @override
  String get killSwitchGuideSubtitle =>
      'Enable \"Always-on VPN\" and \"Block connections without VPN\"';

  @override
  String get darkMode => 'Dunkles Design';

  @override
  String get darkModeSubtitle => 'Low GPU overhead dark-first interface';

  @override
  String get language => 'Sprache';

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
  String get close => 'Schließen';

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
