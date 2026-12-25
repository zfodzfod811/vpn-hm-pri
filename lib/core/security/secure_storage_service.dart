import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/entities/vpn_server.dart';

/// Encrypted local storage backed by Android Keystore / EncryptedSharedPreferences.
/// Never stores plaintext credentials or logs stored values.
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
                resetOnError: true,
              ),
            );

  final FlutterSecureStorage _storage;

  static const String _kServers = 'encrypted_servers_v1';
  static const String _kSettings = 'encrypted_settings_v1';
  static const String _kSelectedServerId = 'encrypted_selected_server_id_v1';

  Future<void> saveServers(List<VpnServer> servers) async {
    final encoded = jsonEncode(servers.map((VpnServer s) => s.toJson()).toList());
    await _storage.write(key: _kServers, value: encoded);
  }

  Future<List<VpnServer>> loadServers() async {
    final raw = await _storage.read(key: _kServers);
    if (raw == null || raw.isEmpty) return <VpnServer>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <VpnServer>[];
      return decoded
          .whereType<Map<dynamic, dynamic>>()
          .map((Map<dynamic, dynamic> e) =>
              VpnServer.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return <VpnServer>[];
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _storage.write(key: _kSettings, value: jsonEncode(settings.toJson()));
  }

  Future<AppSettings> loadSettings() async {
    final raw = await _storage.read(key: _kSettings);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return AppSettings.fromJson(Map<String, dynamic>.from(decoded));
      }
      return const AppSettings();
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSelectedServerId(String? id) async {
    if (id == null || id.isEmpty) {
      await _storage.delete(key: _kSelectedServerId);
    } else {
      await _storage.write(key: _kSelectedServerId, value: id);
    }
  }

  Future<String?> loadSelectedServerId() =>
      _storage.read(key: _kSelectedServerId);
}
