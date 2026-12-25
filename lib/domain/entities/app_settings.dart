import 'vpn_server.dart';

class AppSettings {
  const AppSettings({
    this.preferredProtocol = VpnProtocol.auto,
    this.dnsLeakProtection = true,
    this.blockIpv6Leaks = true,
    this.killSwitchEnabled = true,
    this.darkMode = true,
    this.localeCode = 'ar',
    this.subscriptionUrl = '',
    this.subscriptionCertPin = '',
    this.syncIntervalHours = 6,
    this.lastUpdatedMs,
    this.bypassPackages = const <String>[],
  });

  final VpnProtocol preferredProtocol;
  final bool dnsLeakProtection;
  final bool blockIpv6Leaks;
  final bool killSwitchEnabled;
  final bool darkMode;
  final String localeCode;
  final String subscriptionUrl;
  final String subscriptionCertPin;
  final int syncIntervalHours;
  final int? lastUpdatedMs;
  final List<String> bypassPackages;

  static const List<SupportedLanguage> supportedLanguages = <SupportedLanguage>[
    SupportedLanguage(code: 'ar', label: 'العربية', isRtl: true),
    SupportedLanguage(code: 'en', label: 'English', isRtl: false),
    SupportedLanguage(code: 'tr', label: 'Türkçe', isRtl: false),
    SupportedLanguage(code: 'fa', label: 'فارسی', isRtl: true),
    SupportedLanguage(code: 'ru', label: 'Русский', isRtl: false),
    SupportedLanguage(code: 'fr', label: 'Français', isRtl: false),
    SupportedLanguage(code: 'es', label: 'Español', isRtl: false),
    SupportedLanguage(code: 'de', label: 'Deutsch', isRtl: false),
    SupportedLanguage(code: 'ur', label: 'اردو', isRtl: true),
  ];

  AppSettings copyWith({
    VpnProtocol? preferredProtocol,
    bool? dnsLeakProtection,
    bool? blockIpv6Leaks,
    bool? killSwitchEnabled,
    bool? darkMode,
    String? localeCode,
    String? subscriptionUrl,
    String? subscriptionCertPin,
    int? syncIntervalHours,
    int? lastUpdatedMs,
    List<String>? bypassPackages,
  }) {
    return AppSettings(
      preferredProtocol: preferredProtocol ?? this.preferredProtocol,
      dnsLeakProtection: dnsLeakProtection ?? this.dnsLeakProtection,
      blockIpv6Leaks: blockIpv6Leaks ?? this.blockIpv6Leaks,
      killSwitchEnabled: killSwitchEnabled ?? this.killSwitchEnabled,
      darkMode: darkMode ?? this.darkMode,
      localeCode: localeCode ?? this.localeCode,
      subscriptionUrl: subscriptionUrl ?? this.subscriptionUrl,
      subscriptionCertPin: subscriptionCertPin ?? this.subscriptionCertPin,
      syncIntervalHours: syncIntervalHours ?? this.syncIntervalHours,
      lastUpdatedMs: lastUpdatedMs ?? this.lastUpdatedMs,
      bypassPackages: bypassPackages ?? this.bypassPackages,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'preferredProtocol': preferredProtocol.wireValue,
        'dnsLeakProtection': dnsLeakProtection,
        'blockIpv6Leaks': blockIpv6Leaks,
        'killSwitchEnabled': killSwitchEnabled,
        'darkMode': darkMode,
        'localeCode': localeCode,
        'subscriptionUrl': subscriptionUrl,
        'subscriptionCertPin': subscriptionCertPin,
        'syncIntervalHours': syncIntervalHours,
        'lastUpdatedMs': lastUpdatedMs,
        'bypassPackages': bypassPackages,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      preferredProtocol: VpnProtocol.fromWire(
        (json['preferredProtocol'] ?? 'auto').toString(),
      ),
      dnsLeakProtection: json['dnsLeakProtection'] != false,
      blockIpv6Leaks: json['blockIpv6Leaks'] != false,
      killSwitchEnabled: json['killSwitchEnabled'] != false,
      darkMode: json['darkMode'] != false,
      localeCode: (json['localeCode'] ?? 'ar').toString(),
      subscriptionUrl: (json['subscriptionUrl'] ?? '').toString(),
      subscriptionCertPin: (json['subscriptionCertPin'] ?? '').toString(),
      syncIntervalHours: (json['syncIntervalHours'] is num)
          ? (json['syncIntervalHours'] as num).toInt().clamp(1, 24)
          : 6,
      lastUpdatedMs: (json['lastUpdatedMs'] is num)
          ? (json['lastUpdatedMs'] as num).toInt()
          : null,
      bypassPackages: (json['bypassPackages'] is List)
          ? (json['bypassPackages'] as List<dynamic>)
              .map((dynamic e) => e.toString())
              .toList()
          : const <String>[],
    );
  }
}

class SupportedLanguage {
  const SupportedLanguage({
    required this.code,
    required this.label,
    required this.isRtl,
  });

  final String code;
  final String label;
  final bool isRtl;
}
