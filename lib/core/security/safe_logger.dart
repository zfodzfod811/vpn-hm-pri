import 'package:flutter/foundation.dart';

/// Release-silent logger that strips potential credential fields before output.
class SafeLogger {
  SafeLogger._();

  static final RegExp _secretPattern = RegExp(
    r'(uuid|password|pbk|private[_-]?key|preshared|token|sid|short[_-]?id|authorization)\s*[:=]\s*[^\s,&"]+',
    caseSensitive: false,
  );

  static void debug(String message) {
    if (!kDebugMode) return;
    final sanitized = message.replaceAll(_secretPattern, r'$1=[REDACTED]');
    debugPrint('[VPN-HM-PRI] $sanitized');
  }

  static void warn(String message) {
    if (kReleaseMode) return;
    final sanitized = message.replaceAll(_secretPattern, r'$1=[REDACTED]');
    debugPrint('[VPN-HM-PRI][WARN] $sanitized');
  }
}
