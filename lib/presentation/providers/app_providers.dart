import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/ping_checker.dart';
import '../../core/network/pinned_http_client.dart';
import '../../core/platform/vpn_platform_channel.dart';
import '../../core/security/secure_storage_service.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/vpn_server.dart';
import '../../domain/entities/vpn_status.dart';
import '../../features/servers/data/github_sync_service.dart';
import '../../features/servers/data/server_repository.dart';
import 'servers_controller.dart';
import 'settings_controller.dart';
import 'vpn_controller.dart';

final secureStorageProvider = Provider<SecureStorageService>(
  (Ref ref) => SecureStorageService(),
);

final vpnPlatformChannelProvider = Provider<VpnPlatformChannel>(
  (Ref ref) => VpnPlatformChannel(),
);

final pinnedHttpClientProvider = Provider<PinnedHttpClient>(
  (Ref ref) => PinnedHttpClient(),
);

final pingCheckerProvider = Provider<PingChecker>(
  (Ref ref) => PingChecker(),
);

final githubSyncServiceProvider = Provider<GitHubSyncService>(
  (Ref ref) => GitHubSyncService(
    pingChecker: ref.watch(pingCheckerProvider),
  ),
);

final serverRepositoryProvider = Provider<ServerRepository>((Ref ref) {
  final repo = ServerRepository(
    syncService: ref.watch(githubSyncServiceProvider),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, AppSettings>(
  (Ref ref) => SettingsController(
    storage: ref.watch(secureStorageProvider),
    platform: ref.watch(vpnPlatformChannelProvider),
  ),
);

final serversControllerProvider =
    StateNotifierProvider<ServersController, ServersState>(
  (Ref ref) => ServersController(
    storage: ref.watch(secureStorageProvider),
    httpClient: ref.watch(pinnedHttpClientProvider),
    pingChecker: ref.watch(pingCheckerProvider),
    platform: ref.watch(vpnPlatformChannelProvider),
    githubSync: ref.watch(githubSyncServiceProvider),
    ref: ref,
  ),
);

final vpnControllerProvider =
    StateNotifierProvider<VpnController, VpnStatus>(
  (Ref ref) => VpnController(
    platform: ref.watch(vpnPlatformChannelProvider),
    ref: ref,
  ),
);

final selectedServerProvider = Provider<VpnServer?>((Ref ref) {
  final serversState = ref.watch(serversControllerProvider);
  final id = serversState.selectedServerId;
  if (id == null) return null;
  for (final s in serversState.servers) {
    if (s.id == id) return s;
  }
  return serversState.servers.isNotEmpty ? serversState.servers.first : null;
});
