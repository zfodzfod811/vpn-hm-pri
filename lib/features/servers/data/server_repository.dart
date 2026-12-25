import 'dart:async';

import '../models/subscription_payload.dart';
import '../models/vpn_node.dart';
import 'github_sync_service.dart';

/// Hierarchical grouping snapshot pushed to UI listeners in real time:
/// `Map<Country, Map<City, List<VpnNode>>>`.
class ServerCatalogSnapshot {
  const ServerCatalogSnapshot({
    required this.nodes,
    required this.grouped,
    required this.metadata,
    this.lastDiff,
    this.lastStatus,
    this.activeNodeRemoved = false,
  });

  final List<VpnNode> nodes;
  final Map<String, Map<String, List<VpnNode>>> grouped;
  final SyncMetadata metadata;
  final SyncDiffSummary? lastDiff;
  final SyncOutcomeStatus? lastStatus;
  final bool activeNodeRemoved;
}

/// Real-time repository wrapping [GitHubSyncService] with hierarchical
/// `Country -> City -> Node` grouping and broadcast stream emissions.
class ServerRepository {
  ServerRepository({required this.syncService});

  final GitHubSyncService syncService;
  final StreamController<ServerCatalogSnapshot> _controller =
      StreamController<ServerCatalogSnapshot>.broadcast();

  ServerCatalogSnapshot? _latest;

  Stream<ServerCatalogSnapshot> get updates => _controller.stream;
  ServerCatalogSnapshot? get latest => _latest;

  Future<ServerCatalogSnapshot> loadInitial() async {
    final nodes = await syncService.loadCachedNodes();
    final meta = await syncService.loadMetadata();
    final snapshot = ServerCatalogSnapshot(
      nodes: nodes,
      grouped: groupByCountryAndCity(nodes),
      metadata: meta,
    );
    _latest = snapshot;
    _controller.add(snapshot);
    return snapshot;
  }

  Future<SyncResult> syncNow(
    String repoUrl, {
    String? expectedSha256Hex,
    bool force = false,
    String? currentlyConnectedNodeId,
    bool pingNewOrChanged = true,
  }) async {
    final result = await syncService.syncFromGitHub(
      repoUrl,
      expectedSha256Hex: expectedSha256Hex,
      force: force,
      pingNewOrChanged: pingNewOrChanged,
    );

    final activeRemoved = currentlyConnectedNodeId != null &&
        (result.diff?.removedIds.contains(currentlyConnectedNodeId) ?? false);

    final snapshot = ServerCatalogSnapshot(
      nodes: result.nodes,
      grouped: groupByCountryAndCity(result.nodes),
      metadata: result.metadata,
      lastDiff: result.diff,
      lastStatus: result.status,
      activeNodeRemoved: activeRemoved,
    );
    _latest = snapshot;
    _controller.add(snapshot);
    return result;
  }

  /// Groups flat validated nodes into `Map<Country, Map<City, List<VpnNode>>>`,
  /// sorted alphabetically by country/city and ascending by latency inside each city.
  static Map<String, Map<String, List<VpnNode>>> groupByCountryAndCity(
    List<VpnNode> nodes,
  ) {
    final map = <String, Map<String, List<VpnNode>>>{};
    for (final node in nodes) {
      final countryMap =
          map.putIfAbsent(node.country, () => <String, List<VpnNode>>{});
      countryMap.putIfAbsent(node.city, () => <VpnNode>[]).add(node);
    }

    final sorted = <String, Map<String, List<VpnNode>>>{};
    final countries = map.keys.toList()..sort();
    for (final country in countries) {
      final cityMap = map[country]!;
      final sortedCities = <String, List<VpnNode>>{};
      final cities = cityMap.keys.toList()..sort();
      for (final city in cities) {
        final list = List<VpnNode>.from(cityMap[city]!)
          ..sort((VpnNode a, VpnNode b) {
            final la = a.latencyMs ?? 99999;
            final lb = b.latencyMs ?? 99999;
            return la.compareTo(lb);
          });
        sortedCities[city] = list;
      }
      sorted[country] = sortedCities;
    }
    return sorted;
  }

  void dispose() {
    _controller.close();
  }
}
