import 'package:flutter/material.dart';

const ColorScheme _baseDark = ColorScheme.dark();

/// Shortcuts to the app's colors, which follow the active theme.
extension AppColors on BuildContext {
  ColorScheme get _scheme => Theme.of(this).colorScheme;

  Color get accent => _scheme.primary;
  Color get onAccent => _scheme.onPrimary;
  Color get card => _scheme.surfaceContainer;
  Color get muted => _scheme.onSurfaceVariant;
  Color get track => _scheme.surfaceContainerHighest;
  Color get textColor => _scheme.onSurface;
}

ThemeData buildDarkTheme() => _buildTheme(
      brightness: _baseDark.brightness,
      accent: const Color(0xFF2EE6A6),
      onAccent: const Color(0xFF00281B),
      background: const Color(0xFF0E1214),
      card: const Color(0xFF1A2023),
      muted: const Color(0xFF9AA7AD),
      track: const Color(0xFF2A3337),
    );

/// Uses a deeper green so the accent stays readable on light surfaces.
ThemeData buildLightTheme() => _buildTheme(
      brightness: Brightness.light,
      accent: const Color(0xFF007A55),
      onAccent: Colors.white,
      background: const Color(0xFFF2F6F4),
      card: Colors.white,
      muted: const Color(0xFF56646A),
      track: const Color(0xFFDCE5E1),
    );

ThemeData _buildTheme({
  required Brightness brightness,
  required Color accent,
  required Color onAccent,
  required Color background,
  required Color card,
  required Color muted,
  required Color track,
}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: brightness,
  ).copyWith(
    primary: accent,
    onPrimary: onAccent,
    surface: background,
    surfaceContainer: card,
    onSurfaceVariant: muted,
    surfaceContainerHighest: track,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      indicatorColor: accent.withAlpha(50),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: accent,
      foregroundColor: onAccent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
    ),
  );
}
