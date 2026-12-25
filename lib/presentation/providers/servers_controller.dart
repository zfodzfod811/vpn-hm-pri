import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/ping_checker.dart';
import '../../core/network/pinned_http_client.dart';
import '../../core/platform/vpn_platform_channel.dart';
import '../../core/security/config_validator.dart';
import '../../core/security/secure_storage_service.dart';
import '../../data/parsers/subscription_parser.dart';
import '../../domain/entities/vpn_server.dart';
import '../../features/servers/data/github_sync_service.dart';
import '../../features/servers/models/subscription_payload.dart';
import '../../features/servers/models/vpn_node.dart';
import 'app_providers.dart';

class ServersState {
  const ServersState({
    this.servers = const <VpnServer>[],
    this.selectedServerId,
    this.isSyncing = false,
    this.isPinging = false,
    this.favoritesOnly = false,
    this.searchQuery = '',
    this.errorKey,
    this.syncMetadata = const SyncMetadata(),
    this.activeNodeRemoved = false,
    this.lastSyncStatus,
  });

  final List<VpnServer> servers;
  final String? selectedServerId;
  final bool isSyncing;
  final bool isPinging;
  final bool favoritesOnly;
  final String searchQuery;
  final String? errorKey;
  final SyncMetadata syncMetadata;
  final bool activeNodeRemoved;
  final SyncOutcomeStatus? lastSyncStatus;

  ServersState copyWith({
    List<VpnServer>? servers,
    String? selectedServerId,
    bool? isSyncing,
    bool? isPinging,
    bool? favoritesOnly,
    String? searchQuery,
    String? errorKey,
    bool clearError = false,
    SyncMetadata? syncMetadata,
    bool? activeNodeRemoved,
    SyncOutcomeStatus? lastSyncStatus,
  }) {
    return ServersState(
      servers: servers ?? this.servers,
      selectedServerId: selectedServerId ?? this.selectedServerId,
      isSyncing: isSyncing ?? this.isSyncing,
      isPinging: isPinging ?? this.isPinging,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      searchQuery: searchQuery ?? this.searchQuery,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      syncMetadata: syncMetadata ?? this.syncMetadata,
      activeNodeRemoved: activeNodeRemoved ?? this.activeNodeRemoved,
      lastSyncStatus: lastSyncStatus ?? this.lastSyncStatus,
    );
  }
}

class ServersController extends StateNotifier<ServersState> {
  ServersController({
    required SecureStorageService storage,
    required PinnedHttpClient httpClient,
    required PingChecker pingChecker,
    required VpnPlatformChannel platform,
    required GitHubSyncService githubSync,
    required Ref ref,
  })  : _storage = storage,
        _httpClient = httpClient,
        _pingChecker = pingChecker,
        _platform = platform,
        _githubSync = githubSync,
        _ref = ref,
        super(const ServersState()) {
    _hydrate();
    _listenNativeSyncEvents();
  }

  final SecureStorageService _storage;
  final PinnedHttpClient _httpClient;
  final PingChecker _pingChecker;
  final VpnPlatformChannel _platform;
  final GitHubSyncService _githubSync;
  final Ref _ref;
  StreamSubscription<Map<String, dynamic>>? _nativeSyncSub;

  Future<void> _hydrate() async {
    final stored = await _storage.loadServers();
    final selectedId = await _storage.loadSelectedServerId();
    final syncMeta = await _githubSync.loadMetadata();

    final initial = stored.isNotEmpty ? stored : _seedDemoCatalog();
    state = state.copyWith(
      servers: initial,
      selectedServerId:
          selectedId ?? (initial.isNotEmpty ? initial.first.id : null),
      syncMetadata: syncMeta,
    );

    // Pull any subscription payload fetched silently in the background by WorkManager.
    await _consumeBackgroundCache();
  }

  void _listenNativeSyncEvents() {
    try {
      _nativeSyncSub = _platform.syncEventsStream().listen(
        (Map<String, dynamic> event) async {
          final status = event['status'] as String?;
          if (status == 'updated') {
            await _consumeBackgroundCache();
          } else if (status == 'not_modified') {
            final ts = (event['updatedAtMs'] is num)
                ? (event['updatedAtMs'] as num).toInt()
                : DateTime.now().millisecondsSinceEpoch;
            final nextMeta = state.syncMetadata.copyWith(lastSyncedAtMs: ts);
            state = state.copyWith(
              syncMetadata: nextMeta,
              lastSyncStatus: SyncOutcomeStatus.notModified,
            );
            await _githubSync.saveMetadata(nextMeta);
          }
        },
        onError: (_) {},
      );
    } catch (_) {
      // Safe fallback outside Android runtime.
    }
  }

  Future<void> _consumeBackgroundCache() async {
    try {
      final cached = await _platform.consumeCachedSubscription();
      final payload = cached?['payload'] as String?;
      final updatedAtMs = cached?['updatedAtMs'] as int?;
      if (payload == null || payload.isEmpty) return;

      final lastKnown = state.syncMetadata.lastSyncedAtMs ?? 0;
      if (updatedAtMs != null && updatedAtMs <= lastKnown) return;

      // Try strict GitHub `servers.json` schema first (ETag/SHA-256 aware).
      if (payload.contains('"nodes"') && payload.contains('"ttl_seconds"')) {
        final result = await _githubSync.ingestBackgroundPayload(
          rawJson: payload,
          etag: cached?['etag'] as String?,
          lastModified: cached?['lastModified'] as String?,
          expectedSha256Hex: cached?['sha256Hex'] as String?,
        );
        if (result.status == SyncOutcomeStatus.updated) {
          await _applySyncResult(result);
          return;
        }
      }

      await _mergeSubscriptionPayload(
        payload,
        dropDead: true,
        timestampMs: updatedAtMs,
      );
    } catch (_) {
      // Safe no-op outside Android runtime.
    }
  }

  Future<void> toggleAutoSync(bool enabled) async {
    final next = state.syncMetadata.copyWith(autoSyncEnabled: enabled);
    state = state.copyWith(syncMetadata: next);
    await _githubSync.saveMetadata(next);

    final settings = _ref.read(settingsControllerProvider);
    try {
      if (enabled && ConfigValidator.isValidSubscriptionUrl(settings.subscriptionUrl)) {
        await _platform.scheduleSubscriptionSync(
          url: settings.subscriptionUrl,
          intervalHours: settings.syncIntervalHours,
          certPinSha256: settings.subscriptionCertPin,
        );
      } else {
        await _platform.cancelSubscriptionSync();
      }
    } catch (_) {}
  }

  void dismissActiveNodeBanner() {
    state = state.copyWith(activeNodeRemoved: false);
  }

  Future<void> selectServer(String id) async {
    state = state.copyWith(selectedServerId: id, activeNodeRemoved: false);
    await _storage.saveSelectedServerId(id);
  }

  Future<void> toggleFavorite(String id) async {
    final next = state.servers
        .map((VpnServer s) =>
            s.id == id ? s.copyWith(isFavorite: !s.isFavorite) : s)
        .toList();
    state = state.copyWith(servers: next);
    await _storage.saveServers(next);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFavoritesOnly(bool value) {
    state = state.copyWith(favoritesOnly: value);
  }

  Future<void> deleteCustomServer(String id) async {
    final next = state.servers.where((VpnServer s) => s.id != id).toList();
    state = state.copyWith(
      servers: next,
      selectedServerId: state.selectedServerId == id
          ? (next.isNotEmpty ? next.first.id : null)
          : state.selectedServerId,
    );
    await _storage.saveServers(next);
  }

  /// Imports user-supplied URI(s), Base64 bundle, Clash YAML, or JSON config.
  Future<int> importManualPayload(String raw) async {
    final parsed = SubscriptionParser.parsePayload(
      raw,
      isCustom: true,
      sourceId: 'manual',
    );
    if (parsed.isEmpty) return 0;

    final existingById = <String, VpnServer>{
      for (final s in state.servers) s.id: s,
    };
    for (final s in parsed) {
      existingById[s.id] = s;
    }
    final merged = existingById.values.toList();
    state = state.copyWith(
      servers: merged,
      selectedServerId: parsed.first.id,
      clearError: true,
    );
    await _storage.saveServers(merged);
    await _storage.saveSelectedServerId(parsed.first.id);
    return parsed.length;
  }

  /// Performs conditional HTTP (`ETag` + `If-None-Match` + `Last-Modified`) sync
  /// against the GitHub `servers.json` URL, falling back gracefully to legacy parsers
  /// for YAML/Base64/hierarchical formats. Never interrupts an active VPN tunnel.
  Future<int> refreshSubscription({bool force = true}) async {
    final settings = _ref.read(settingsControllerProvider);
    if (!ConfigValidator.isValidSubscriptionUrl(settings.subscriptionUrl)) {
      state = state.copyWith(errorKey: 'invalid_url');
      return -1;
    }

    state = state.copyWith(isSyncing: true, clearError: true);

    final result = await _githubSync.syncFromGitHub(
      settings.subscriptionUrl,
      force: force,
    );

    if (result.status == SyncOutcomeStatus.notModified) {
      state = state.copyWith(
        isSyncing: false,
        syncMetadata: result.metadata,
        lastSyncStatus: SyncOutcomeStatus.notModified,
      );
      if (result.metadata.lastSyncedAtMs != null) {
        await _ref
            .read(settingsControllerProvider.notifier)
            .setLastUpdated(result.metadata.lastSyncedAtMs!);
      }
      return 0;
    }

    if (result.status == SyncOutcomeStatus.updated) {
      return _applySyncResult(result);
    }

    // Legacy fallback for Clash YAML / Base64 / hierarchical countries[] JSON.
    try {
      final raw = await _httpClient.fetchSubscriptionText(
        settings.subscriptionUrl,
        optionalCertPin: settings.subscriptionCertPin,
      );
      final count = await _mergeSubscriptionPayload(
        raw,
        dropDead: true,
        timestampMs: DateTime.now().millisecondsSinceEpoch,
      );
      state = state.copyWith(isSyncing: false);
      return count;
    } catch (_) {
      state = state.copyWith(
        isSyncing: false,
        errorKey: 'sync_failed',
        lastSyncStatus: result.status,
      );
      return -1;
    }
  }

  Future<int> _applySyncResult(SyncResult result) async {
    final vpnStatus = _ref.read(vpnControllerProvider);
    final activeId = state.selectedServerId;
    final removedActive = vpnStatus.isConnected &&
        activeId != null &&
        (result.diff?.removedIds.contains(activeId) ?? false);

    final customServers = state.servers.where((VpnServer s) => s.isCustom).toList();
    final repoServers = result.nodes.map((VpnNode n) => n.toVpnServer()).toList();
    final merged = <VpnServer>[...customServers, ...repoServers];

    state = state.copyWith(
      isSyncing: false,
      servers: merged,
      syncMetadata: result.metadata,
      lastSyncStatus: SyncOutcomeStatus.updated,
      activeNodeRemoved: removedActive,
      selectedServerId: state.selectedServerId ??
          (merged.isNotEmpty ? merged.first.id : null),
    );
    await _storage.saveServers(merged);
    if (result.metadata.lastSyncedAtMs != null) {
      await _ref
          .read(settingsControllerProvider.notifier)
          .setLastUpdated(result.metadata.lastSyncedAtMs!);
    }
    return repoServers.length;
  }

  Future<int> _mergeSubscriptionPayload(
    String raw, {
    required bool dropDead,
    int? timestampMs,
  }) async {
    final parsed = SubscriptionParser.parsePayload(raw, sourceId: 'subscription');
    if (parsed.isEmpty) return 0;

    final favoriteIds = state.servers
        .where((VpnServer s) => s.isFavorite)
        .map((VpnServer s) => s.id)
        .toSet();
    final customNodes = state.servers.where((VpnServer s) => s.isCustom).toList();

    final pinged = await _pingChecker.pingAll(parsed, dropDead: dropDead);
    final working = (pinged.isNotEmpty ? pinged : parsed)
        .map((VpnServer s) => s.copyWith(isFavorite: favoriteIds.contains(s.id)))
        .toList();

    final merged = <VpnServer>[...customNodes, ...working];
    final nowMs = timestampMs ?? DateTime.now().millisecondsSinceEpoch;
    final nextMeta = state.syncMetadata.copyWith(lastSyncedAtMs: nowMs);

    state = state.copyWith(
      servers: merged,
      syncMetadata: nextMeta,
      selectedServerId: state.selectedServerId ??
          (merged.isNotEmpty ? merged.first.id : null),
    );
    await _storage.saveServers(merged);
    await _githubSync.saveMetadata(nextMeta);
    await _ref.read(settingsControllerProvider.notifier).setLastUpdated(nowMs);
    return working.length;
  }

  Future<void> pingAllServers() async {
    if (state.servers.isEmpty || state.isPinging) return;
    state = state.copyWith(isPinging: true);
    final updated = await _pingChecker.pingAll(state.servers, dropDead: false);
    state = state.copyWith(servers: updated, isPinging: false);
    await _storage.saveServers(updated);
  }

  Future<VpnServer?> pickFastestServer(VpnProtocol preferred) async {
    if (state.servers.isEmpty) return null;
    final candidates = preferred == VpnProtocol.auto
        ? state.servers
        : state.servers.where((VpnServer s) => s.protocol == preferred).toList();
    final pool = candidates.isNotEmpty ? candidates : state.servers;

    state = state.copyWith(isPinging: true);
    final ranked = await _pingChecker.pingAll(pool, dropDead: false);
    state = state.copyWith(isPinging: false);

    final fastest = ranked.isNotEmpty ? ranked.first : pool.first;
    await selectServer(fastest.id);
    return fastest;
  }

  @override
  void dispose() {
    _nativeSyncSub?.cancel();
    super.dispose();
  }

  static List<VpnServer> _seedDemoCatalog() {
    return const <VpnServer>[
      VpnServer(
        id: 'demo-de-fra-1',
        name: 'Frankfurt Edge 01',
        countryCode: 'DE',
        countryName: 'Germany',
        city: 'Frankfurt',
        host: 'de-fra-1.vpn.example',
        port: 443,
        protocol: VpnProtocol.vlessReality,
        credentials: <String, dynamic>{
          'uuid': '00000000-0000-4000-8000-000000000001',
          'flow': 'xtls-rprx-vision',
          'sni': 'www.cloudflare.com',
          'fingerprint': 'chrome',
          'publicKey': '',
          'shortId': '',
        },
        latencyMs: 38,
        loadPercent: 18,
      ),
      VpnServer(
        id: 'demo-de-ber-1',
        name: 'Berlin Fast 02',
        countryCode: 'DE',
        countryName: 'Germany',
        city: 'Berlin',
        host: 'de-ber-1.vpn.example',
        port: 443,
        protocol: VpnProtocol.hysteria2,
        credentials: <String, dynamic>{
          'password': 'demo-placeholder-password',
          'sni': 'de-ber-1.vpn.example',
        },
        latencyMs: 44,
        loadPercent: 27,
      ),
      VpnServer(
        id: 'demo-nl-ams-1',
        name: 'Amsterdam Core 01',
        countryCode: 'NL',
        countryName: 'Netherlands',
        city: 'Amsterdam',
        host: 'nl-ams-1.vpn.example',
        port: 443,
        protocol: VpnProtocol.vlessReality,
        credentials: <String, dynamic>{
          'uuid': '00000000-0000-4000-8000-000000000002',
          'flow': 'xtls-rprx-vision',
          'sni': 'www.cloudflare.com',
          'fingerprint': 'chrome',
          'publicKey': '',
          'shortId': '',
        },
        latencyMs: 49,
        loadPercent: 32,
      ),
      VpnServer(
        id: 'demo-tr-ist-1',
        name: 'Istanbul Turbo 01',
        countryCode: 'TR',
        countryName: 'Turkey',
        city: 'Istanbul',
        host: 'tr-ist-1.vpn.example',
        port: 443,
        protocol: VpnProtocol.hysteria2,
        credentials: <String, dynamic>{
          'password': 'demo-placeholder-password',
          'sni': 'tr-ist-1.vpn.example',
        },
        latencyMs: 29,
        loadPercent: 22,
      ),
      VpnServer(
        id: 'demo-ae-dxb-1',
        name: 'Dubai LowPing 01',
        countryCode: 'AE',
        countryName: 'United Arab Emirates',
        city: 'Dubai',
        host: 'ae-dxb-1.vpn.example',
        port: 443,
        protocol: VpnProtocol.trojan,
        credentials: <String, dynamic>{
          'password': 'demo-placeholder-password',
          'sni': 'ae-dxb-1.vpn.example',
        },
        latencyMs: 56,
        loadPercent: 41,
      ),
      VpnServer(
        id: 'demo-gb-lon-1',
        name: 'London Direct 01',
        countryCode: 'GB',
        countryName: 'United Kingdom',
        city: 'London',
        host: 'gb-lon-1.vpn.example',
        port: 51820,
        protocol: VpnProtocol.wireguard,
        credentials: <String, dynamic>{
          'privateKey': 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
          'publicKey': 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=',
          'localAddress': <String>['10.66.66.2/32'],
        },
        latencyMs: 63,
        loadPercent: 35,
      ),
    ];
  }
}
