import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/flag_emoji.dart';
import '../../domain/entities/vpn_server.dart';
import '../../features/servers/data/github_sync_service.dart';
import '../../features/servers/presentation/sync_status_widget.dart';
import '../../l10n/app_localizations.dart';
import '../providers/app_providers.dart';
import '../widgets/import_server_sheet.dart';

/// Hierarchical Country -> expandable City -> Node server selector.
class ServersScreen extends ConsumerWidget {
  const ServersScreen({super.key, required this.onServerSelected});

  final VoidCallback onServerSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(serversControllerProvider);
    final controller = ref.read(serversControllerProvider.notifier);

    final query = state.searchQuery.trim().toLowerCase();
    final filtered = state.servers.where((VpnServer s) {
      if (state.favoritesOnly && !s.isFavorite) return false;
      if (query.isEmpty) return true;
      return s.countryName.toLowerCase().contains(query) ||
          s.countryCode.toLowerCase().contains(query) ||
          s.city.toLowerCase().contains(query) ||
          s.name.toLowerCase().contains(query) ||
          s.protocol.displayName.toLowerCase().contains(query);
    }).toList();

    // Group: CountryCode -> City -> Nodes
    final byCountry = <String, Map<String, List<VpnServer>>>{};
    final countryNames = <String, String>{};
    for (final node in filtered) {
      countryNames[node.countryCode] = node.countryName;
      final cities = byCountry.putIfAbsent(
        node.countryCode,
        () => <String, List<VpnServer>>{},
      );
      cities.putIfAbsent(node.city, () => <VpnServer>[]).add(node);
    }

    final countryCodes = byCountry.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.serversTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.pingAll,
            onPressed: state.isPinging ? null : () => controller.pingAllServers(),
            icon: state.isPinging
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.network_ping_rounded),
          ),
          IconButton(
            tooltip: l10n.refreshSubscription,
            onPressed: state.isSyncing
                ? null
                : () => _manualRefresh(context, controller, l10n),
            icon: state.isSyncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => const ImportServerSheet(),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.importServer),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              children: <Widget>[
                if (state.activeNodeRemoved) ...<Widget>[
                  ActiveServerUpdatedBanner(
                    onSwitch: () async {
                      final fastest = await controller.pickFastestServer(
                        ref.read(settingsControllerProvider).preferredProtocol,
                      );
                      if (fastest != null) {
                        await ref
                            .read(vpnControllerProvider.notifier)
                            .connectToServer(fastest);
                      }
                      controller.dismissActiveNodeBanner();
                    },
                    onKeepCurrent: controller.dismissActiveNodeBanner,
                  ),
                  const SizedBox(height: 8),
                ],
                SyncStatusWidget(
                  metadata: state.syncMetadata,
                  isSyncing: state.isSyncing,
                  onToggleAutoSync: controller.toggleAutoSync,
                  onManualRefresh: () => _manualRefresh(context, controller, l10n),
                ),
                const SizedBox(height: 8),
                TextField(
                  onChanged: controller.setSearchQuery,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: l10n.searchHint,
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    FilterChip(
                      selected: state.favoritesOnly,
                      onSelected: controller.setFavoritesOnly,
                      avatar: const Icon(Icons.star_rounded, size: 16),
                      label: Text(l10n.favoritesOnly),
                    ),
                    const Spacer(),
                    Text(
                      l10n.nodesCount(filtered.length),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await controller.refreshSubscription();
              },
              child: countryCodes.isEmpty
                  ? ListView(
                      children: <Widget>[
                        const SizedBox(height: 80),
                        Center(child: Text(l10n.noServersFound)),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                      itemCount: countryCodes.length,
                      itemBuilder: (BuildContext context, int index) {
                        final cc = countryCodes[index];
                        final citiesMap = byCountry[cc]!;
                        final cityNames = citiesMap.keys.toList()..sort();
                        final totalNodes = citiesMap.values.fold<int>(
                          0,
                          (int sum, List<VpnServer> list) => sum + list.length,
                        );
                        final bestMs = _bestLatency(citiesMap.values.expand((List<VpnServer> e) => e));

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: ExpansionTile(
                              initiallyExpanded: query.isNotEmpty || index == 0,
                              leading: Text(
                                countryCodeToFlag(cc),
                                style: const TextStyle(fontSize: 26),
                              ),
                              title: Text(
                                countryNames[cc] ?? cc,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '${l10n.citiesCount(cityNames.length)} • ${l10n.nodesCount(totalNodes)}',
                              ),
                              trailing: bestMs != null
                                  ? _PingBadge(ms: bestMs)
                                  : null,
                              children: cityNames.map((String cityName) {
                                final nodes = citiesMap[cityName]!;
                                return ExpansionTile(
                                  tilePadding: const EdgeInsetsDirectional.only(
                                    start: 28,
                                    end: 16,
                                  ),
                                  leading: const Icon(Icons.location_city_rounded, size: 18),
                                  title: Text(cityName),
                                  subtitle: Text(l10n.nodesCount(nodes.length)),
                                  initiallyExpanded: query.isNotEmpty || cityNames.length == 1,
                                  children: nodes.map((VpnServer node) {
                                    final isSelected =
                                        node.id == state.selectedServerId;
                                    return ListTile(
                                      contentPadding:
                                          const EdgeInsetsDirectional.only(
                                        start: 40,
                                        end: 12,
                                      ),
                                      selected: isSelected,
                                      title: Text(
                                        node.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                      subtitle: Wrap(
                                        spacing: 8,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: <Widget>[
                                          Text(node.protocol.displayName),
                                          Text(
                                            _loadLabel(l10n, node.loadPercent),
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: _loadColor(node.loadPercent),
                                            ),
                                          ),
                                        ],
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          if (node.latencyMs != null)
                                            _PingBadge(ms: node.latencyMs!)
                                          else
                                            Text(
                                              l10n.offline,
                                              style: const TextStyle(fontSize: 11),
                                            ),
                                          IconButton(
                                            icon: Icon(
                                              node.isFavorite
                                                  ? Icons.star_rounded
                                                  : Icons.star_outline_rounded,
                                              size: 20,
                                              color: node.isFavorite
                                                  ? AppTheme.connectingAmber
                                                  : null,
                                            ),
                                            onPressed: () =>
                                                controller.toggleFavorite(node.id),
                                          ),
                                          if (node.isCustom)
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete_outline_rounded,
                                                size: 19,
                                              ),
                                              onPressed: () =>
                                                  controller.deleteCustomServer(node.id),
                                            ),
                                        ],
                                      ),
                                      onTap: () async {
                                        await controller.selectServer(node.id);
                                        onServerSelected();
                                      },
                                    );
                                  }).toList(),
                                );
                              }).toList(),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  static int? _bestLatency(Iterable<VpnServer> nodes) {
    int? best;
    for (final n in nodes) {
      if (n.latencyMs != null && (best == null || n.latencyMs! < best)) {
        best = n.latencyMs;
      }
    }
    return best;
  }

  static String _loadLabel(AppLocalizations l10n, int load) {
    if (load < 40) return l10n.loadLow;
    if (load < 75) return l10n.loadMedium;
    return l10n.loadHigh;
  }

  static Future<void> _manualRefresh(
    BuildContext context,
    dynamic controller,
    AppLocalizations l10n,
  ) async {
    final count = await controller.refreshSubscription(force: true);
    if (!context.mounted) return;
    final lastStatus = controller.state.lastSyncStatus;
    final message = lastStatus == SyncOutcomeStatus.notModified && count == 0
        ? l10n.syncUpToDate
        : (count >= 0 ? l10n.syncComplete(count) : l10n.syncFailed);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  static Color _loadColor(int load) {
    if (load < 40) return AppTheme.connectedEmerald;
    if (load < 75) return AppTheme.connectingAmber;
    return AppTheme.dangerCoral;
  }
}

class _PingBadge extends StatelessWidget {
  const _PingBadge({required this.ms});

  final int ms;

  @override
  Widget build(BuildContext context) {
    final color = ms < 80
        ? AppTheme.connectedEmerald
        : (ms < 180 ? AppTheme.connectingAmber : AppTheme.dangerCoral);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$ms ms',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
