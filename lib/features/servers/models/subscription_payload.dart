import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../../core/security/config_validator.dart';
import '../../../domain/entities/vpn_server.dart';
import 'vpn_node.dart';

/// Strict schema validator & model for GitHub-hosted `servers.json`.
///
/// Expected schema:
/// ```json
/// {
///   "version": "2026.12.25-1",
///   "updated_at": "2026-12-25T09:00:00Z",
///   "ttl_seconds": 10800,
///   "nodes": [ ... ]
/// }
/// ```
class SubscriptionPayload {
  const SubscriptionPayload({
    required this.version,
    required this.updatedAt,
    required this.ttlSeconds,
    required this.nodes,
    required this.sha256Hex,
  });

  final String version;
  final DateTime updatedAt;
  final int ttlSeconds;
  final List<VpnNode> nodes;
  final String sha256Hex;

  static const int maxPayloadBytes = 2 * 1024 * 1024; // 2 MB strict DoS cap
  static const int maxNodes = 250;
  static const Set<String> _allowedProtocols = <String>{
    'vless',
    'vless_reality',
    'vless-reality',
    'hysteria2',
    'hy2',
    'trojan',
    'wireguard',
    'wg',
  };

  static final RegExp _controlChars = RegExp(r'[\x00-\x1F\x7F]');
  static final RegExp _injectionPattern = RegExp(
    r'(<script|javascript:|data:text/html|;\s*drop\s+|\$\(|`)',
    caseSensitive: false,
  );
  static final RegExp _countryCodeRegex = RegExp(r'^[A-Z]{2}$');

  /// Validates raw JSON bytes/string strictly. Throws [FormatException] on any
  /// schema violation, oversized body, checksum mismatch, or injection attempt.
  static SubscriptionPayload parseAndValidate(
    String rawBody, {
    String? expectedSha256Hex,
  }) {
    final bytes = utf8.encode(rawBody);
    if (bytes.isEmpty || bytes.length > maxPayloadBytes) {
      throw const FormatException('Subscription payload is empty or exceeds 2 MB.');
    }

    final actualSha256 = sha256.convert(bytes).toString().toLowerCase();
    if (expectedSha256Hex != null && expectedSha256Hex.trim().isNotEmpty) {
      final expected = expectedSha256Hex
          .trim()
          .toLowerCase()
          .replaceFirst(RegExp(r'^sha256[:/]'), '');
      if (!_constantTimeEquals(actualSha256, expected)) {
        throw const FormatException('SHA-256 checksum mismatch.');
      }
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(rawBody);
    } catch (_) {
      throw const FormatException('Subscription payload is not valid JSON.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Root JSON element must be an object.');
    }

    final rawVersion = decoded['version'];
    if (rawVersion == null || rawVersion.toString().trim().isEmpty) {
      throw const FormatException('Missing required field: version.');
    }
    final version = _sanitizeText(rawVersion.toString(), maxLen: 48);

    final rawUpdatedAt = decoded['updated_at'];
    if (rawUpdatedAt == null) {
      throw const FormatException('Missing required field: updated_at.');
    }
    final updatedAt = DateTime.tryParse(rawUpdatedAt.toString());
    if (updatedAt == null) {
      throw const FormatException('Invalid ISO-8601 timestamp: updated_at.');
    }

    final rawTtl = decoded['ttl_seconds'];
    if (rawTtl is! num || rawTtl < 60 || rawTtl > 604800) {
      throw const FormatException('Invalid ttl_seconds (expected 60..604800).');
    }
    final ttlSeconds = rawTtl.toInt();

    final rawNodes = decoded['nodes'];
    if (rawNodes is! List) {
      throw const FormatException('Missing required array: nodes.');
    }
    if (rawNodes.isEmpty) {
      throw const FormatException('Subscription contains zero nodes.');
    }
    if (rawNodes.length > maxNodes) {
      throw const FormatException('Subscription exceeds maximum node limit.');
    }

    final seenIds = <String>{};
    final validNodes = <VpnNode>[];

    for (final entry in rawNodes) {
      if (entry is! Map) {
        throw const FormatException('Malformed node entry (expected object).');
      }
      final map = Map<String, dynamic>.from(entry);
      final node = _parseAndSanitizeNode(map);
      if (node == null) continue;
      if (!seenIds.add(node.id)) {
        // Reject duplicate node IDs to prevent shadowing attacks.
        throw FormatException('Duplicate node id detected: ${node.id}');
      }
      validNodes.add(node);
    }

    if (validNodes.isEmpty) {
      throw const FormatException('No valid nodes passed security validation.');
    }

    return SubscriptionPayload(
      version: version,
      updatedAt: updatedAt.toUtc(),
      ttlSeconds: ttlSeconds,
      nodes: validNodes,
      sha256Hex: actualSha256,
    );
  }

  static VpnNode? _parseAndSanitizeNode(Map<String, dynamic> map) {
    final rawProto = (map['protocol'] ?? '').toString().trim().toLowerCase();
    if (!_allowedProtocols.contains(rawProto)) return null;

    final rawCc = (map['country_code'] ?? map['countryCode'] ?? '')
        .toString()
        .trim()
        .toUpperCase();
    if (!_countryCodeRegex.hasMatch(rawCc)) return null;

    final rawCountry = (map['country'] ?? '').toString();
    final rawCity = (map['city'] ?? '').toString();
    final rawName = (map['name'] ?? '$rawCountry $rawCity').toString();
    final rawHost = (map['host'] ?? '').toString().trim();

    if (_containsInjection(rawCountry) ||
        _containsInjection(rawCity) ||
        _containsInjection(rawName) ||
        _containsInjection(rawHost)) {
      return null;
    }

    final port = (map['port'] is num)
        ? (map['port'] as num).toInt()
        : int.tryParse((map['port'] ?? '').toString()) ?? -1;

    if (!ConfigValidator.isValidHost(rawHost) || !ConfigValidator.isValidPort(port)) {
      return null;
    }

    final creds = (map['credentials'] is Map)
        ? Map<String, dynamic>.from(map['credentials'] as Map)
        : <String, dynamic>{};

    final country = _sanitizeText(rawCountry, maxLen: 48);
    final city = _sanitizeText(rawCity, maxLen: 48);
    final name = _sanitizeText(rawName, maxLen: 64);
    final protocol = VpnProtocol.fromWire(rawProto);
    final providedId = (map['id'] ?? '').toString().trim();
    final id = providedId.isNotEmpty
        ? _sanitizeId(providedId)
        : sha256
            .convert(utf8.encode('${protocol.wireValue}|$rawHost|$port|$name'))
            .toString()
            .substring(0, 16);

    final candidate = VpnNode(
      id: id,
      name: name,
      countryCode: rawCc,
      country: country,
      city: city,
      protocol: protocol,
      host: rawHost,
      port: port,
      credentials: creds,
      loadPercent: (map['load'] is num)
          ? (map['load'] as num).toInt().clamp(0, 100)
          : 25,
      isAvailable: map['is_available'] != false,
    );

    if (!ConfigValidator.isValidServer(candidate.toVpnServer())) {
      return null;
    }
    return candidate;
  }

  static String _sanitizeText(String input, {required int maxLen}) {
    final cleaned = input
        .replaceAll(_controlChars, '')
        .replaceAll(RegExp(r'[<>]'), '')
        .trim();
    if (cleaned.isEmpty) return 'Unknown';
    return cleaned.length > maxLen ? cleaned.substring(0, maxLen) : cleaned;
  }

  static String _sanitizeId(String input) {
    final cleaned = input.replaceAll(RegExp(r'[^a-zA-Z0-9_\-.]'), '');
    if (cleaned.isEmpty) {
      throw const FormatException('Invalid node id.');
    }
    return cleaned.length > 64 ? cleaned.substring(0, 64) : cleaned;
  }

  static bool _containsInjection(String input) =>
      _controlChars.hasMatch(input) || _injectionPattern.hasMatch(input);

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

/// Summary describing atomic differences between cached nodes and a new repo sync.
class SyncDiffSummary {
  const SyncDiffSummary({
    required this.added,
    required this.removed,
    required this.unchanged,
    required this.removedIds,
  });

  final int added;
  final int removed;
  final int unchanged;
  final Set<String> removedIds;

  bool get hasChanges => added > 0 || removed > 0;
}

/// Metadata persisted alongside cached nodes in encrypted storage.
class SyncMetadata {
  const SyncMetadata({
    this.etag,
    this.lastModified,
    this.sha256Hex,
    this.repoVersion,
    this.repoUpdatedAtMs,
    this.lastSyncedAtMs,
    this.ttlSeconds = 10800,
    this.autoSyncEnabled = true,
  });

  final String? etag;
  final String? lastModified;
  final String? sha256Hex;
  final String? repoVersion;
  final int? repoUpdatedAtMs;
  final int? lastSyncedAtMs;
  final int ttlSeconds;
  final bool autoSyncEnabled;

  SyncMetadata copyWith({
    String? etag,
    String? lastModified,
    String? sha256Hex,
    String? repoVersion,
    int? repoUpdatedAtMs,
    int? lastSyncedAtMs,
    int? ttlSeconds,
    bool? autoSyncEnabled,
  }) {
    return SyncMetadata(
      etag: etag ?? this.etag,
      lastModified: lastModified ?? this.lastModified,
      sha256Hex: sha256Hex ?? this.sha256Hex,
      repoVersion: repoVersion ?? this.repoVersion,
      repoUpdatedAtMs: repoUpdatedAtMs ?? this.repoUpdatedAtMs,
      lastSyncedAtMs: lastSyncedAtMs ?? this.lastSyncedAtMs,
      ttlSeconds: ttlSeconds ?? this.ttlSeconds,
      autoSyncEnabled: autoSyncEnabled ?? this.autoSyncEnabled,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'etag': etag,
        'lastModified': lastModified,
        'sha256Hex': sha256Hex,
        'repoVersion': repoVersion,
        'repoUpdatedAtMs': repoUpdatedAtMs,
        'lastSyncedAtMs': lastSyncedAtMs,
        'ttlSeconds': ttlSeconds,
        'autoSyncEnabled': autoSyncEnabled,
      };

  factory SyncMetadata.fromJson(Map<String, dynamic> json) => SyncMetadata(
        etag: json['etag'] as String?,
        lastModified: json['lastModified'] as String?,
        sha256Hex: json['sha256Hex'] as String?,
        repoVersion: json['repoVersion'] as String?,
        repoUpdatedAtMs: (json['repoUpdatedAtMs'] is num)
            ? (json['repoUpdatedAtMs'] as num).toInt()
            : null,
        lastSyncedAtMs: (json['lastSyncedAtMs'] is num)
            ? (json['lastSyncedAtMs'] as num).toInt()
            : null,
        ttlSeconds: (json['ttlSeconds'] is num)
            ? (json['ttlSeconds'] as num).toInt().clamp(60, 604800)
            : 10800,
        autoSyncEnabled: json['autoSyncEnabled'] != false,
      );
}
