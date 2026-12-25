import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:yaml/yaml.dart';

import '../../core/security/config_validator.dart';
import '../../domain/entities/vpn_server.dart';
import 'uri_server_parser.dart';

/// Unified subscription parser supporting:
/// 1. Structured Country -> City -> Node JSON (VPN HM PRI native format)
/// 2. Flat JSON server array
/// 3. Base64-encoded URI bundle
/// 4. Clash-compatible YAML (`proxies:`)
/// 5. Plaintext newline-separated URIs
class SubscriptionParser {
  SubscriptionParser._();

  static List<VpnServer> parsePayload(
    String rawPayload, {
    bool isCustom = false,
    String sourceId = 'subscription',
  }) {
    final trimmed = rawPayload.trim();
    if (trimmed.isEmpty || trimmed.length > ConfigValidator.maxPayloadBytes) {
      return <VpnServer>[];
    }

    // 1. JSON formats
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      final jsonServers = _parseJson(trimmed, isCustom: isCustom, sourceId: sourceId);
      if (jsonServers.isNotEmpty) return _dedupe(jsonServers);
    }

    // 2. Clash-compatible YAML
    if (trimmed.contains('proxies:')) {
      final yamlServers = _parseClashYaml(trimmed, isCustom: isCustom, sourceId: sourceId);
      if (yamlServers.isNotEmpty) return _dedupe(yamlServers);
    }

    // 3. Direct URI list
    if (trimmed.contains('://')) {
      final uriServers = _parseUriLines(trimmed, isCustom: isCustom, sourceId: sourceId);
      if (uriServers.isNotEmpty) return _dedupe(uriServers);
    }

    // 4. Base64-encoded URI list
    final decoded = _tryDecodeBase64(trimmed);
    if (decoded != null && decoded.contains('://')) {
      return _dedupe(
        _parseUriLines(decoded, isCustom: isCustom, sourceId: sourceId),
      );
    }

    return <VpnServer>[];
  }

  static List<VpnServer> _parseJson(
    String raw, {
    required bool isCustom,
    required String sourceId,
  }) {
    final results = <VpnServer>[];
    try {
      final decoded = jsonDecode(raw);

      if (decoded is Map<String, dynamic>) {
        // Native VPN HM PRI hierarchical format: countries -> cities -> nodes
        final countries = decoded['countries'];
        if (countries is List) {
          for (final countryEntry in countries) {
            if (countryEntry is! Map) continue;
            final cc = (countryEntry['code'] ?? 'UN').toString().toUpperCase();
            final cname = ConfigValidator.sanitizeLabel(
              (countryEntry['name'] ?? cc).toString(),
              maxLength: 48,
            );
            final cities = countryEntry['cities'];
            if (cities is! List) continue;
            for (final cityEntry in cities) {
              if (cityEntry is! Map) continue;
              final cityName = ConfigValidator.sanitizeLabel(
                (cityEntry['name'] ?? 'Primary').toString(),
                maxLength: 48,
              );
              final nodes = cityEntry['nodes'];
              if (nodes is! List) continue;
              for (final nodeEntry in nodes) {
                if (nodeEntry is! Map) continue;
                final parsed = _nodeFromMap(
                  Map<String, dynamic>.from(nodeEntry),
                  countryCode: cc,
                  countryName: cname,
                  city: cityName,
                  isCustom: isCustom,
                  sourceId: sourceId,
                );
                if (parsed != null) results.add(parsed);
              }
            }
          }
          return results;
        }

        // Single node object or `{ "servers": [...] }`
        final servers = decoded['servers'];
        if (servers is List) {
          for (final item in servers) {
            if (item is Map) {
              final s = VpnServer.fromJson(Map<String, dynamic>.from(item))
                  .copyWith(isCustom: isCustom, sourceId: sourceId);
              if (ConfigValidator.isValidServer(s)) results.add(s);
            }
          }
        } else {
          final single = VpnServer.fromJson(decoded)
              .copyWith(isCustom: isCustom, sourceId: sourceId);
          if (ConfigValidator.isValidServer(single)) results.add(single);
        }
      } else if (decoded is List) {
        for (final item in decoded) {
          if (item is Map) {
            final s = VpnServer.fromJson(Map<String, dynamic>.from(item))
                .copyWith(isCustom: isCustom, sourceId: sourceId);
            if (ConfigValidator.isValidServer(s)) results.add(s);
          }
        }
      }
    } catch (_) {
      return <VpnServer>[];
    }
    return results;
  }

  static VpnServer? _nodeFromMap(
    Map<String, dynamic> map, {
    required String countryCode,
    required String countryName,
    required String city,
    required bool isCustom,
    required String sourceId,
  }) {
    final host = (map['host'] ?? map['server'] ?? '').toString().trim();
    final port = (map['port'] is num)
        ? (map['port'] as num).toInt()
        : int.tryParse((map['port'] ?? '443').toString()) ?? 443;
    final protocol = VpnProtocol.fromWire((map['protocol'] ?? 'vless').toString());
    final name = ConfigValidator.sanitizeLabel((map['name'] ?? '$city Node').toString());
    final creds = (map['credentials'] is Map)
        ? Map<String, dynamic>.from(map['credentials'] as Map)
        : <String, dynamic>{};
    final id = (map['id'] ?? '').toString().isNotEmpty
        ? map['id'].toString()
        : sha256
            .convert(utf8.encode('${protocol.wireValue}|$host|$port|$name'))
            .toString()
            .substring(0, 16);

    final server = VpnServer(
      id: id,
      name: name,
      countryCode: countryCode,
      countryName: countryName,
      city: city,
      host: host,
      port: port,
      protocol: protocol,
      credentials: creds,
      loadPercent: (map['load'] is num)
          ? (map['load'] as num).toInt().clamp(0, 100)
          : 25,
      isCustom: isCustom,
      sourceId: sourceId,
    );
    return ConfigValidator.isValidServer(server) ? server : null;
  }

  static List<VpnServer> _parseClashYaml(
    String raw, {
    required bool isCustom,
    required String sourceId,
  }) {
    final results = <VpnServer>[];
    try {
      final doc = loadYaml(raw);
      if (doc is! YamlMap) return results;
      final proxies = doc['proxies'];
      if (proxies is! YamlList) return results;

      for (final item in proxies) {
        if (item is! YamlMap) continue;
        final type = (item['type'] ?? '').toString().toLowerCase();
        final server = (item['server'] ?? '').toString().trim();
        final port = (item['port'] is num) ? (item['port'] as num).toInt() : 443;
        final name = ConfigValidator.sanitizeLabel((item['name'] ?? server).toString());

        VpnProtocol proto;
        final creds = <String, dynamic>{};

        if (type == 'vless') {
          proto = VpnProtocol.vlessReality;
          creds['uuid'] = (item['uuid'] ?? '').toString();
          creds['flow'] = (item['flow'] ?? 'xtls-rprx-vision').toString();
          creds['sni'] = (item['servername'] ?? server).toString();
          final reality = item['reality-opts'];
          if (reality is YamlMap) {
            creds['publicKey'] = (reality['public-key'] ?? '').toString();
            creds['shortId'] = (reality['short-id'] ?? '').toString();
          }
        } else if (type == 'hysteria2') {
          proto = VpnProtocol.hysteria2;
          creds['password'] = (item['password'] ?? '').toString();
          creds['sni'] = (item['sni'] ?? server).toString();
        } else if (type == 'trojan') {
          proto = VpnProtocol.trojan;
          creds['password'] = (item['password'] ?? '').toString();
          creds['sni'] = (item['sni'] ?? server).toString();
        } else if (type == 'wireguard') {
          proto = VpnProtocol.wireguard;
          creds['privateKey'] = (item['private-key'] ?? '').toString();
          creds['publicKey'] = (item['public-key'] ?? '').toString();
          creds['localAddress'] = <String>[(item['ip'] ?? '10.66.66.2/32').toString()];
        } else {
          continue;
        }

        final node = _nodeFromMap(
          <String, dynamic>{
            'name': name,
            'host': server,
            'port': port,
            'protocol': proto.wireValue,
            'credentials': creds,
          },
          countryCode: 'UN',
          countryName: 'Global',
          city: 'Clash',
          isCustom: isCustom,
          sourceId: sourceId,
        );
        if (node != null) results.add(node);
      }
    } catch (_) {
      return <VpnServer>[];
    }
    return results;
  }

  static List<VpnServer> _parseUriLines(
    String text, {
    required bool isCustom,
    required String sourceId,
  }) {
    final results = <VpnServer>[];
    for (final line in const LineSplitter().convert(text)) {
      final server = UriServerParser.parseUri(
        line,
        isCustom: isCustom,
        sourceId: sourceId,
      );
      if (server != null) results.add(server);
    }
    return results;
  }

  static String? _tryDecodeBase64(String raw) {
    final compact = raw.replaceAll(RegExp(r'\s+'), '');
    if (compact.length < 16) return null;
    try {
      final normalized = base64Url.normalize(compact);
      return utf8.decode(base64Url.decode(normalized), allowMalformed: false);
    } catch (_) {
      try {
        final normalized = base64.normalize(compact);
        return utf8.decode(base64.decode(normalized), allowMalformed: false);
      } catch (_) {
        return null;
      }
    }
  }

  static List<VpnServer> _dedupe(List<VpnServer> input) {
    final seen = <String>{};
    final out = <VpnServer>[];
    for (final s in input) {
      if (seen.add(s.id)) out.add(s);
    }
    return out;
  }
}
