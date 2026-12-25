import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/vpn_platform_channel.dart';
import '../../l10n/app_localizations.dart';
import '../providers/app_providers.dart';

class SplitTunnelingScreen extends ConsumerStatefulWidget {
  const SplitTunnelingScreen({super.key});

  @override
  ConsumerState<SplitTunnelingScreen> createState() =>
      _SplitTunnelingScreenState();
}

class _SplitTunnelingScreenState extends ConsumerState<SplitTunnelingScreen> {
  late Future<List<InstalledAppInfo>> _appsFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _appsFuture = ref.read(vpnPlatformChannelProvider).getInstalledApps();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bypassed = ref.watch(settingsControllerProvider).bypassPackages.toSet();
    final settingsCtrl = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.splitTunneling)),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (String v) => setState(() => _query = v.toLowerCase()),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: l10n.searchHint,
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<InstalledAppInfo>>(
              future: _appsFuture,
              builder: (
                BuildContext context,
                AsyncSnapshot<List<InstalledAppInfo>> snapshot,
              ) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final apps = (snapshot.data ?? const <InstalledAppInfo>[])
                    .where((InstalledAppInfo a) =>
                        _query.isEmpty ||
                        a.label.toLowerCase().contains(_query) ||
                        a.packageName.toLowerCase().contains(_query))
                    .toList();

                if (apps.isEmpty) {
                  return Center(child: Text(l10n.noServersFound));
                }

                return ListView.builder(
                  itemCount: apps.length,
                  itemBuilder: (BuildContext context, int index) {
                    final app = apps[index];
                    final isBypassed = bypassed.contains(app.packageName);
                    return CheckboxListTile(
                      value: isBypassed,
                      title: Text(app.label),
                      subtitle: Text(
                        app.packageName,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      onChanged: (bool? checked) {
                        final updated = Set<String>.from(bypassed);
                        if (checked == true) {
                          updated.add(app.packageName);
                        } else {
                          updated.remove(app.packageName);
                        }
                        settingsCtrl.setBypassPackages(updated.toList());
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
