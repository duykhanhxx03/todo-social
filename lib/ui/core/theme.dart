import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ═══════════════════════════════════════════════════════════════
// Design Tokens — Colors
// ═══════════════════════════════════════════════════════════════
class AppColors {
  static const background = Color(0xFFFEFCE8);
  static const foreground = Color(0xFF1E293B);
  static const border = Color(0xFF1E293B);
  static const card = Color(0xFFFFFFFF);
  static const primary = Color(0xFF10B981);
  static const primaryForeground = Color(0xFFFFFFFF);
  static const secondary = Color(0xFFF59E0B);
  static const secondaryForeground = Color(0xFF1E293B);
  static const muted = Color(0xFFE2E8F0);
  static const mutedForeground = Color(0xFF64748B);
  static const destructive = Color(0xFFEF4444);
  static const accent = Color(0xFFF43F5E);
  static const input = Color(0xFFFEF08A);
}

// ═══════════════════════════════════════════════════════════════
// Design Tokens — Radius
// ═══════════════════════════════════════════════════════════════
class AppRadius {
  static const double base = 24.0;
  static const double small = 12.0;
  static const double medium = 16.0;
  static const double large = 32.0;
  static const double full = 100.0;
}

// ═══════════════════════════════════════════════════════════════
// Design Tokens — Shadows (hard block, no blur)
// ═══════════════════════════════════════════════════════════════
class AppShadows {
  static List<BoxShadow> small() => const [
        BoxShadow(color: AppColors.border, offset: Offset(2, 2)),
      ];
  static List<BoxShadow> medium() => const [
        BoxShadow(color: AppColors.border, offset: Offset(4, 4)),
      ];
  static List<BoxShadow> large() => const [
        BoxShadow(color: AppColors.border, offset: Offset(6, 6)),
      ];
  static List<BoxShadow> extraLarge() => const [
        BoxShadow(color: AppColors.border, offset: Offset(8, 8)),
      ];
}

// ═══════════════════════════════════════════════════════════════
// Theme
// ═══════════════════════════════════════════════════════════════
class AppTheme {
  // ── Typography helpers ──
  static TextStyle heading({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w900,
    Color color = AppColors.foreground,
  }) {
    return GoogleFonts.fredoka(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle body({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.foreground,
  }) {
    return GoogleFonts.nunito(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  // ── Theme Data ──
  static ThemeData lightTheme() {
    final textTheme = GoogleFonts.nunitoTextTheme(
      ThemeData.light().textTheme,
    ).apply(
      bodyColor: AppColors.foreground,
      displayColor: AppColors.foreground,
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        error: AppColors.destructive,
        surface: AppColors.background,
        onPrimary: AppColors.primaryForeground,
        onSecondary: AppColors.secondaryForeground,
        onSurface: AppColors.foreground,
        onError: Colors.white,
      ),
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.foreground,
      ),
    );
  }

  static ThemeData darkTheme() => lightTheme();
}
