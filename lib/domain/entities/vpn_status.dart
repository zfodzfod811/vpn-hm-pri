enum VpnConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting;

  static VpnConnectionState fromWire(String? raw) {
    switch (raw) {
      case 'connecting':
        return VpnConnectionState.connecting;
      case 'connected':
        return VpnConnectionState.connected;
      case 'reconnecting':
        return VpnConnectionState.reconnecting;
      default:
        return VpnConnectionState.disconnected;
    }
  }
}

class VpnStatus {
  const VpnStatus({
    this.state = VpnConnectionState.disconnected,
    this.serverLabel = '',
    this.protocol = '',
    this.coreMode = '',
    this.error,
    this.connectedAtMs = 0,
    this.downloadBytesPerSec = 0,
    this.uploadBytesPerSec = 0,
  });

  final VpnConnectionState state;
  final String serverLabel;
  final String protocol;
  final String coreMode;
  final String? error;
  final int connectedAtMs;
  final int downloadBytesPerSec;
  final int uploadBytesPerSec;

  bool get isConnected => state == VpnConnectionState.connected;
  bool get isBusy =>
      state == VpnConnectionState.connecting ||
      state == VpnConnectionState.reconnecting;

  factory VpnStatus.fromMap(Map<dynamic, dynamic> map) {
    return VpnStatus(
      state: VpnConnectionState.fromWire(map['state'] as String?),
      serverLabel: (map['serverLabel'] ?? '').toString(),
      protocol: (map['protocol'] ?? '').toString(),
      coreMode: (map['coreMode'] ?? '').toString(),
      error: map['error'] as String?,
      connectedAtMs: (map['connectedAtMs'] is num)
          ? (map['connectedAtMs'] as num).toInt()
          : 0,
      downloadBytesPerSec: (map['downloadBps'] is num)
          ? (map['downloadBps'] as num).toInt()
          : 0,
      uploadBytesPerSec: (map['uploadBps'] is num)
          ? (map['uploadBps'] as num).toInt()
          : 0,
    );
  }
}
