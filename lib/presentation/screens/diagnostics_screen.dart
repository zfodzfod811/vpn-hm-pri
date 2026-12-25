import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../providers/app_providers.dart';

/// Displays only non-sensitive runtime & security posture metadata.
/// Never displays UUIDs, private keys, REALITY shortIds, or subscription URLs.
class DiagnosticsScreen extends ConsumerWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final platform = ref.read(vpnPlatformChannelProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.diagnostics)),
      body: FutureBuilder<Map<String, dynamic>>(
        future: platform.getDiagnostics(),
        builder: (
          BuildContext context,
          AsyncSnapshot<Map<String, dynamic>> snapshot,
        ) {
          final data = snapshot.data ?? const <String, dynamic>{};
          final items = <(String, String, bool)>[
            (l10n.nativeCoreStatus, data['nativeCoreBundled'] == true ? l10n.coreBundled : l10n.coreStub, data['nativeCoreBundled'] == true),
            ('App Version', (data['appVersion'] ?? '1.0.0').toString(), true),
            ('Android SDK', (data['androidSdk'] ?? 'N/A').toString(), true),
            ('Supported ABIs', ((data['supportedAbis'] as List?) ?? const <String>['arm64-v8a', 'armeabi-v7a']).join(', '), true),
            ('Cleartext Traffic', data['cleartextAllowed'] == true ? 'Allowed' : 'Blocked (TLS 1.2+)', data['cleartextAllowed'] != true),
            ('Android Backup', data['backupAllowed'] == true ? 'Enabled' : 'Disabled', data['backupAllowed'] != true),
            ('Debuggable', data['debuggable'] == true ? 'Yes (Debug)' : 'No (Hardened)', data['debuggable'] != true),
            ('Always-On VPN', 'Supported', true),
          ];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.verified_user_rounded,
                        color: AppTheme.connectedEmerald,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l10n.diagnosticsSubtitle)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: items.map(((String, String, bool) item) {
                    return ListTile(
                      title: Text(item.$1),
                      subtitle: Text(item.$2),
                      trailing: Icon(
                        item.$3
                            ? Icons.check_circle_rounded
                            : Icons.info_outline_rounded,
                        color: item.$3
                            ? AppTheme.connectedEmerald
                            : AppTheme.connectingAmber,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
