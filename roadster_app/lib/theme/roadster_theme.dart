import 'package:flutter/material.dart';

class RoadsterColors {
  static const Color background = Color(0xFFFAF6F0);
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFECE5DA);
  static const Color charcoal = Color(0xFF141619);
  static const Color mutedText = Color(0xFF6E6A63);
  static const Color orange = Color(0xFFF58220);
  static const Color orangeSoft = Color(0xFFFFF1E4);

  // Pastel KPI Card Tints (matching UI inspiration)
  static const Color peachTint = Color(0xFFFDE8D7);
  static const Color peachAccent = Color(0xFFE66B19);

  static const Color sandTint = Color(0xFFEFECE6);
  static const Color sandAccent = Color(0xFF3E3B36);

  static const Color lavenderTint = Color(0xFFEAE6F8);
  static const Color lavenderAccent = Color(0xFF5D4AB5);

  static const Color mintTint = Color(0xFFDFF2E6);
  static const Color mintAccent = Color(0xFF1E7E4C);

  // Risk Tier Colors
  static const Color critical = Color(0xFFD9381E);
  static const Color high = Color(0xFFF58220);
  static const Color moderate = Color(0xFFD99B26);
  static const Color low = Color(0xFF2E8B57);

  static Color forTier(String tier) {
    switch (tier.toUpperCase()) {
      case 'CRITICAL':
        return critical;
      case 'HIGH':
        return high;
      case 'MODERATE':
        return moderate;
      default:
        return low;
    }
  }

  static Color softForTier(String tier) {
    switch (tier.toUpperCase()) {
      case 'CRITICAL':
        return const Color(0xFFFCE6E2);
      case 'HIGH':
        return const Color(0xFFFFF0E2);
      case 'MODERATE':
        return const Color(0xFFFCF3DF);
      default:
        return const Color(0xFFE3F4EA);
    }
  }
}

class RoadsterTheme {
  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: RoadsterColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: RoadsterColors.orange,
        surface: RoadsterColors.background,
        primary: RoadsterColors.orange,
        secondary: RoadsterColors.charcoal,
      ),
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: RoadsterColors.background,
        foregroundColor: RoadsterColors.charcoal,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardTheme(
        color: RoadsterColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: RoadsterColors.cardBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: RoadsterColors.sandTint,
        selectedColor: RoadsterColors.charcoal,
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: RoadsterColors.charcoal,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide.none,
      ),
      textTheme: base.textTheme.copyWith(
        headlineMedium: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: RoadsterColors.charcoal,
        ),
        titleLarge: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: RoadsterColors.charcoal,
        ),
        titleMedium: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: RoadsterColors.charcoal,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14,
          color: RoadsterColors.charcoal,
          height: 1.4,
        ),
        bodySmall: const TextStyle(
          fontSize: 12,
          color: RoadsterColors.mutedText,
          height: 1.35,
        ),
      ),
    );
  }
}
