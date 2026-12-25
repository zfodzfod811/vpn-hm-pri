import 'dart:async';
import 'dart:io';

import '../../domain/entities/vpn_server.dart';

/// Concurrent, bounded TCP latency checker used to rank working nodes and
/// filter out unreachable endpoints during subscription updates.
class PingChecker {
  PingChecker({
    this.timeout = const Duration(milliseconds: 1800),
    this.maxConcurrency = 8,
  });

  final Duration timeout;
  final int maxConcurrency;

  Future<int?> measureTcpPing(String host, int port) async {
    final stopwatch = Stopwatch()..start();
    Socket? socket;
    try {
      socket = await Socket.connect(host, port, timeout: timeout);
      stopwatch.stop();
      return stopwatch.elapsedMilliseconds.clamp(1, 9999);
    } catch (_) {
      return null;
    } finally {
      socket?.destroy();
    }
  }

  /// Measures latency for a list of servers using a bounded worker pool.
  Future<List<VpnServer>> pingAll(
    List<VpnServer> servers, {
    bool dropDead = false,
  }) async {
    if (servers.isEmpty) return servers;
    final results = List<VpnServer?>.filled(servers.length, null);
    var nextIndex = 0;

    Future<void> worker() async {
      while (true) {
        final current = nextIndex;
        if (current >= servers.length) break;
        nextIndex++;

        final node = servers[current];
        final ms = await measureTcpPing(node.host, node.port);
        if (ms != null) {
          results[current] = node.copyWith(latencyMs: ms);
        } else if (!dropDead) {
          results[current] = node.copyWith(clearLatency: true);
        }
      }
    }

    final workerCount =
        servers.length < maxConcurrency ? servers.length : maxConcurrency;
    await Future.wait(List<Future<void>>.generate(workerCount, (_) => worker()));

    return results.whereType<VpnServer>().toList()
      ..sort((VpnServer a, VpnServer b) {
        final la = a.latencyMs ?? 99999;
        final lb = b.latencyMs ?? 99999;
        return la.compareTo(lb);
      });
  }
}
