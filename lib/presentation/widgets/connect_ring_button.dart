import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/vpn_status.dart';

/// Low-overhead animated connect button using a single CustomPainter arc.
/// Runs its rotation ticker only while connecting/reconnecting to save battery.
class ConnectRingButton extends StatefulWidget {
  const ConnectRingButton({
    super.key,
    required this.state,
    required this.onTap,
  });

  final VpnConnectionState state;
  final VoidCallback onTap;

  @override
  State<ConnectRingButton> createState() => _ConnectRingButtonState();
}

class _ConnectRingButtonState extends State<ConnectRingButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant ConnectRingButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncTicker();
    }
  }

  void _syncTicker() {
    final busy = widget.state == VpnConnectionState.connecting ||
        widget.state == VpnConnectionState.reconnecting;
    if (busy) {
      _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = switch (widget.state) {
      VpnConnectionState.connected => AppTheme.connectedEmerald,
      VpnConnectionState.connecting ||
      VpnConnectionState.reconnecting =>
        AppTheme.connectingAmber,
      VpnConnectionState.disconnected => Theme.of(context).colorScheme.primary,
    };

    final isConnected = widget.state == VpnConnectionState.connected;
    final isBusy = widget.state == VpnConnectionState.connecting ||
        widget.state == VpnConnectionState.reconnecting;

    return Semantics(
      button: true,
      label: isConnected ? 'Disconnect VPN' : 'Connect VPN',
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: 196,
          height: 196,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              return CustomPaint(
                painter: _StatusRingPainter(
                  color: color,
                  progress: _controller.value,
                  isBusy: isBusy,
                  isConnected: isConnected,
                ),
                child: child,
              );
            },
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 138,
                height: 138,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: isConnected ? 0.18 : 0.11),
                  border: Border.all(
                    color: color.withValues(alpha: 0.65),
                    width: 2,
                  ),
                ),
                child: Icon(
                  isConnected ? Icons.shield_rounded : Icons.power_settings_new_rounded,
                  size: 56,
                  color: color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusRingPainter extends CustomPainter {
  const _StatusRingPainter({
    required this.color,
    required this.progress,
    required this.isBusy,
    required this.isConnected,
  });

  final Color color;
  final double progress;
  final bool isBusy;
  final bool isConnected;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 8;

    final trackPaint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    if (isBusy) {
      final start = progress * 2 * math.pi;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        math.pi * 0.75,
        false,
        arcPaint,
      );
    } else if (isConnected) {
      canvas.drawCircle(center, radius, arcPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StatusRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.progress != progress ||
        oldDelegate.isBusy != isBusy ||
        oldDelegate.isConnected != isConnected;
  }
}
