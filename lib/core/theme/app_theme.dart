import 'package:flutter/material.dart';

/// Mirrors `Color.kt` + Material 3 typography from `Type.kt`.
abstract final class AppTheme {
  static const Color lightPrimary = Color(0xFF1D5F8A);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightSecondary = Color(0xFF3A7C3A);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightBackground = Color(0xFFF6F7F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightOnSurface = Color(0xFF1A1C1E);

  static const Color darkPrimary = Color(0xFF8CC7F5);
  static const Color darkOnPrimary = Color(0xFF00324E);
  static const Color darkSecondary = Color(0xFF9FD69F);
  static const Color darkOnSecondary = Color(0xFF0F2C0F);
  static const Color darkBackground = Color(0xFF0E1113);
  static const Color darkSurface = Color(0xFF14181B);
  static const Color darkOnSurface = Color(0xFFE1E2E5);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: lightPrimary,
      brightness: Brightness.light,
    ).copyWith(
      primary: lightPrimary,
      onPrimary: lightOnPrimary,
      secondary: lightSecondary,
      onSecondary: lightOnSecondary,
      surface: lightSurface,
      onSurface: lightOnSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: lightBackground,
      cardTheme: CardThemeData(
        color: lightSurface,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        elevation: 3,
      ),
      textTheme: _textTheme(scheme.onSurface),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: darkPrimary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: darkPrimary,
      onPrimary: darkOnPrimary,
      secondary: darkSecondary,
      onSecondary: darkOnSecondary,
      surface: darkSurface,
      onSurface: darkOnSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkBackground,
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        elevation: 3,
      ),
      textTheme: _textTheme(scheme.onSurface),
    );
  }

  static TextTheme _textTheme(Color onSurface) {
    return TextTheme(
      titleLarge: TextStyle(fontWeight: FontWeight.w600, fontSize: 22, color: onSurface),
      titleMedium: TextStyle(fontWeight: FontWeight.w500, fontSize: 18, color: onSurface),
      bodyLarge: TextStyle(fontWeight: FontWeight.w400, fontSize: 16, color: onSurface),
      bodyMedium: TextStyle(fontWeight: FontWeight.w400, fontSize: 14, color: onSurface),
      bodySmall: TextStyle(fontWeight: FontWeight.w400, fontSize: 12, color: onSurface),
      labelLarge: TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: onSurface),
    );
  }
}
