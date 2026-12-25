// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'VPN HM PRI';

  @override
  String get navHome => 'Inicio';

  @override
  String get navServers => 'Servidores';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get statusDisconnected => 'Desconectado';

  @override
  String get statusConnecting => 'Conectando…';

  @override
  String get statusConnected => 'Protegido';

  @override
  String get statusReconnecting => 'Reconectando…';

  @override
  String get tapToConnect => 'Toca para conectar';

  @override
  String get tapToDisconnect => 'Toca para desconectar';

  @override
  String get smartAutoConnect => 'Conexión automática (Más rápido)';

  @override
  String get downloadSpeed => 'Descarga';

  @override
  String get uploadSpeed => 'Subida';

  @override
  String get durationLabel => 'Duración';

  @override
  String get protocolLabel => 'Protocolo';

  @override
  String get selectedLocation => 'Ubicación seleccionada';

  @override
  String get noServerSelected => 'Ningún servidor seleccionado';

  @override
  String get selectServerHint => 'Choose a server or tap Smart Auto-Connect';

  @override
  String get serversTitle => 'Servidores';

  @override
  String get searchHint => 'Buscar país, ciudad o nodo…';

  @override
  String get favoritesOnly => 'Favoritos';

  @override
  String get pingAll => 'Medir ping';

  @override
  String lastUpdated(String time) {
    return 'Última actualización: $time';
  }

  @override
  String get neverUpdated => 'Nunca actualizado';

  @override
  String get refreshSubscription => 'Actualizar suscripción';

  @override
  String get importServer => 'Importar servidor';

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
  String get settingsTitle => 'Ajustes';

  @override
  String get sectionTunnel => 'Túnel y protocolo';

  @override
  String get sectionSubscription => 'Actualización automática';

  @override
  String get sectionSecurity => 'Seguridad y privacidad';

  @override
  String get sectionAppearance => 'Apariencia e idioma';

  @override
  String get sectionAbout => 'Acerca de y diagnóstico';

  @override
  String get protocolAuto => 'Auto (Recomendado)';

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
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get splitTunneling => 'Túnel dividido';

  @override
  String splitTunnelingSubtitle(int count) {
    return '$count app(s) bypassing VPN';
  }

  @override
  String get dnsLeakProtection => 'Protección DNS (DoH/DoT)';

  @override
  String get dnsLeakProtectionSubtitle =>
      'Route all DNS queries through the encrypted tunnel';

  @override
  String get ipv6LeakProtection => 'Bloquear fugas IPv6';

  @override
  String get ipv6LeakProtectionSubtitle =>
      'Capture IPv6 inside TUN to prevent ISP bypass';

  @override
  String get killSwitch => 'Kill Switch y VPN siempre activa';

  @override
  String get killSwitchSubtitle =>
      'Hold TUN interface during reconnects to stop leaks';

  @override
  String get killSwitchGuide => 'Open Android Always-On VPN Settings';

  @override
  String get killSwitchGuideSubtitle =>
      'Enable \"Always-on VPN\" and \"Block connections without VPN\"';

  @override
  String get darkMode => 'Tema oscuro';

  @override
  String get darkModeSubtitle => 'Low GPU overhead dark-first interface';

  @override
  String get language => 'Idioma';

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
  String get close => 'Cerrar';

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
