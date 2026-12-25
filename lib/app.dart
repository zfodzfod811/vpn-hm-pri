import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/screens/main_shell_screen.dart';

/// Root widget implementing smart adaptive polling via [WidgetsBindingObserver]:
/// * Immediate conditional `ETag` sync on app launch and resume.
/// * Shorter polling cadence (10 min) only while foregrounded & auto-sync is enabled.
/// * Cancels foreground timer when backgrounded, delegating periodic sync to Android `WorkManager`.
class VpnHmPriApp extends ConsumerStatefulWidget {
  const VpnHmPriApp({super.key});

  @override
  ConsumerState<VpnHmPriApp> createState() => _VpnHmPriAppState();
}

class _VpnHmPriAppState extends ConsumerState<VpnHmPriApp>
    with WidgetsBindingObserver {
  Timer? _adaptiveForegroundTimer;
  static const Duration _foregroundPollInterval = Duration(minutes: 10);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runAdaptiveSync();
      _startForegroundPolling();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _runAdaptiveSync();
      _startForegroundPolling();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _adaptiveForegroundTimer?.cancel();
      _adaptiveForegroundTimer = null;
    }
  }

  void _startForegroundPolling() {
    _adaptiveForegroundTimer?.cancel();
    _adaptiveForegroundTimer = Timer.periodic(_foregroundPollInterval, (_) {
      _runAdaptiveSync();
    });
  }

  void _runAdaptiveSync() {
    final settings = ref.read(settingsControllerProvider);
    final servers = ref.read(serversControllerProvider);
    if (!servers.syncMetadata.autoSyncEnabled) return;
    if (settings.subscriptionUrl.isEmpty) return;
    ref
        .read(serversControllerProvider.notifier)
        .refreshSubscription(force: false);
  }

  @override
  void dispose() {
    _adaptiveForegroundTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);

    return MaterialApp(
      title: 'VPN HM PRI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(settings.localeCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const MainShellScreen(),
    );
  }
}
