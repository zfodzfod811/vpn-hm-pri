import 'package:flutter/services.dart';

import '../../domain/entities/vpn_status.dart';

/// Installed app metadata returned from native Android for Split Tunneling.
class InstalledAppInfo {
  const InstalledAppInfo({
    required this.packageName,
    required this.label,
    this.isSystem = false,
  });

  final String packageName;
  final String label;
  final bool isSystem;

  factory InstalledAppInfo.fromMap(Map<dynamic, dynamic> map) {
    return InstalledAppInfo(
      packageName: (map['packageName'] ?? '').toString(),
      label: (map['label'] ?? '').toString(),
      isSystem: map['isSystem'] == true,
    );
  }
}

/// Thin MethodChannel / EventChannel client communicating with `MainActivity.kt`.
class VpnPlatformChannel {
  static const MethodChannel _control =
      MethodChannel('com.vpnhmpri.vpn_hm_pri/control');
  static const EventChannel _events =
      EventChannel('com.vpnhmpri.vpn_hm_pri/events');
  static const EventChannel _syncEvents =
      EventChannel('com.vpnhmpri.vpn_hm_pri/sync_events');

  Stream<VpnStatus>? _statusStream;
  Stream<Map<String, dynamic>>? _syncStream;

  Stream<VpnStatus> statusStream() {
    _statusStream ??= _events.receiveBroadcastStream().map((dynamic event) {
      if (event is Map) {
        return VpnStatus.fromMap(event);
      }
      return const VpnStatus();
    });
    return _statusStream!;
  }

  /// Real-time stream fired by native WorkManager whenever GitHub `servers.json`
  /// updates, returns 304 Not Modified, or fails checksum verification.
  Stream<Map<String, dynamic>> syncEventsStream() {
    _syncStream ??= _syncEvents.receiveBroadcastStream().map((dynamic event) {
      if (event is Map) {
        return Map<String, dynamic>.from(event);
      }
      return <String, dynamic>{};
    });
    return _syncStream!;
  }

  Future<bool> connect({
    required String configJson,
    required String serverLabel,
    required String protocol,
    required bool dnsLeakProtection,
    required bool blockIpv6Leaks,
    required bool killSwitchEnabled,
    required List<String> bypassPackages,
  }) async {
    final granted = await _control.invokeMethod<bool>(
      'connect',
      <String, dynamic>{
        'configJson': configJson,
        'serverLabel': serverLabel,
        'protocol': protocol,
        'dnsLeakProtection': dnsLeakProtection,
        'blockIpv6Leaks': blockIpv6Leaks,
        'killSwitchEnabled': killSwitchEnabled,
        'bypassPackages': bypassPackages,
      },
    );
    return granted ?? false;
  }

  Future<void> disconnect() async {
    await _control.invokeMethod<bool>('disconnect');
  }

  Future<VpnStatus> getState() async {
    final map = await _control.invokeMapMethod<dynamic, dynamic>('getState');
    return map == null ? const VpnStatus() : VpnStatus.fromMap(map);
  }

  Future<List<InstalledAppInfo>> getInstalledApps() async {
    final list = await _control.invokeListMethod<dynamic>('getInstalledApps');
    if (list == null) return <InstalledAppInfo>[];
    return list
        .whereType<Map<dynamic, dynamic>>()
        .map(InstalledAppInfo.fromMap)
        .toList();
  }

  Future<void> scheduleSubscriptionSync({
    required String url,
    required int intervalHours,
    String certPinSha256 = '',
  }) async {
    await _control.invokeMethod<bool>(
      'scheduleSubscriptionSync',
      <String, dynamic>{
        'url': url,
        'intervalHours': intervalHours,
        'certPinSha256': certPinSha256,
      },
    );
  }

  Future<void> cancelSubscriptionSync() async {
    await _control.invokeMethod<bool>('cancelSubscriptionSync');
  }

  Future<void> triggerImmediateSync() async {
    await _control.invokeMethod<bool>('triggerImmediateSync');
  }

  Future<Map<String, dynamic>?> consumeCachedSubscription() async {
    final map = await _control
        .invokeMapMethod<dynamic, dynamic>('consumeCachedSubscription');
    if (map == null) return null;
    return Map<String, dynamic>.from(map);
  }

  Future<void> openVpnSettings() async {
    await _control.invokeMethod<bool>('openVpnSettings');
  }

  Future<Map<String, dynamic>> getDiagnostics() async {
    final map =
        await _control.invokeMapMethod<dynamic, dynamic>('getDiagnostics');
    if (map == null) return <String, dynamic>{};
    return Map<String, dynamic>.from(map);
  }
}
