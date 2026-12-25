import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../../../core/network/ping_checker.dart';
import '../../../core/security/config_validator.dart';
import '../models/subscription_payload.dart';
import '../models/vpn_node.dart';

enum SyncOutcomeStatus {
  updated,
  notModified,
  rejected,
  networkError,
  skippedDisabled,
}

class SyncResult {
  const SyncResult({
    required this.status,
    required this.nodes,
    required this.metadata,
    this.diff,
    this.errorMessage,
  });

  final SyncOutcomeStatus status;
  final List<VpnNode> nodes;
  final SyncMetadata metadata;
  final SyncDiffSummary? diff;
  final String? errorMessage;
}

/// Abstract encrypted key-value store so [GitHubSyncService] can be unit tested
/// without an Android Keystore platform channel.
abstract class EncryptedSyncStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class FlutterSecureSyncStore implements EncryptedSyncStore {
  FlutterSecureSyncStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
                resetOnError: true,
              ),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
}

/// Conditional HTTP (`ETag` / `If-None-Match` + `Last-Modified`), SHA-256 verified,
/// atomic GitHub-backed server subscription engine.
class GitHubSyncService {
  GitHubSyncService({
    EncryptedSyncStore? store,
    http.Client? httpClient,
    PingChecker? pingChecker,
    this.allowedHosts = const <String>{
      'raw.githubusercontent.com',
      'gist.githubusercontent.com',
      'cdn.jsdelivr.net',
    },
    this.enforceHostAllowlist = false,
    this.timeout = const Duration(seconds: 15),
  })  : _store = store ?? FlutterSecureSyncStore(),
        _httpClient = httpClient,
        _pingChecker = pingChecker ?? PingChecker();

  final EncryptedSyncStore _store;
  final http.Client? _httpClient;
  final PingChecker _pingChecker;
  final Set<String> allowedHosts;
  final bool enforceHostAllowlist;
  final Duration timeout;

  static const String _kNodesKey = 'gh_sync_nodes_v1';
  static const String _kMetaKey = 'gh_sync_meta_v1';

  Future<List<VpnNode>> loadCachedNodes() async {
    final raw = await _store.read(_kNodesKey);
    if (raw == null || raw.isEmpty) return <VpnNode>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <VpnNode>[];
      return decoded
          .whereType<Map<dynamic, dynamic>>()
          .map((Map<dynamic, dynamic> e) =>
              VpnNode.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return <VpnNode>[];
    }
  }

  Future<SyncMetadata> loadMetadata() async {
    final raw = await _store.read(_kMetaKey);
    if (raw == null || raw.isEmpty) return const SyncMetadata();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return SyncMetadata.fromJson(Map<String, dynamic>.from(decoded));
      }
      return const SyncMetadata();
    } catch (_) {
      return const SyncMetadata();
    }
  }

  Future<void> saveMetadata(SyncMetadata metadata) =>
      _store.write(_kMetaKey, jsonEncode(metadata.toJson()));

  Future<void> saveNodesAtomically(List<VpnNode> nodes) => _store.write(
        _kNodesKey,
        jsonEncode(nodes.map((VpnNode n) => n.toJson()).toList()),
      );

  /// Performs a conditional HTTPS fetch against the GitHub `servers.json` URL.
  ///
  /// * Sends `If-None-Match` (`ETag`) and `If-Modified-Since` (`Last-Modified`).
  /// * On `304 Not Modified`, updates only `lastSyncedAtMs` and preserves cache.
  /// * On `200 OK`, verifies schema + optional `x-checksum-sha256`, diffs against
  ///   cached nodes, pings new/changed nodes concurrently, and swaps cache atomically.
  /// * On any failure or validation error, preserves the last known-good encrypted cache.
  Future<SyncResult> syncFromGitHub(
    String rawUrl, {
    String? expectedSha256Hex,
    bool force = false,
    bool pingNewOrChanged = true,
  }) async {
    final meta = await loadMetadata();
    final cachedNodes = await loadCachedNodes();

    if (!force && !meta.autoSyncEnabled) {
      return SyncResult(
        status: SyncOutcomeStatus.skippedDisabled,
        nodes: cachedNodes,
        metadata: meta,
      );
    }

    if (!ConfigValidator.isValidSubscriptionUrl(rawUrl)) {
      return SyncResult(
        status: SyncOutcomeStatus.rejected,
        nodes: cachedNodes,
        metadata: meta,
        errorMessage: 'Subscription URL must strictly use HTTPS.',
      );
    }

    final uri = Uri.parse(rawUrl.trim());
    if (enforceHostAllowlist && !allowedHosts.contains(uri.host.toLowerCase())) {
      return SyncResult(
        status: SyncOutcomeStatus.rejected,
        nodes: cachedNodes,
        metadata: meta,
        errorMessage: 'Host is not in the allowed GitHub/CDN allowlist.',
      );
    }

    final headers = <String, String>{
      'Accept': 'application/json',
      'User-Agent': 'VPN-HM-PRI/1.0',
      'Cache-Control': 'no-cache',
    };
    if (!force && meta.etag != null && meta.etag!.isNotEmpty) {
      headers['If-None-Match'] = meta.etag!;
    }
    if (!force && meta.lastModified != null && meta.lastModified!.isNotEmpty) {
      headers['If-Modified-Since'] = meta.lastModified!;
    }

    final ownsClient = _httpClient == null;
    final client = _httpClient ?? _buildHardenedClient();

    try {
      final response = await client.get(uri, headers: headers).timeout(timeout);
      final nowMs = DateTime.now().millisecondsSinceEpoch;

      if (response.statusCode == HttpStatus.notModified) {
        final nextMeta = meta.copyWith(lastSyncedAtMs: nowMs);
        await saveMetadata(nextMeta);
        return SyncResult(
          status: SyncOutcomeStatus.notModified,
          nodes: cachedNodes,
          metadata: nextMeta,
          diff: SyncDiffSummary(
            added: 0,
            removed: 0,
            unchanged: cachedNodes.where((VpnNode n) => !n.isStale).length,
            removedIds: const <String>{},
          ),
        );
      }

      if (response.statusCode != HttpStatus.ok) {
        return SyncResult(
          status: SyncOutcomeStatus.networkError,
          nodes: cachedNodes,
          metadata: meta,
          errorMessage: 'HTTP ${response.statusCode}',
        );
      }

      if (response.bodyBytes.length > SubscriptionPayload.maxPayloadBytes) {
        return SyncResult(
          status: SyncOutcomeStatus.rejected,
          nodes: cachedNodes,
          metadata: meta,
          errorMessage: 'Payload exceeds maximum allowed size (2 MB).',
        );
      }

      final headerSha = response.headers['x-checksum-sha256'];
      final pinSha = (expectedSha256Hex != null && expectedSha256Hex.isNotEmpty)
          ? expectedSha256Hex
          : headerSha;

      final payload = SubscriptionPayload.parseAndValidate(
        response.body,
        expectedSha256Hex: pinSha,
      );

      // Compute atomic diff against previous cache.
      final previousById = <String, VpnNode>{
        for (final node in cachedNodes) node.id: node,
      };
      final incomingIds = payload.nodes.map((VpnNode n) => n.id).toSet();
      final removedIds = previousById.values
          .where((VpnNode n) => !n.isCustom && !incomingIds.contains(n.id))
          .map((VpnNode n) => n.id)
          .toSet();

      var addedCount = 0;
      var unchangedCount = 0;
      final newOrChangedIndices = <int>[];
      final merged = <VpnNode>[];

      // Preserve user custom private nodes untouched.
      for (final old in cachedNodes.where((VpnNode n) => n.isCustom)) {
        merged.add(old);
      }

      for (final incoming in payload.nodes) {
        final prev = previousById[incoming.id];
        if (prev == null) {
          addedCount++;
          newOrChangedIndices.add(merged.length);
          merged.add(incoming);
        } else if (prev.configFingerprint != incoming.configFingerprint) {
          newOrChangedIndices.add(merged.length);
          merged.add(incoming.copyWith(isFavorite: prev.isFavorite));
        } else {
          unchangedCount++;
          merged.add(
            incoming.copyWith(
              isFavorite: prev.isFavorite,
              latencyMs: prev.latencyMs,
              isAvailable: prev.isAvailable,
            ),
          );
        }
      }

      // Ping only newly added or modified nodes concurrently to save battery.
      if (pingNewOrChanged && newOrChangedIndices.isNotEmpty) {
        final targets = newOrChangedIndices
            .map((int i) => merged[i].toVpnServer())
            .toList();
        final checked = await _pingChecker.pingAll(targets, dropDead: false);
        final checkedById = <String, int?>{
          for (final s in checked) s.id: s.latencyMs,
        };
        for (final i in newOrChangedIndices) {
          final ms = checkedById[merged[i].id];
          merged[i] = merged[i].copyWith(
            latencyMs: ms,
            clearLatency: ms == null,
            isAvailable: ms != null,
          );
        }
      }

      final nextMeta = meta.copyWith(
        etag: response.headers['etag'] ?? meta.etag,
        lastModified: response.headers['last-modified'] ?? meta.lastModified,
        sha256Hex: payload.sha256Hex,
        repoVersion: payload.version,
        repoUpdatedAtMs: payload.updatedAt.millisecondsSinceEpoch,
        lastSyncedAtMs: nowMs,
        ttlSeconds: payload.ttlSeconds,
      );

      // Atomic cache commit: nodes first, then metadata matching those nodes.
      await saveNodesAtomically(merged);
      await saveMetadata(nextMeta);

      return SyncResult(
        status: SyncOutcomeStatus.updated,
        nodes: merged,
        metadata: nextMeta,
        diff: SyncDiffSummary(
          added: addedCount,
          removed: removedIds.length,
          unchanged: unchangedCount,
          removedIds: removedIds,
        ),
      );
    } on FormatException catch (e) {
      // Strictly reject invalid payload & keep last known-good encrypted cache.
      return SyncResult(
        status: SyncOutcomeStatus.rejected,
        nodes: cachedNodes,
        metadata: meta,
        errorMessage: e.message,
      );
    } catch (_) {
      return SyncResult(
        status: SyncOutcomeStatus.networkError,
        nodes: cachedNodes,
        metadata: meta,
        errorMessage: 'Network fetch failed; keeping cached servers.',
      );
    } finally {
      if (ownsClient) {
        client.close();
      }
    }
  }

  /// Processes a raw JSON payload fetched in background by native `WorkManager`.
  Future<SyncResult> ingestBackgroundPayload({
    required String rawJson,
    String? etag,
    String? lastModified,
    String? expectedSha256Hex,
  }) async {
    final meta = await loadMetadata();
    final cachedNodes = await loadCachedNodes();

    try {
      final payload = SubscriptionPayload.parseAndValidate(
        rawJson,
        expectedSha256Hex: expectedSha256Hex,
      );
      if (payload.sha256Hex == meta.sha256Hex) {
        final nextMeta = meta.copyWith(
          lastSyncedAtMs: DateTime.now().millisecondsSinceEpoch,
        );
        await saveMetadata(nextMeta);
        return SyncResult(
          status: SyncOutcomeStatus.notModified,
          nodes: cachedNodes,
          metadata: nextMeta,
        );
      }

      final previousById = <String, VpnNode>{
        for (final node in cachedNodes) node.id: node,
      };
      final incomingIds = payload.nodes.map((VpnNode n) => n.id).toSet();
      final removedIds = previousById.values
          .where((VpnNode n) => !n.isCustom && !incomingIds.contains(n.id))
          .map((VpnNode n) => n.id)
          .toSet();

      var added = 0;
      var unchanged = 0;
      final merged = <VpnNode>[
        ...cachedNodes.where((VpnNode n) => n.isCustom),
      ];
      for (final node in payload.nodes) {
        final prev = previousById[node.id];
        if (prev == null) {
          added++;
          merged.add(node);
        } else {
          if (prev.configFingerprint == node.configFingerprint) unchanged++;
          merged.add(node.copyWith(
            isFavorite: prev.isFavorite,
            latencyMs: prev.latencyMs,
          ));
        }
      }

      final nextMeta = meta.copyWith(
        etag: etag ?? meta.etag,
        lastModified: lastModified ?? meta.lastModified,
        sha256Hex: payload.sha256Hex,
        repoVersion: payload.version,
        repoUpdatedAtMs: payload.updatedAt.millisecondsSinceEpoch,
        lastSyncedAtMs: DateTime.now().millisecondsSinceEpoch,
        ttlSeconds: payload.ttlSeconds,
      );
      await saveNodesAtomically(merged);
      await saveMetadata(nextMeta);

      return SyncResult(
        status: SyncOutcomeStatus.updated,
        nodes: merged,
        metadata: nextMeta,
        diff: SyncDiffSummary(
          added: added,
          removed: removedIds.length,
          unchanged: unchanged,
          removedIds: removedIds,
        ),
      );
    } on FormatException catch (e) {
      return SyncResult(
        status: SyncOutcomeStatus.rejected,
        nodes: cachedNodes,
        metadata: meta,
        errorMessage: e.message,
      );
    }
  }

  http.Client _buildHardenedClient() {
    final io = HttpClient(context: SecurityContext.defaultContext)
      ..connectionTimeout = timeout
      ..idleTimeout = const Duration(seconds: 5);
    // Strict system CA validation only — zero trust-all SSL bypass.
    io.badCertificateCallback =
        (X509Certificate cert, String host, int port) => false;
    return IOClient(io);
  }
}
