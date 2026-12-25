import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/vpn_platform_channel.dart';
import '../../domain/entities/vpn_server.dart';
import '../../domain/entities/vpn_status.dart';
import 'app_providers.dart';

class VpnController extends StateNotifier<VpnStatus> {
  VpnController({
    required VpnPlatformChannel platform,
    required Ref ref,
  })  : _platform = platform,
        _ref = ref,
        super(const VpnStatus()) {
    _listen();
  }

  final VpnPlatformChannel _platform;
  final Ref _ref;
  StreamSubscription<VpnStatus>? _subscription;

  void _listen() {
    try {
      _subscription = _platform.statusStream().listen(
        (VpnStatus status) => state = status,
        onError: (_) {},
      );
      _platform.getState().then((VpnStatus initial) {
        if (mounted) state = initial;
      }).catchError((_) {});
    } catch (_) {
      // Safe fallback when running widget tests without Android host.
    }
  }

  Future<bool> connectToServer(VpnServer server) async {
    final settings = _ref.read(settingsControllerProvider);
    final configJson = server.toSingBoxConfigJson(
      dnsLeakProtection: settings.dnsLeakProtection,
      blockIpv6Leaks: settings.blockIpv6Leaks,
    );

    try {
      return await _platform.connect(
        configJson: configJson,
        serverLabel: '${server.countryName} • ${server.city}',
        protocol: server.protocol.displayName,
        dnsLeakProtection: settings.dnsLeakProtection,
        blockIpv6Leaks: settings.blockIpv6Leaks,
        killSwitchEnabled: settings.killSwitchEnabled,
        bypassPackages: settings.bypassPackages,
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> toggleConnection() async {
    if (state.isConnected || state.isBusy) {
      await disconnect();
      return true;
    }
    final selected = _ref.read(selectedServerProvider);
    if (selected == null) return false;
    return connectToServer(selected);
  }

  Future<bool> smartAutoConnect() async {
    final preferred = _ref.read(settingsControllerProvider).preferredProtocol;
    final fastest = await _ref
        .read(serversControllerProvider.notifier)
        .pickFastestServer(preferred);
    if (fastest == null) return false;
    return connectToServer(fastest);
  }

  Future<void> disconnect() async {
    try {
      await _platform.disconnect();
    } catch (_) {
      state = const VpnStatus(state: VpnConnectionState.disconnected);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
