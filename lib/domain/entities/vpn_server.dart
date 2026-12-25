import 'dart:convert';

/// Supported tunneling protocols matching the native `sing-box` core.
enum VpnProtocol {
  auto('auto', 'Auto'),
  vlessReality('vless_reality', 'VLESS REALITY'),
  hysteria2('hysteria2', 'Hysteria 2'),
  trojan('trojan', 'Trojan'),
  wireguard('wireguard', 'WireGuard');

  const VpnProtocol(this.wireValue, this.displayName);

  final String wireValue;
  final String displayName;

  static VpnProtocol fromWire(String raw) {
    final normalized = raw.trim().toLowerCase();
    switch (normalized) {
      case 'vless':
      case 'vless_reality':
      case 'vless-reality':
      case 'reality':
        return VpnProtocol.vlessReality;
      case 'hysteria2':
      case 'hy2':
      case 'hysteria':
        return VpnProtocol.hysteria2;
      case 'trojan':
        return VpnProtocol.trojan;
      case 'wireguard':
      case 'wg':
        return VpnProtocol.wireguard;
      default:
        return VpnProtocol.auto;
    }
  }
}

/// Immutable VPN server node organized hierarchically: Country -> City -> Node.
class VpnServer {
  const VpnServer({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.countryName,
    required this.city,
    required this.host,
    required this.port,
    required this.protocol,
    required this.credentials,
    this.latencyMs,
    this.loadPercent = 20,
    this.isFavorite = false,
    this.isCustom = false,
    this.sourceId = 'subscription',
  });

  final String id;
  final String name;
  final String countryCode;
  final String countryName;
  final String city;
  final String host;
  final int port;
  final VpnProtocol protocol;

  /// Protocol-specific secret parameters (UUID, REALITY publicKey/shortId, password, WG keys).
  /// Never logged or rendered in plaintext UI.
  final Map<String, dynamic> credentials;

  final int? latencyMs;
  final int loadPercent;
  final bool isFavorite;
  final bool isCustom;
  final String sourceId;

  bool get isReachable => latencyMs != null && latencyMs! >= 0;

  VpnServer copyWith({
    String? id,
    String? name,
    String? countryCode,
    String? countryName,
    String? city,
    String? host,
    int? port,
    VpnProtocol? protocol,
    Map<String, dynamic>? credentials,
    int? latencyMs,
    bool clearLatency = false,
    int? loadPercent,
    bool? isFavorite,
    bool? isCustom,
    String? sourceId,
  }) {
    return VpnServer(
      id: id ?? this.id,
      name: name ?? this.name,
      countryCode: countryCode ?? this.countryCode,
      countryName: countryName ?? this.countryName,
      city: city ?? this.city,
      host: host ?? this.host,
      port: port ?? this.port,
      protocol: protocol ?? this.protocol,
      credentials: credentials ?? this.credentials,
      latencyMs: clearLatency ? null : (latencyMs ?? this.latencyMs),
      loadPercent: loadPercent ?? this.loadPercent,
      isFavorite: isFavorite ?? this.isFavorite,
      isCustom: isCustom ?? this.isCustom,
      sourceId: sourceId ?? this.sourceId,
    );
  }

  /// Generates a minimal, hardened `sing-box` JSON configuration for this node.
  /// Routes DNS via encrypted DoH/DoT inside the tunnel and blocks IPv6 bypass leaks.
  String toSingBoxConfigJson({
    required bool dnsLeakProtection,
    required bool blockIpv6Leaks,
  }) {
    final outbound = _buildOutbound();

    final config = <String, dynamic>{
      'log': <String, dynamic>{'level': 'warn', 'timestamp': false},
      'dns': <String, dynamic>{
        'servers': <Map<String, dynamic>>[
          <String, dynamic>{
            'tag': 'secure_dns',
            'address': dnsLeakProtection
                ? 'https://1.1.1.1/dns-query'
                : 'udp://1.1.1.1',
            'detour': 'proxy',
          },
          <String, dynamic>{
            'tag': 'block_dns',
            'address': 'rcode://success',
          },
        ],
        'strategy': blockIpv6Leaks ? 'ipv4_only' : 'prefer_ipv4',
      },
      'inbounds': <Map<String, dynamic>>[
        <String, dynamic>{
          'type': 'tun',
          'tag': 'tun-in',
          'interface_name': 'tun0',
          'inet4_address': '172.19.0.1/30',
          if (blockIpv6Leaks) 'inet6_address': 'fdfe:dcba:9876::1/126',
          'mtu': 1400,
          'auto_route': false,
          'strict_route': true,
          'stack': 'mixed',
          'sniff': true,
          'sniff_override_destination': true,
        },
      ],
      'outbounds': <Map<String, dynamic>>[
        outbound,
        <String, dynamic>{'type': 'direct', 'tag': 'direct'},
        <String, dynamic>{'type': 'block', 'tag': 'block'},
        <String, dynamic>{'type': 'dns', 'tag': 'dns-out'},
      ],
      'route': <String, dynamic>{
        'rules': <Map<String, dynamic>>[
          <String, dynamic>{'protocol': 'dns', 'outbound': 'dns-out'},
          if (blockIpv6Leaks)
            <String, dynamic>{'ip_cidr': <String>['::/0'], 'outbound': 'block'},
        ],
        'final': 'proxy',
        'auto_detect_interface': true,
      },
    };

    return jsonEncode(config);
  }

  Map<String, dynamic> _buildOutbound() {
    switch (protocol) {
      case VpnProtocol.vlessReality:
      case VpnProtocol.auto:
        return <String, dynamic>{
          'type': 'vless',
          'tag': 'proxy',
          'server': host,
          'server_port': port,
          'uuid': credentials['uuid'] ?? '',
          'flow': credentials['flow'] ?? 'xtls-rprx-vision',
          'tls': <String, dynamic>{
            'enabled': true,
            'server_name': credentials['sni'] ?? host,
            'utls': <String, dynamic>{
              'enabled': true,
              'fingerprint': credentials['fingerprint'] ?? 'chrome',
            },
            if ((credentials['publicKey'] as String?)?.isNotEmpty == true)
              'reality': <String, dynamic>{
                'enabled': true,
                'public_key': credentials['publicKey'],
                'short_id': credentials['shortId'] ?? '',
              },
          },
        };
      case VpnProtocol.hysteria2:
        return <String, dynamic>{
          'type': 'hysteria2',
          'tag': 'proxy',
          'server': host,
          'server_port': port,
          'password': credentials['password'] ?? '',
          'up_mbps': credentials['upMbps'] ?? 50,
          'down_mbps': credentials['downMbps'] ?? 200,
          'tls': <String, dynamic>{
            'enabled': true,
            'server_name': credentials['sni'] ?? host,
            'insecure': false,
          },
          if ((credentials['obfsPassword'] as String?)?.isNotEmpty == true)
            'obfs': <String, dynamic>{
              'type': 'salamander',
              'password': credentials['obfsPassword'],
            },
        };
      case VpnProtocol.trojan:
        return <String, dynamic>{
          'type': 'trojan',
          'tag': 'proxy',
          'server': host,
          'server_port': port,
          'password': credentials['password'] ?? '',
          'tls': <String, dynamic>{
            'enabled': true,
            'server_name': credentials['sni'] ?? host,
            'insecure': false,
          },
        };
      case VpnProtocol.wireguard:
        return <String, dynamic>{
          'type': 'wireguard',
          'tag': 'proxy',
          'server': host,
          'server_port': port,
          'local_address': (credentials['localAddress'] as List<dynamic>?) ??
              <String>['10.66.66.2/32'],
          'private_key': credentials['privateKey'] ?? '',
          'peer_public_key': credentials['publicKey'] ?? '',
          if ((credentials['presharedKey'] as String?)?.isNotEmpty == true)
            'pre_shared_key': credentials['presharedKey'],
          'mtu': credentials['mtu'] ?? 1280,
        };
    }
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'countryCode': countryCode,
        'countryName': countryName,
        'city': city,
        'host': host,
        'port': port,
        'protocol': protocol.wireValue,
        'credentials': credentials,
        'latencyMs': latencyMs,
        'loadPercent': loadPercent,
        'isFavorite': isFavorite,
        'isCustom': isCustom,
        'sourceId': sourceId,
      };

  factory VpnServer.fromJson(Map<String, dynamic> json) {
    return VpnServer(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Node').toString(),
      countryCode: (json['countryCode'] ?? json['country_code'] ?? 'UN')
          .toString()
          .toUpperCase(),
      countryName:
          (json['countryName'] ?? json['country_name'] ?? 'Global').toString(),
      city: (json['city'] ?? 'Primary').toString(),
      host: (json['host'] ?? '').toString(),
      port: (json['port'] is num)
          ? (json['port'] as num).toInt()
          : int.tryParse((json['port'] ?? '443').toString()) ?? 443,
      protocol: VpnProtocol.fromWire((json['protocol'] ?? 'vless').toString()),
      credentials: (json['credentials'] is Map)
          ? Map<String, dynamic>.from(json['credentials'] as Map)
          : <String, dynamic>{},
      latencyMs: (json['latencyMs'] is num)
          ? (json['latencyMs'] as num).toInt()
          : null,
      loadPercent: (json['loadPercent'] is num)
          ? (json['loadPercent'] as num).toInt().clamp(0, 100)
          : (json['load'] is num)
              ? (json['load'] as num).toInt().clamp(0, 100)
              : 25,
      isFavorite: json['isFavorite'] == true,
      isCustom: json['isCustom'] == true,
      sourceId: (json['sourceId'] ?? 'subscription').toString(),
    );
  }
}

/// Safe non-secret summary used in logs/diagnostics.
extension VpnServerSafeSummary on VpnServer {
  String get safeDisplayLabel => '$countryName • $city ($name)';
}
