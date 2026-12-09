import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF0284C7);       // Ocean / Horizon Blue
  static const Color primaryDark = Color(0xFF0369A1);
  static const Color secondary = Color(0xFFF59E0B);     // Warm Sunset Amber
  static const Color background = Color(0xFFF8FAFC);    // Soft Slate White
  static const Color surface = Color(0xFFFFFFFF);
  static const Color softTint = Color(0xFFE0F2FE);
  static const Color favoriteColor = Color(0xFFE11D48);
  static const Color dangerColor = Color(0xFFDC2626);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: secondary,
      surface: surface,
      error: dangerColor,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primary,
      ),
    );
  }
}