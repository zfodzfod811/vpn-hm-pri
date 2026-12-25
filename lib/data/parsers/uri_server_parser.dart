import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../core/security/config_validator.dart';
import '../../domain/entities/vpn_server.dart';

/// Strict parser for single-node proxy URIs:
/// `vless://`, `hysteria2://`, `hy2://`, `trojan://`, `wg://`, `wireguard://`.
class UriServerParser {
  UriServerParser._();

  static VpnServer? parseUri(
    String rawLine, {
    bool isCustom = false,
    String sourceId = 'manual',
  }) {
    final trimmed = rawLine.trim();
    if (trimmed.isEmpty || trimmed.length > 4096) return null;

    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.isEmpty) return null;

    final scheme = uri.scheme.toLowerCase();
    final port = uri.hasPort ? uri.port : 443;
    if (!ConfigValidator.isValidHost(uri.host) || !ConfigValidator.isValidPort(port)) {
      return null;
    }

    final rawRemark = uri.fragment.isNotEmpty
        ? Uri.decodeComponent(uri.fragment)
        : uri.host;
    final meta = _extractLocationHint(rawRemark);
    final label = ConfigValidator.sanitizeLabel(rawRemark);

    VpnServer? server;
    switch (scheme) {
      case 'vless':
        server = _parseVless(uri, port, label, meta, isCustom, sourceId);
        break;
      case 'hysteria2':
      case 'hy2':
        server = _parseHysteria2(uri, port, label, meta, isCustom, sourceId);
        break;
      case 'trojan':
        server = _parseTrojan(uri, port, label, meta, isCustom, sourceId);
        break;
      case 'wg':
      case 'wireguard':
        server = _parseWireGuard(uri, port, label, meta, isCustom, sourceId);
        break;
      default:
        return null;
    }

    if (server == null || !ConfigValidator.isValidServer(server)) return null;
    return server;
  }

  static VpnServer? _parseVless(
    Uri uri,
    int port,
    String label,
    _LocationHint meta,
    bool isCustom,
    String sourceId,
  ) {
    final uuid = Uri.decodeComponent(uri.userInfo);
    if (!ConfigValidator.isValidUuid(uuid)) return null;
    final q = uri.queryParameters;

    final credentials = <String, dynamic>{
      'uuid': uuid,
      'flow': ConfigValidator.sanitizeLabel(q['flow'] ?? 'xtls-rprx-vision', maxLength: 32),
      'sni': (q['sni'] ?? q['host'] ?? uri.host).trim(),
      'fingerprint': (q['fp'] ?? 'chrome').trim(),
      'publicKey': (q['pbk'] ?? '').trim(),
      'shortId': (q['sid'] ?? '').trim(),
    };

    return VpnServer(
      id: _stableId('vless', uri.host, port, uuid),
      name: label,
      countryCode: meta.countryCode,
      countryName: meta.countryName,
      city: meta.city,
      host: uri.host,
      port: port,
      protocol: VpnProtocol.vlessReality,
      credentials: credentials,
      isCustom: isCustom,
      sourceId: sourceId,
    );
  }

  static VpnServer? _parseHysteria2(
    Uri uri,
    int port,
    String label,
    _LocationHint meta,
    bool isCustom,
    String sourceId,
  ) {
    final password = Uri.decodeComponent(uri.userInfo);
    if (password.isEmpty) return null;
    final q = uri.queryParameters;

    final credentials = <String, dynamic>{
      'password': password,
      'sni': (q['sni'] ?? uri.host).trim(),
      'obfsPassword': (q['obfs-password'] ?? '').trim(),
      'upMbps': int.tryParse(q['up'] ?? '') ?? 50,
      'downMbps': int.tryParse(q['down'] ?? '') ?? 200,
    };

    return VpnServer(
      id: _stableId('hy2', uri.host, port, password),
      name: label,
      countryCode: meta.countryCode,
      countryName: meta.countryName,
      city: meta.city,
      host: uri.host,
      port: port,
      protocol: VpnProtocol.hysteria2,
      credentials: credentials,
      isCustom: isCustom,
      sourceId: sourceId,
    );
  }

  static VpnServer? _parseTrojan(
    Uri uri,
    int port,
    String label,
    _LocationHint meta,
    bool isCustom,
    String sourceId,
  ) {
    final password = Uri.decodeComponent(uri.userInfo);
    if (password.isEmpty) return null;
    final q = uri.queryParameters;

    return VpnServer(
      id: _stableId('trojan', uri.host, port, password),
      name: label,
      countryCode: meta.countryCode,
      countryName: meta.countryName,
      city: meta.city,
      host: uri.host,
      port: port,
      protocol: VpnProtocol.trojan,
      credentials: <String, dynamic>{
        'password': password,
        'sni': (q['sni'] ?? q['peer'] ?? uri.host).trim(),
      },
      isCustom: isCustom,
      sourceId: sourceId,
    );
  }

  static VpnServer? _parseWireGuard(
    Uri uri,
    int port,
    String label,
    _LocationHint meta,
    bool isCustom,
    String sourceId,
  ) {
    final privateKey = Uri.decodeComponent(uri.userInfo);
    final q = uri.queryParameters;
    final publicKey = (q['publickey'] ?? q['publicKey'] ?? '').trim();
    if (!ConfigValidator.isValidKey(privateKey) ||
        !ConfigValidator.isValidKey(publicKey)) {
      return null;
    }

    final address = (q['address'] ?? '10.66.66.2/32')
        .split(',')
        .map((String s) => s.trim())
        .where((String s) => s.isNotEmpty)
        .toList();

    return VpnServer(
      id: _stableId('wg', uri.host, port, publicKey),
      name: label,
      countryCode: meta.countryCode,
      countryName: meta.countryName,
      city: meta.city,
      host: uri.host,
      port: port,
      protocol: VpnProtocol.wireguard,
      credentials: <String, dynamic>{
        'privateKey': privateKey,
        'publicKey': publicKey,
        'presharedKey': (q['presharedkey'] ?? q['psk'] ?? '').trim(),
        'localAddress': address,
        'mtu': int.tryParse(q['mtu'] ?? '') ?? 1280,
      },
      isCustom: isCustom,
      sourceId: sourceId,
    );
  }

  static String _stableId(String proto, String host, int port, String secret) {
    final digest = sha256.convert(utf8.encode('$proto|$host|$port|$secret'));
    return digest.toString().substring(0, 16);
  }

  /// Extracts Country / City hint from remarks formatted like `DE-Frankfurt-01` or `DE | Frankfurt`.
  static _LocationHint _extractLocationHint(String remark) {
    final match = RegExp(r'^([A-Z]{2})[\s\-_|/]+([^|\-_/]+)', caseSensitive: false)
        .firstMatch(remark.trim());
    if (match != null) {
      final cc = match.group(1)!.toUpperCase();
      final city = ConfigValidator.sanitizeLabel(match.group(2)!, maxLength: 32);
      return _LocationHint(
        countryCode: cc,
        countryName: _countryNames[cc] ?? cc,
        city: city,
      );
    }
    return const _LocationHint(
      countryCode: 'UN',
      countryName: 'Global',
      city: 'Custom',
    );
  }

  static const Map<String, String> _countryNames = <String, String>{
    'DE': 'Germany',
    'NL': 'Netherlands',
    'GB': 'United Kingdom',
    'UK': 'United Kingdom',
    'FR': 'France',
    'TR': 'Turkey',
    'AE': 'United Arab Emirates',
    'US': 'United States',
    'SG': 'Singapore',
    'JP': 'Japan',
    'CH': 'Switzerland',
    'SE': 'Sweden',
    'FI': 'Finland',
    'IT': 'Italy',
    'ES': 'Spain',
    'IQ': 'Iraq',
    'SA': 'Saudi Arabia',
    'QA': 'Qatar',
    'CA': 'Canada',
  };
}

class _LocationHint {
  const _LocationHint({
    required this.countryCode,
    required this.countryName,
    required this.city,
  });

  final String countryCode;
  final String countryName;
  final String city;
}
