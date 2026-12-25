// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'VPN HM PRI';

  @override
  String get navHome => 'Главная';

  @override
  String get navServers => 'Серверы';

  @override
  String get navSettings => 'Настройки';

  @override
  String get statusDisconnected => 'Отключено';

  @override
  String get statusConnecting => 'Подключение…';

  @override
  String get statusConnected => 'Защищено';

  @override
  String get statusReconnecting => 'Переподключение…';

  @override
  String get tapToConnect => 'Нажмите для подключения';

  @override
  String get tapToDisconnect => 'Нажмите для отключения';

  @override
  String get smartAutoConnect => 'Умное автоподключение (быстрый)';

  @override
  String get downloadSpeed => 'Загрузка';

  @override
  String get uploadSpeed => 'Отдача';

  @override
  String get durationLabel => 'Время';

  @override
  String get protocolLabel => 'Протокол';

  @override
  String get selectedLocation => 'Выбранная локация';

  @override
  String get noServerSelected => 'Сервер не выбран';

  @override
  String get selectServerHint => 'Choose a server or tap Smart Auto-Connect';

  @override
  String get serversTitle => 'Серверы';

  @override
  String get searchHint => 'Поиск страны, города или узла…';

  @override
  String get favoritesOnly => 'Избранное';

  @override
  String get pingAll => 'Проверить пинг';

  @override
  String lastUpdated(String time) {
    return 'Обновлено: $time';
  }

  @override
  String get neverUpdated => 'Не обновлялось';

  @override
  String get refreshSubscription => 'Обновить подписку';

  @override
  String get importServer => 'Импорт сервера';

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
  String get settingsTitle => 'Настройки';

  @override
  String get sectionTunnel => 'Туннель и протокол';

  @override
  String get sectionSubscription => 'Автообновление подписки';

  @override
  String get sectionSecurity => 'Безопасность и приватность';

  @override
  String get sectionAppearance => 'Оформление и язык';

  @override
  String get sectionAbout => 'О приложении и диагностика';

  @override
  String get protocolAuto => 'Авто (рекомендуется)';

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
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get splitTunneling => 'Раздельное туннелирование';

  @override
  String splitTunnelingSubtitle(int count) {
    return '$count app(s) bypassing VPN';
  }

  @override
  String get dnsLeakProtection => 'Защита от утечки DNS';

  @override
  String get dnsLeakProtectionSubtitle =>
      'Route all DNS queries through the encrypted tunnel';

  @override
  String get ipv6LeakProtection => 'Блокировка утечек IPv6';

  @override
  String get ipv6LeakProtectionSubtitle =>
      'Capture IPv6 inside TUN to prevent ISP bypass';

  @override
  String get killSwitch => 'Kill Switch и защита Always-On';

  @override
  String get killSwitchSubtitle =>
      'Hold TUN interface during reconnects to stop leaks';

  @override
  String get killSwitchGuide => 'Open Android Always-On VPN Settings';

  @override
  String get killSwitchGuideSubtitle =>
      'Enable \"Always-on VPN\" and \"Block connections without VPN\"';

  @override
  String get darkMode => 'Тёмная тема';

  @override
  String get darkModeSubtitle => 'Low GPU overhead dark-first interface';

  @override
  String get language => 'Язык';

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
  String get close => 'Закрыть';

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
