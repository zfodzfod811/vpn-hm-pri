// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'VPN HM PRI';

  @override
  String get navHome => 'Accueil';

  @override
  String get navServers => 'Serveurs';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get statusDisconnected => 'Déconnecté';

  @override
  String get statusConnecting => 'Connexion…';

  @override
  String get statusConnected => 'Protégé';

  @override
  String get statusReconnecting => 'Reconnexion…';

  @override
  String get tapToConnect => 'Appuyer pour connecter';

  @override
  String get tapToDisconnect => 'Appuyer pour déconnecter';

  @override
  String get smartAutoConnect => 'Connexion auto intelligente';

  @override
  String get downloadSpeed => 'Téléchargement';

  @override
  String get uploadSpeed => 'Envoi';

  @override
  String get durationLabel => 'Durée';

  @override
  String get protocolLabel => 'Protocole';

  @override
  String get selectedLocation => 'Lieu sélectionné';

  @override
  String get noServerSelected => 'Aucun serveur sélectionné';

  @override
  String get selectServerHint => 'Choose a server or tap Smart Auto-Connect';

  @override
  String get serversTitle => 'Serveurs';

  @override
  String get searchHint => 'Rechercher pays, ville ou nœud…';

  @override
  String get favoritesOnly => 'Favoris';

  @override
  String get pingAll => 'Tester le ping';

  @override
  String lastUpdated(String time) {
    return 'Mis à jour : $time';
  }

  @override
  String get neverUpdated => 'Jamais mis à jour';

  @override
  String get refreshSubscription => 'Actualiser l\'abonnement';

  @override
  String get importServer => 'Importer un serveur';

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
  String get settingsTitle => 'Paramètres';

  @override
  String get sectionTunnel => 'Tunnel et protocole';

  @override
  String get sectionSubscription => 'Mise à jour automatique';

  @override
  String get sectionSecurity => 'Sécurité et confidentialité';

  @override
  String get sectionAppearance => 'Apparence et langue';

  @override
  String get sectionAbout => 'À propos et diagnostics';

  @override
  String get protocolAuto => 'Auto (Recommandé)';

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
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get splitTunneling => 'Split Tunneling';

  @override
  String splitTunnelingSubtitle(int count) {
    return '$count app(s) bypassing VPN';
  }

  @override
  String get dnsLeakProtection => 'Protection fuite DNS (DoH/DoT)';

  @override
  String get dnsLeakProtectionSubtitle =>
      'Route all DNS queries through the encrypted tunnel';

  @override
  String get ipv6LeakProtection => 'Bloquer les fuites IPv6';

  @override
  String get ipv6LeakProtectionSubtitle =>
      'Capture IPv6 inside TUN to prevent ISP bypass';

  @override
  String get killSwitch => 'Kill Switch et VPN permanent';

  @override
  String get killSwitchSubtitle =>
      'Hold TUN interface during reconnects to stop leaks';

  @override
  String get killSwitchGuide => 'Open Android Always-On VPN Settings';

  @override
  String get killSwitchGuideSubtitle =>
      'Enable \"Always-on VPN\" and \"Block connections without VPN\"';

  @override
  String get darkMode => 'Thème sombre';

  @override
  String get darkModeSubtitle => 'Low GPU overhead dark-first interface';

  @override
  String get language => 'Langue';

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
  String get close => 'Fermer';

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
