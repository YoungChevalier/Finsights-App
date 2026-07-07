import 'package:flutter/material.dart';

/// Centralized design tokens for the FinSights dark theme.
class AppTheme {
  AppTheme._();

  // ── Core Palette ──────────────────────────────────────────────
  static const Color surface = Color(0xFF0A0E21);
  static const Color surfaceVariant = Color(0xFF141829);
  static const Color surfaceElevated = Color(0xFF1A1F36);
  static const Color primary = Color(0xFF00E5FF);       // Cyan accent
  static const Color secondary = Color(0xFF1DE9B6);     // Teal accent
  static const Color tertiary = Color(0xFFFFD700);      // Gold (coins)
  static const Color onSurface = Color(0xFFE0E0E0);
  static const Color onSurfaceVariant = Color(0xFF9E9E9E);
  static const Color error = Color(0xFFFF5252);
  static const Color streakOrange = Color(0xFFFF6D00);
  static const Color streakRed = Color(0xFFFF1744);

  // ── Gradients ─────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00E5FF), Color(0xFF1DE9B6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient streakGradient = LinearGradient(
    colors: [Color(0xFFFF6D00), Color(0xFFFF1744)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [Color(0xFF141829), Color(0xFF0A0E21)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Spacing ───────────────────────────────────────────────────
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;

  // ── Radii ─────────────────────────────────────────────────────
  static const double radiusSm = 8.0;
  static const double radiusMd = 16.0;
  static const double radiusLg = 24.0;
  static const double radiusXl = 32.0;

  // ── Glassmorphism card decoration ─────────────────────────────
  static BoxDecoration glassCard({
    Color? color,
    double borderRadius = radiusMd,
    Color borderColor = const Color(0x1AFFFFFF),
  }) {
    return BoxDecoration(
      color: color ?? surfaceVariant.withOpacity(0.7),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor, width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  /// Glassmorphism with a colored glow accent.
  static BoxDecoration glowCard({
    required Color glowColor,
    double borderRadius = radiusMd,
  }) {
    return BoxDecoration(
      color: surfaceVariant.withOpacity(0.7),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: glowColor.withOpacity(0.2), width: 1),
      boxShadow: [
        BoxShadow(
          color: glowColor.withOpacity(0.15),
          blurRadius: 24,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  // ── ThemeData ─────────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: surface,
      primaryColor: primary,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        tertiary: tertiary,
        surface: surface,
        error: error,
        onPrimary: surface,
        onSecondary: surface,
        onSurface: onSurface,
        onError: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardTheme(
        color: surfaceVariant,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
      ),
    );
  }
}
