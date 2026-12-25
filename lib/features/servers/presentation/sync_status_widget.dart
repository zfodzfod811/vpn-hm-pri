import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../models/subscription_payload.dart';

/// Compact RTL/LTR-safe status card displaying GitHub subscription sync state:
/// * Last synced timestamp
/// * Repository version / updated timestamp
/// * Auto-sync toggle
/// * Manual refresh button
class SyncStatusWidget extends StatelessWidget {
  const SyncStatusWidget({
    super.key,
    required this.metadata,
    required this.isSyncing,
    required this.onToggleAutoSync,
    required this.onManualRefresh,
  });

  final SyncMetadata metadata;
  final bool isSyncing;
  final ValueChanged<bool> onToggleAutoSync;
  final VoidCallback onManualRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = DateFormat('MMM d, HH:mm');

    final lastSyncedText = metadata.lastSyncedAtMs != null
        ? l10n.lastSyncedLabel(
            fmt.format(DateTime.fromMillisecondsSinceEpoch(metadata.lastSyncedAtMs!)),
          )
        : l10n.neverUpdated;

    final repoVersionText = metadata.repoVersion != null && metadata.repoVersion!.isNotEmpty
        ? l10n.repoVersionLabel(metadata.repoVersion!)
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  isSyncing ? Icons.sync_rounded : Icons.cloud_done_outlined,
                  size: 18,
                  color: metadata.autoSyncEnabled
                      ? AppTheme.connectedEmerald
                      : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        lastSyncedText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      if (repoVersionText != null)
                        Text(
                          repoVersionText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.65),
                              ),
                        ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: isSyncing ? null : onManualRefresh,
                  icon: isSyncing
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded, size: 17),
                  label: Text(l10n.manualRefresh),
                ),
              ],
            ),
            const Divider(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.autoSyncLabel,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                SizedBox(
                  height: 30,
                  child: Switch.adaptive(
                    value: metadata.autoSyncEnabled,
                    onChanged: onToggleAutoSync,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Non-intrusive banner shown when the user's currently connected node was
/// removed from the updated GitHub repository list. Preserves the active tunnel
/// until the user explicitly chooses to switch.
class ActiveServerUpdatedBanner extends StatelessWidget {
  const ActiveServerUpdatedBanner({
    super.key,
    required this.onSwitch,
    required this.onKeepCurrent,
  });

  final VoidCallback onSwitch;
  final VoidCallback onKeepCurrent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      color: AppTheme.connectingAmber.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppTheme.connectingAmber.withValues(alpha: 0.55)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppTheme.connectingAmber,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.serverUpdatedBanner,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                TextButton(
                  onPressed: onKeepCurrent,
                  child: Text(l10n.keepCurrentAction),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(
                  onPressed: onSwitch,
                  child: Text(l10n.switchServerAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
