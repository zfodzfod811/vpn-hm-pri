import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/byte_formatter.dart';
import '../../core/utils/flag_emoji.dart';
import '../../domain/entities/vpn_status.dart';
import '../../features/servers/presentation/sync_status_widget.dart';
import '../../l10n/app_localizations.dart';
import '../providers/app_providers.dart';
import '../widgets/connect_ring_button.dart';
import '../widgets/speed_metric_tile.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, required this.onOpenServers});

  final VoidCallback onOpenServers;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _syncTimer(VpnStatus status) {
    if (status.isConnected && status.connectedAtMs > 0) {
      _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        final current = ref.read(vpnControllerProvider);
        if (current.isConnected && current.connectedAtMs > 0) {
          setState(() {
            _elapsed = Duration(
              milliseconds:
                  DateTime.now().millisecondsSinceEpoch - current.connectedAtMs,
            );
          });
        }
      });
    } else {
      _timer?.cancel();
      _timer = null;
      if (_elapsed != Duration.zero) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _elapsed = Duration.zero);
        });
      }
    }
  }

  Future<void> _handleConnectTap() async {
    final l10n = AppLocalizations.of(context);
    final ok = await ref.read(vpnControllerProvider.notifier).toggleConnection();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.vpnPermissionDenied)),
      );
    }
  }

  Future<void> _handleSmartAutoConnect() async {
    final l10n = AppLocalizations.of(context);
    final ok = await ref.read(vpnControllerProvider.notifier).smartAutoConnect();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.vpnPermissionDenied)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(vpnControllerProvider);
    final selected = ref.watch(selectedServerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final serversState = ref.watch(serversControllerProvider);

    _syncTimer(status);

    final statusLabel = switch (status.state) {
      VpnConnectionState.connected => l10n.statusConnected,
      VpnConnectionState.connecting => l10n.statusConnecting,
      VpnConnectionState.reconnecting => l10n.statusReconnecting,
      VpnConnectionState.disconnected => l10n.statusDisconnected,
    };

    final activeProtocol = status.protocol.isNotEmpty
        ? status.protocol
        : (selected?.protocol.displayName ?? settings.preferredProtocol.displayName);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: <Widget>[
            // Top bar with brand & active security pill
            Row(
              children: <Widget>[
                Text(
                  l10n.appTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.lock_rounded,
                        size: 14,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        activeProtocol,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (serversState.activeNodeRemoved) ...<Widget>[
              const SizedBox(height: 12),
              ActiveServerUpdatedBanner(
                onSwitch: () async {
                  final fastest = await ref
                      .read(serversControllerProvider.notifier)
                      .pickFastestServer(settings.preferredProtocol);
                  if (fastest != null) {
                    await ref
                        .read(vpnControllerProvider.notifier)
                        .connectToServer(fastest);
                  }
                  ref
                      .read(serversControllerProvider.notifier)
                      .dismissActiveNodeBanner();
                },
                onKeepCurrent: () => ref
                    .read(serversControllerProvider.notifier)
                    .dismissActiveNodeBanner(),
              ),
            ],
            const SizedBox(height: 24),

            // Status ring & timer
            ConnectRingButton(
              state: status.state,
              onTap: _handleConnectTap,
            ),
            const SizedBox(height: 16),
            Text(
              statusLabel,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              status.isConnected
                  ? formatDuration(_elapsed)
                  : l10n.tapToConnect,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.68),
                  ),
            ),
            const SizedBox(height: 24),

            // Live throughput meters
            Row(
              children: <Widget>[
                SpeedMetricTile(
                  icon: Icons.south_rounded,
                  label: l10n.downloadSpeed,
                  value: formatSpeed(status.downloadBytesPerSec),
                  accentColor: AppTheme.connectedEmerald,
                ),
                const SizedBox(width: 12),
                SpeedMetricTile(
                  icon: Icons.north_rounded,
                  label: l10n.uploadSpeed,
                  value: formatSpeed(status.uploadBytesPerSec),
                  accentColor: AppTheme.accentCyan,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Selected Country + City card
            Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: widget.onOpenServers,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      Text(
                        selected != null
                            ? countryCodeToFlag(selected.countryCode)
                            : '🌐',
                        style: const TextStyle(fontSize: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.selectedLocation,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              selected != null
                                  ? '${selected.countryName} • ${selected.city}'
                                  : l10n.noServerSelected,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            if (selected != null)
                              Text(
                                '${selected.name} • ${selected.protocol.displayName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      if (selected?.latencyMs != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _latencyColor(selected!.latencyMs!)
                                .withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${selected.latencyMs} ms',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _latencyColor(selected.latencyMs!),
                            ),
                          ),
                        ),
                      const SizedBox(width: 6),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Smart Auto-Connect (Fastest Server)
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: serversState.isPinging ? null : _handleSmartAutoConnect,
                icon: serversState.isPinging
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.bolt_rounded),
                label: Text(l10n.smartAutoConnect),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Active security shields summary chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: <Widget>[
                if (settings.dnsLeakProtection)
                  const _ShieldChip(label: 'DoH / DNS Guard'),
                if (settings.blockIpv6Leaks)
                  const _ShieldChip(label: 'IPv6 Block'),
                if (settings.killSwitchEnabled)
                  const _ShieldChip(label: 'Kill Switch'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Color _latencyColor(int ms) {
    if (ms < 80) return AppTheme.connectedEmerald;
    if (ms < 180) return AppTheme.connectingAmber;
    return AppTheme.dangerCoral;
  }
}

class _ShieldChip extends StatelessWidget {
  const _ShieldChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: const Icon(
        Icons.verified_user_outlined,
        size: 15,
        color: AppTheme.connectedEmerald,
      ),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      visualDensity: VisualDensity.compact,
    );
  }
}
