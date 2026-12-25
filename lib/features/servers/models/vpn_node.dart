import '../../../domain/entities/vpn_server.dart';

/// Validated VPN server node returned by the GitHub-backed subscription engine.
///
/// Mirrors the strict `servers.json` contract while converting cleanly to/from
/// the existing [VpnServer] entity used by the native `sing-box` tunnel service.
class VpnNode {
  const VpnNode({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.country,
    required this.city,
    required this.protocol,
    required this.host,
    required this.port,
    required this.credentials,
    this.latencyMs,
    this.loadPercent = 20,
    this.isAvailable = true,
    this.isStale = false,
    this.isFavorite = false,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String countryCode;
  final String country;
  final String city;
  final VpnProtocol protocol;
  final String host;
  final int port;

  /// Protocol-specific secret fields (UUID, REALITY publicKey/shortId, password, WG keys).
  /// Never logged or displayed in plaintext UI.
  final Map<String, dynamic> credentials;

  final int? latencyMs;
  final int loadPercent;
  final bool isAvailable;
  final bool isStale;
  final bool isFavorite;
  final bool isCustom;

  /// Fingerprint of connection-relevant fields (used for atomic diffing).
  String get configFingerprint =>
      '${protocol.wireValue}|$host|$port|${credentials.entries.map((MapEntry<String, dynamic> e) => '${e.key}=${e.value}').toList()..sort()}';

  VpnNode copyWith({
    String? id,
    String? name,
    String? countryCode,
    String? country,
    String? city,
    VpnProtocol? protocol,
    String? host,
    int? port,
    Map<String, dynamic>? credentials,
    int? latencyMs,
    bool clearLatency = false,
    int? loadPercent,
    bool? isAvailable,
    bool? isStale,
    bool? isFavorite,
    bool? isCustom,
  }) {
    return VpnNode(
      id: id ?? this.id,
      name: name ?? this.name,
      countryCode: countryCode ?? this.countryCode,
      country: country ?? this.country,
      city: city ?? this.city,
      protocol: protocol ?? this.protocol,
      host: host ?? this.host,
      port: port ?? this.port,
      credentials: credentials ?? this.credentials,
      latencyMs: clearLatency ? null : (latencyMs ?? this.latencyMs),
      loadPercent: loadPercent ?? this.loadPercent,
      isAvailable: isAvailable ?? this.isAvailable,
      isStale: isStale ?? this.isStale,
      isFavorite: isFavorite ?? this.isFavorite,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  VpnServer toVpnServer() => VpnServer(
        id: id,
        name: name,
        countryCode: countryCode,
        countryName: country,
        city: city,
        host: host,
        port: port,
        protocol: protocol,
        credentials: credentials,
        latencyMs: latencyMs,
        loadPercent: loadPercent,
        isFavorite: isFavorite,
        isCustom: isCustom,
        sourceId: isCustom ? 'manual' : 'github',
      );

  factory VpnNode.fromVpnServer(VpnServer s, {bool isStale = false}) => VpnNode(
        id: s.id,
        name: s.name,
        countryCode: s.countryCode,
        country: s.countryName,
        city: s.city,
        protocol: s.protocol,
        host: s.host,
        port: s.port,
        credentials: s.credentials,
        latencyMs: s.latencyMs,
        loadPercent: s.loadPercent,
        isAvailable: s.latencyMs == null || s.latencyMs! > 0,
        isStale: isStale,
        isFavorite: s.isFavorite,
        isCustom: s.isCustom,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'country_code': countryCode,
        'country': country,
        'city': city,
        'protocol': protocol.wireValue,
        'host': host,
        'port': port,
        'credentials': credentials,
        'latency_ms': latencyMs,
        'load': loadPercent,
        'is_available': isAvailable,
        'is_stale': isStale,
        'is_favorite': isFavorite,
        'is_custom': isCustom,
      };

  factory VpnNode.fromJson(Map<String, dynamic> json) {
    return VpnNode(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Node').toString(),
      countryCode:
          (json['country_code'] ?? json['countryCode'] ?? 'UN').toString().toUpperCase(),
      country: (json['country'] ?? json['countryName'] ?? 'Global').toString(),
      city: (json['city'] ?? 'Primary').toString(),
      protocol: VpnProtocol.fromWire((json['protocol'] ?? '').toString()),
      host: (json['host'] ?? '').toString(),
      port: (json['port'] is num)
          ? (json['port'] as num).toInt()
          : int.tryParse((json['port'] ?? '').toString()) ?? 0,
      credentials: (json['credentials'] is Map)
          ? Map<String, dynamic>.from(json['credentials'] as Map)
          : <String, dynamic>{},
      latencyMs: (json['latency_ms'] is num)
          ? (json['latency_ms'] as num).toInt()
          : (json['latencyMs'] is num)
              ? (json['latencyMs'] as num).toInt()
              : null,
      loadPercent: (json['load'] is num)
          ? (json['load'] as num).toInt().clamp(0, 100)
          : 25,
      isAvailable: json['is_available'] != false && json['isAvailable'] != false,
      isStale: json['is_stale'] == true || json['isStale'] == true,
      isFavorite: json['is_favorite'] == true || json['isFavorite'] == true,
      isCustom: json['is_custom'] == true || json['isCustom'] == true,
    );
  }
}
