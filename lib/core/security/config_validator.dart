import '../../domain/entities/vpn_server.dart';

/// Strict input sanitizer and schema validator guarding the native tunneling core.
class ConfigValidator {
  ConfigValidator._();

  static const int maxPayloadBytes = 2 * 1024 * 1024; // 2 MB cap

  static final RegExp _hostnameRegex = RegExp(
    r'^(?=.{1,253}$)(?!-)[a-zA-Z0-9-]{1,63}(?<!-)(\.(?!-)[a-zA-Z0-9-]{1,63}(?<!-))*$',
  );
  static final RegExp _ipv4Regex = RegExp(
    r'^((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.){3}(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)$',
  );
  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final RegExp _spkiPinRegex = RegExp(r'^sha256/[A-Za-z0-9+/=]{43,45}$');
  static final RegExp _base64KeyRegex = RegExp(r'^[A-Za-z0-9+/_-]{32,64}={0,2}$');

  static bool isValidSubscriptionUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.length > 1024) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme.toLowerCase() != 'https') return false;
    if (uri.host.isEmpty || !isValidHost(uri.host)) return false;
    return !_isLocalOrLoopbackHost(uri.host);
  }

  static bool isValidSpkiPin(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return true; // Optional
    return _spkiPinRegex.hasMatch(trimmed);
  }

  static bool isValidHost(String raw) {
    final host = raw.trim();
    if (host.isEmpty || host.length > 253) return false;
    if (host.contains(' ') || host.contains('\n') || host.contains('\r')) {
      return false;
    }
    return _ipv4Regex.hasMatch(host) || _hostnameRegex.hasMatch(host);
  }

  static bool isValidPort(int port) => port >= 1 && port <= 65535;

  static bool isValidUuid(String raw) => _uuidRegex.hasMatch(raw.trim());

  static bool isValidKey(String raw) => _base64KeyRegex.hasMatch(raw.trim());

  static String sanitizeLabel(String raw, {int maxLength = 64}) {
    final cleaned = raw.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '').trim();
    if (cleaned.isEmpty) return 'Node';
    return cleaned.length > maxLength
        ? cleaned.substring(0, maxLength)
        : cleaned;
  }

  /// Validates a complete [VpnServer] before caching or sending to `sing-box`.
  static bool isValidServer(VpnServer server) {
    if (!isValidHost(server.host) || !isValidPort(server.port)) return false;
    if (_isLocalOrLoopbackHost(server.host)) return false;

    switch (server.protocol) {
      case VpnProtocol.vlessReality:
      case VpnProtocol.auto:
        final uuid = (server.credentials['uuid'] ?? '').toString();
        if (!isValidUuid(uuid)) return false;
        final pubKey = (server.credentials['publicKey'] ?? '').toString();
        if (pubKey.isNotEmpty && !isValidKey(pubKey)) return false;
        return true;
      case VpnProtocol.hysteria2:
      case VpnProtocol.trojan:
        final pw = (server.credentials['password'] ?? '').toString();
        return pw.isNotEmpty && pw.length <= 256;
      case VpnProtocol.wireguard:
        final priv = (server.credentials['privateKey'] ?? '').toString();
        final pub = (server.credentials['publicKey'] ?? '').toString();
        return isValidKey(priv) && isValidKey(pub);
    }
  }

  static bool _isLocalOrLoopbackHost(String host) {
    final lower = host.toLowerCase();
    return lower == 'localhost' ||
        lower == '127.0.0.1' ||
        lower == '0.0.0.0' ||
        lower == '::1';
  }
}
