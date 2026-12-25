/// Formats bytes-per-second into compact human-readable throughput labels.
String formatSpeed(int bytesPerSec) {
  if (bytesPerSec <= 0) return '0 KB/s';
  final kb = bytesPerSec / 1024.0;
  if (kb < 1024) {
    return '${kb.toStringAsFixed(kb >= 100 ? 0 : 1)} KB/s';
  }
  final mb = kb / 1024.0;
  return '${mb.toStringAsFixed(2)} MB/s';
}

/// Formats connection duration as HH:MM:SS.
String formatDuration(Duration duration) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(duration.inHours)}:${two(duration.inMinutes.remainder(60))}:${two(duration.inSeconds.remainder(60))}';
}
