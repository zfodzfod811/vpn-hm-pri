import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/entities/vpn_server.dart';
import '../../l10n/app_localizations.dart';
import '../providers/app_providers.dart';
import 'diagnostics_screen.dart';
import 'split_tunneling_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final settingsCtrl = ref.read(settingsControllerProvider.notifier);

    final currentLang = AppSettings.supportedLanguages.firstWhere(
      (SupportedLanguage l) => l.code == settings.localeCode,
      orElse: () => AppSettings.supportedLanguages.first,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: <Widget>[
          _SectionHeader(title: l10n.sectionTunnel),
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.hub_rounded),
                  title: Text(l10n.protocolLabel),
                  subtitle: Text(
                    settings.preferredProtocol == VpnProtocol.auto
                        ? l10n.protocolAuto
                        : settings.preferredProtocol.displayName,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickProtocol(context, settings.preferredProtocol, settingsCtrl),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.call_split_rounded),
                  title: Text(l10n.splitTunneling),
                  subtitle: Text(
                    l10n.splitTunnelingSubtitle(settings.bypassPackages.length),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SplitTunnelingScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _SectionHeader(title: l10n.sectionSubscription),
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.rss_feed_rounded),
                  title: Text(l10n.subscriptionUrl),
                  subtitle: Text(
                    settings.subscriptionUrl.isEmpty
                        ? l10n.neverUpdated
                        : 'HTTPS • ${Uri.tryParse(settings.subscriptionUrl)?.host ?? ''}',
                  ),
                  trailing: const Icon(Icons.edit_rounded, size: 19),
                  onTap: () => _editSubscriptionDialog(context, ref, settings),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.schedule_rounded),
                  title: Text(l10n.updateInterval),
                  subtitle: Text(l10n.everyHours(settings.syncIntervalHours)),
                  onTap: () => _editSubscriptionDialog(context, ref, settings),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _SectionHeader(title: l10n.sectionSecurity),
          Card(
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  secondary: const Icon(Icons.dns_rounded),
                  title: Text(l10n.dnsLeakProtection),
                  subtitle: Text(l10n.dnsLeakProtectionSubtitle),
                  value: settings.dnsLeakProtection,
                  onChanged: settingsCtrl.setDnsLeakProtection,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.public_off_rounded),
                  title: Text(l10n.ipv6LeakProtection),
                  subtitle: Text(l10n.ipv6LeakProtectionSubtitle),
                  value: settings.blockIpv6Leaks,
                  onChanged: settingsCtrl.setBlockIpv6Leaks,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.gpp_good_rounded),
                  title: Text(l10n.killSwitch),
                  subtitle: Text(l10n.killSwitchSubtitle),
                  value: settings.killSwitchEnabled,
                  onChanged: settingsCtrl.setKillSwitch,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.settings_ethernet_rounded),
                  title: Text(l10n.killSwitchGuide),
                  subtitle: Text(l10n.killSwitchGuideSubtitle),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () async {
                    try {
                      await ref.read(vpnPlatformChannelProvider).openVpnSettings();
                    } catch (_) {}
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _SectionHeader(title: l10n.sectionAppearance),
          Card(
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_rounded),
                  title: Text(l10n.darkMode),
                  subtitle: Text(l10n.darkModeSubtitle),
                  value: settings.darkMode,
                  onChanged: settingsCtrl.setDarkMode,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: Text(l10n.language),
                  subtitle: Text(currentLang.label),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickLanguage(context, settings.localeCode, settingsCtrl),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _SectionHeader(title: l10n.sectionAbout),
          Card(
            child: ListTile(
              leading: const Icon(Icons.security_rounded),
              title: Text(l10n.diagnostics),
              subtitle: Text(l10n.diagnosticsSubtitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DiagnosticsScreen(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickProtocol(
    BuildContext context,
    VpnProtocol current,
    dynamic settingsCtrl,
  ) async {
    final l10n = AppLocalizations.of(context);
    final chosen = await showModalBottomSheet<VpnProtocol>(
      context: context,
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: VpnProtocol.values.map((VpnProtocol p) {
              return ListTile(
                title: Text(
                  p == VpnProtocol.auto ? l10n.protocolAuto : p.displayName,
                ),
                trailing: p == current ? const Icon(Icons.check_rounded) : null,
                onTap: () => Navigator.of(ctx).pop(p),
              );
            }).toList(),
          ),
        );
      },
    );
    if (chosen != null) {
      await settingsCtrl.setProtocol(chosen);
    }
  }

  Future<void> _pickLanguage(
    BuildContext context,
    String currentCode,
    dynamic settingsCtrl,
  ) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: AppSettings.supportedLanguages.map((SupportedLanguage lang) {
              return ListTile(
                title: Text(lang.label),
                subtitle: Text(lang.isRtl ? '${lang.code.toUpperCase()} • RTL' : '${lang.code.toUpperCase()} • LTR'),
                trailing: lang.code == currentCode
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.of(ctx).pop(lang.code),
              );
            }).toList(),
          ),
        );
      },
    );
    if (chosen != null) {
      await settingsCtrl.setLocale(chosen);
    }
  }

  Future<void> _editSubscriptionDialog(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) async {
    final l10n = AppLocalizations.of(context);
    final urlCtrl = TextEditingController(text: settings.subscriptionUrl);
    final pinCtrl = TextEditingController(text: settings.subscriptionCertPin);
    var interval = settings.syncIntervalHours;

    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setState) {
            return AlertDialog(
              title: Text(l10n.sectionSubscription),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: urlCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.subscriptionUrl,
                        hintText: 'https://sub.example.com/nodes.json',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: pinCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.subscriptionPin,
                        hintText: 'sha256/...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: interval,
                      decoration: InputDecoration(labelText: l10n.updateInterval),
                      items: const <int>[1, 3, 6, 12, 24]
                          .map((int h) => DropdownMenuItem<int>(
                                value: h,
                                child: Text(l10n.everyHours(h)),
                              ))
                          .toList(),
                      onChanged: (int? v) {
                        if (v != null) setState(() => interval = v);
                      },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () async {
                    final ok = await ref
                        .read(settingsControllerProvider.notifier)
                        .saveSubscription(
                          url: urlCtrl.text,
                          intervalHours: interval,
                          certPinSha256: pinCtrl.text,
                        );
                    if (!ctx.mounted) return;
                    if (!ok) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(content: Text(l10n.httpsOnlyError)),
                      );
                      return;
                    }
                    Navigator.of(ctx).pop();
                  },
                  child: Text(l10n.save),
                ),
              ],
            );
          },
        );
      },
    );

    urlCtrl.dispose();
    pinCtrl.dispose();
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
