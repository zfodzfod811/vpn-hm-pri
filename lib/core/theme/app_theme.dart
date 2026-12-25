import 'package:flutter/material.dart';

/// Lightweight, low-GPU-overhead dark-first Material 3 theme for VPN HM PRI.
/// Avoids heavy blur shaders or stacked drop shadows to preserve battery & RAM.
class AppTheme {
  AppTheme._();

  static const Color accentCyan = Color(0xFF00D4FF);
  static const Color connectedEmerald = Color(0xFF10B981);
  static const Color connectingAmber = Color(0xFFF59E0B);
  static const Color dangerCoral = Color(0xFFEF4444);

  static const Color _darkBg = Color(0xFF0B1117);
  static const Color _darkSurface = Color(0xFF121A23);
  static const Color _darkSurfaceAlt = Color(0xFF1A2430);
  static const Color _darkBorder = Color(0xFF243242);

  static const Color _lightBg = Color(0xFFF4F7FA);
  static const Color _lightSurface = Color(0xFFFFFFFF);
  static const Color _lightBorder = Color(0xFFE1E8F0);

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: accentCyan,
      secondary: connectedEmerald,
      surface: _darkSurface,
      error: dangerCoral,
      onPrimary: Color(0xFF06131B),
      onSurface: Color(0xFFF1F5F9),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: _darkBg,
      cardTheme: CardThemeData(
        color: _darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: _darkBorder),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _darkBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: _darkSurface,
        indicatorColor: accentCyan.withValues(alpha: 0.16),
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _darkSurfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _darkBorder),
        ),
      ),
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: Color(0xFF0284C7),
      secondary: connectedEmerald,
      surface: _lightSurface,
      error: dangerCoral,
      onPrimary: Colors.white,
      onSurface: Color(0xFF0F172A),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: _lightBg,
      cardTheme: CardThemeData(
        color: _lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: _lightBorder),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _lightBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: _lightSurface,
        indicatorColor: const Color(0xFF0284C7).withValues(alpha: 0.12),
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _lightBorder),
        ),
      ),
    );
  }
}
