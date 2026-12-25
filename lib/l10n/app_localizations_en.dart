// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'VPN HM PRI';

  @override
  String get navHome => 'Home';

  @override
  String get navServers => 'Servers';

  @override
  String get navSettings => 'Settings';

  @override
  String get statusDisconnected => 'Disconnected';

  @override
  String get statusConnecting => 'Connecting…';

  @override
  String get statusConnected => 'Protected';

  @override
  String get statusReconnecting => 'Reconnecting…';

  @override
  String get tapToConnect => 'Tap to Connect';

  @override
  String get tapToDisconnect => 'Tap to Disconnect';

  @override
  String get smartAutoConnect => 'Smart Auto-Connect (Fastest)';

  @override
  String get downloadSpeed => 'Download';

  @override
  String get uploadSpeed => 'Upload';

  @override
  String get durationLabel => 'Duration';

  @override
  String get protocolLabel => 'Protocol';

  @override
  String get selectedLocation => 'Selected Location';

  @override
  String get noServerSelected => 'No server selected';

  @override
  String get selectServerHint => 'Choose a server or tap Smart Auto-Connect';

  @override
  String get serversTitle => 'Servers';

  @override
  String get searchHint => 'Search country, city, or node…';

  @override
  String get favoritesOnly => 'Favorites';

  @override
  String get pingAll => 'Ping All';

  @override
  String lastUpdated(String time) {
    return 'Last updated: $time';
  }

  @override
  String get neverUpdated => 'Never updated';

  @override
  String get refreshSubscription => 'Refresh Subscription';

  @override
  String get importServer => 'Import Server';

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
  String get settingsTitle => 'Settings';

  @override
  String get sectionTunnel => 'Tunnel & Protocol';

  @override
  String get sectionSubscription => 'Subscription Auto-Update';

  @override
  String get sectionSecurity => 'Security & Privacy';

  @override
  String get sectionAppearance => 'Appearance & Language';

  @override
  String get sectionAbout => 'About & Diagnostics';

  @override
  String get protocolAuto => 'Auto (Recommended)';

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
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get splitTunneling => 'Split Tunneling';

  @override
  String splitTunnelingSubtitle(int count) {
    return '$count app(s) bypassing VPN';
  }

  @override
  String get dnsLeakProtection => 'DNS Leak Protection (DoH/DoT)';

  @override
  String get dnsLeakProtectionSubtitle =>
      'Route all DNS queries through the encrypted tunnel';

  @override
  String get ipv6LeakProtection => 'Block IPv6 Leaks';

  @override
  String get ipv6LeakProtectionSubtitle =>
      'Capture IPv6 inside TUN to prevent ISP bypass';

  @override
  String get killSwitch => 'Kill Switch & Always-On Guard';

  @override
  String get killSwitchSubtitle =>
      'Hold TUN interface during reconnects to stop leaks';

  @override
  String get killSwitchGuide => 'Open Android Always-On VPN Settings';

  @override
  String get killSwitchGuideSubtitle =>
      'Enable \"Always-on VPN\" and \"Block connections without VPN\"';

  @override
  String get darkMode => 'Dark Theme';

  @override
  String get darkModeSubtitle => 'Low GPU overhead dark-first interface';

  @override
  String get language => 'Language';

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
  String get close => 'Close';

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
