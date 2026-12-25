import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
    Locale('tr'),
    Locale('fa'),
    Locale('ru'),
    Locale('fr'),
    Locale('es'),
    Locale('de'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'VPN HM PRI'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navServers.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get navServers;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @statusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get statusDisconnected;

  /// No description provided for @statusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get statusConnecting;

  /// No description provided for @statusConnected.
  ///
  /// In en, this message translates to:
  /// **'Protected'**
  String get statusConnected;

  /// No description provided for @statusReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get statusReconnecting;

  /// No description provided for @tapToConnect.
  ///
  /// In en, this message translates to:
  /// **'Tap to Connect'**
  String get tapToConnect;

  /// No description provided for @tapToDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Tap to Disconnect'**
  String get tapToDisconnect;

  /// No description provided for @smartAutoConnect.
  ///
  /// In en, this message translates to:
  /// **'Smart Auto-Connect (Fastest)'**
  String get smartAutoConnect;

  /// No description provided for @downloadSpeed.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadSpeed;

  /// No description provided for @uploadSpeed.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get uploadSpeed;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @protocolLabel.
  ///
  /// In en, this message translates to:
  /// **'Protocol'**
  String get protocolLabel;

  /// No description provided for @selectedLocation.
  ///
  /// In en, this message translates to:
  /// **'Selected Location'**
  String get selectedLocation;

  /// No description provided for @noServerSelected.
  ///
  /// In en, this message translates to:
  /// **'No server selected'**
  String get noServerSelected;

  /// No description provided for @selectServerHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a server or tap Smart Auto-Connect'**
  String get selectServerHint;

  /// No description provided for @serversTitle.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get serversTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search country, city, or node…'**
  String get searchHint;

  /// No description provided for @favoritesOnly.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesOnly;

  /// No description provided for @pingAll.
  ///
  /// In en, this message translates to:
  /// **'Ping All'**
  String get pingAll;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {time}'**
  String lastUpdated(String time);

  /// No description provided for @neverUpdated.
  ///
  /// In en, this message translates to:
  /// **'Never updated'**
  String get neverUpdated;

  /// No description provided for @refreshSubscription.
  ///
  /// In en, this message translates to:
  /// **'Refresh Subscription'**
  String get refreshSubscription;

  /// No description provided for @importServer.
  ///
  /// In en, this message translates to:
  /// **'Import Server'**
  String get importServer;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Private Server'**
  String get importTitle;

  /// No description provided for @importHint.
  ///
  /// In en, this message translates to:
  /// **'Paste vless://, hysteria2://, trojan://, wg:// URI, Base64, or JSON config'**
  String get importHint;

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Validate & Import'**
  String get importAction;

  /// No description provided for @scanQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get scanQrHint;

  /// No description provided for @qrOptionalNote.
  ///
  /// In en, this message translates to:
  /// **'Paste decoded QR payload or enable mobile_scanner in pubspec.yaml for live camera scanning.'**
  String get qrOptionalNote;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} server(s) securely.'**
  String importSuccess(int count);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Invalid or unsupported server configuration.'**
  String get importFailed;

  /// No description provided for @noServersFound.
  ///
  /// In en, this message translates to:
  /// **'No matching working servers.'**
  String get noServersFound;

  /// No description provided for @nodesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} nodes'**
  String nodesCount(int count);

  /// No description provided for @citiesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} cities'**
  String citiesCount(int count);

  /// No description provided for @bestLatency.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms'**
  String bestLatency(int ms);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @sectionTunnel.
  ///
  /// In en, this message translates to:
  /// **'Tunnel & Protocol'**
  String get sectionTunnel;

  /// No description provided for @sectionSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription Auto-Update'**
  String get sectionSubscription;

  /// No description provided for @sectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security & Privacy'**
  String get sectionSecurity;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Language'**
  String get sectionAppearance;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About & Diagnostics'**
  String get sectionAbout;

  /// No description provided for @protocolAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto (Recommended)'**
  String get protocolAuto;

  /// No description provided for @subscriptionUrl.
  ///
  /// In en, this message translates to:
  /// **'Subscription URL (HTTPS)'**
  String get subscriptionUrl;

  /// No description provided for @subscriptionPin.
  ///
  /// In en, this message translates to:
  /// **'Optional SPKI SHA-256 Pin'**
  String get subscriptionPin;

  /// No description provided for @updateInterval.
  ///
  /// In en, this message translates to:
  /// **'Update Interval'**
  String get updateInterval;

  /// No description provided for @everyHours.
  ///
  /// In en, this message translates to:
  /// **'Every {hours} hours'**
  String everyHours(int hours);

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @splitTunneling.
  ///
  /// In en, this message translates to:
  /// **'Split Tunneling'**
  String get splitTunneling;

  /// No description provided for @splitTunnelingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} app(s) bypassing VPN'**
  String splitTunnelingSubtitle(int count);

  /// No description provided for @dnsLeakProtection.
  ///
  /// In en, this message translates to:
  /// **'DNS Leak Protection (DoH/DoT)'**
  String get dnsLeakProtection;

  /// No description provided for @dnsLeakProtectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Route all DNS queries through the encrypted tunnel'**
  String get dnsLeakProtectionSubtitle;

  /// No description provided for @ipv6LeakProtection.
  ///
  /// In en, this message translates to:
  /// **'Block IPv6 Leaks'**
  String get ipv6LeakProtection;

  /// No description provided for @ipv6LeakProtectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Capture IPv6 inside TUN to prevent ISP bypass'**
  String get ipv6LeakProtectionSubtitle;

  /// No description provided for @killSwitch.
  ///
  /// In en, this message translates to:
  /// **'Kill Switch & Always-On Guard'**
  String get killSwitch;

  /// No description provided for @killSwitchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hold TUN interface during reconnects to stop leaks'**
  String get killSwitchSubtitle;

  /// No description provided for @killSwitchGuide.
  ///
  /// In en, this message translates to:
  /// **'Open Android Always-On VPN Settings'**
  String get killSwitchGuide;

  /// No description provided for @killSwitchGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable \"Always-on VPN\" and \"Block connections without VPN\"'**
  String get killSwitchGuideSubtitle;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get darkMode;

  /// No description provided for @darkModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Low GPU overhead dark-first interface'**
  String get darkModeSubtitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics & Security Posture'**
  String get diagnostics;

  /// No description provided for @diagnosticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Zero sensitive data exposed'**
  String get diagnosticsSubtitle;

  /// No description provided for @nativeCoreStatus.
  ///
  /// In en, this message translates to:
  /// **'Native Core'**
  String get nativeCoreStatus;

  /// No description provided for @coreBundled.
  ///
  /// In en, this message translates to:
  /// **'libbox.aar bundled'**
  String get coreBundled;

  /// No description provided for @coreStub.
  ///
  /// In en, this message translates to:
  /// **'Stub mode (add libbox.aar)'**
  String get coreStub;

  /// No description provided for @httpsOnlyError.
  ///
  /// In en, this message translates to:
  /// **'Only HTTPS URLs are permitted.'**
  String get httpsOnlyError;

  /// No description provided for @syncComplete.
  ///
  /// In en, this message translates to:
  /// **'Synced {working} working server(s).'**
  String syncComplete(int working);

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Subscription update failed. Keeping cached servers.'**
  String get syncFailed;

  /// No description provided for @vpnPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'VPN permission was denied.'**
  String get vpnPermissionDenied;

  /// No description provided for @loadLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get loadLow;

  /// No description provided for @loadMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get loadMedium;

  /// No description provided for @loadHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get loadHigh;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAll;

  /// No description provided for @copySafe.
  ///
  /// In en, this message translates to:
  /// **'Security Verified'**
  String get copySafe;

  /// No description provided for @autoSyncLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto-Sync'**
  String get autoSyncLabel;

  /// No description provided for @repoVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Repo v{version}'**
  String repoVersionLabel(String version);

  /// No description provided for @lastSyncedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last synced: {time}'**
  String lastSyncedLabel(String time);

  /// No description provided for @manualRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get manualRefresh;

  /// No description provided for @syncUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Already up to date (304)'**
  String get syncUpToDate;

  /// No description provided for @serverUpdatedBanner.
  ///
  /// In en, this message translates to:
  /// **'Server updated — your active node was removed from the list.'**
  String get serverUpdatedBanner;

  /// No description provided for @switchServerAction.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchServerAction;

  /// No description provided for @keepCurrentAction.
  ///
  /// In en, this message translates to:
  /// **'Keep current'**
  String get keepCurrentAction;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fa',
    'fr',
    'ru',
    'tr',
    'ur',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fa':
      return AppLocalizationsFa();
    case 'fr':
      return AppLocalizationsFr();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
