import 'package:flutter/material.dart';

class AppTheme {
  // Theme colors
  static const Color background = Color(0xFF0C0B0E);
  static const Color surface = Color(0xFF16151A);
  static const Color surfaceVariant = Color(0xFF222128);
  static const Color accentPurple = Color(0xFF9E00FF);
  static const Color accentPink = Color(0xFFFF007F);
  static const Color accentCyan = Color(0xFF00E5FF);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8E8D95);

  // Gradient definitions
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [accentPurple, accentPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF0C0B0E), Color(0xFF1B1424)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: accentPurple,
        secondary: accentPink,
        surface: surface,
        error: Colors.redAccent,
      ),
      cardColor: surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accentPurple,
        inactiveTrackColor: textSecondary.withValues(alpha: 0.3),
        thumbColor: textPrimary,
        overlayColor: accentPurple.withValues(alpha: 0.2),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
    );
  }
}
