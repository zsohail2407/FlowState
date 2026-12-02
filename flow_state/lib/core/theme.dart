import 'package:flutter/material.dart';

import 'constants.dart';

/// Colors taken from the Assignment 01 mockups (near-black background,
/// soft light-blue accent, mint highlight).
class AppColors {
  AppColors._();

  // Surfaces
  static const background = Color(0xFF0C0F14);
  static const card = Color(0xFF111820);
  static const cardBorder = Color(0xFF2D343C);
  static const field = Color(0xFF14171C);
  static const fieldBorder = Color(0xFF2F3237);
  static const iconBox = Color(0xFF1B2F47);

  // Accents
  static const accent = Color(0xFFA9C7E9); // soft light blue
  static const mint = Color(0xFFA8D8C8);
  static const onAccent = Color(0xFF0C0F14); // text on accent buttons

  // Text
  static const textPrimary = Color(0xFFF8FAF9);
  static const textSecondary = Color(0xFFA7ADB5);
  static const textHint = Color(0xFF6B7280);

  // Score bands (SRS 7.5)
  static const scoreGreat = mint;
  static const scoreGood = accent;
  static const scoreFair = Color(0xFFE8C27A); // amber
  static const scoreTough = Color(0xFFE88A80); // coral

  static const error = scoreTough;

  /// Colors a user can pick for a subject (ARGB ints are stored in the DB).
  static const subjectPalette = <Color>[
    Color(0xFFA9C7E9), // blue
    Color(0xFFA8D8C8), // mint
    Color(0xFFE8C27A), // amber
    Color(0xFFE88A80), // coral
    Color(0xFFC3A6E8), // lavender
    Color(0xFFE8A6C9), // pink
    Color(0xFF8FD3E0), // cyan
    Color(0xFFB9D98A), // lime
  ];
}

/// Color for a focus score, using the bands in [AppConstants].
Color scoreColor(int score) {
  if (score >= AppConstants.greatMinScore) return AppColors.scoreGreat;
  if (score >= AppConstants.goodMinScore) return AppColors.scoreGood;
  if (score >= AppConstants.fairMinScore) return AppColors.scoreFair;
  return AppColors.scoreTough;
}

class AppTheme {
  AppTheme._();

  static const double radiusCard = 20;
  static const double radiusField = 16;

  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      secondary: AppColors.mint,
      onSecondary: AppColors.onAccent,
      surface: AppColors.background,
      onSurface: AppColors.textPrimary,
      outline: AppColors.cardBorder,
      error: AppColors.error,
    );

    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusField),
          borderSide: BorderSide(color: color),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: const TextTheme(
        displayLarge: TextStyle(
            fontSize: 56,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary),
        headlineLarge: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary),
        headlineMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary),
        titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary),
        titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary),
        bodyLarge: TextStyle(fontSize: 16, color: AppColors.textPrimary),
        bodyMedium: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        labelSmall: TextStyle(
            fontSize: 11,
            letterSpacing: 1,
            fontWeight: FontWeight.w600,
            color: AppColors.textHint),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.field,
        hintStyle: const TextStyle(color: AppColors.textHint),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        border: border(AppColors.fieldBorder),
        enabledBorder: border(AppColors.fieldBorder),
        focusedBorder: border(AppColors.accent),
        errorBorder: border(AppColors.error),
        focusedErrorBorder: border(AppColors.error),
        errorStyle: const TextStyle(color: AppColors.error),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.onAccent,
          disabledBackgroundColor: AppColors.cardBorder,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusField)),
          textStyle:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          minimumSize: const Size.fromHeight(56),
          side: const BorderSide(color: AppColors.cardBorder),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusField)),
          textStyle:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.accent),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(AppColors.textPrimary),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.mint
                : AppColors.cardBorder),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.card,
        indicatorColor: AppColors.iconBox,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.accent
                : AppColors.textHint)),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.selected)
                ? AppColors.accent
                : AppColors.textHint)),
      ),
      dividerTheme:
          const DividerThemeData(color: AppColors.cardBorder, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.card,
        contentTextStyle: const TextStyle(color: AppColors.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusField)),
      ),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.accent),
    );
  }

  /// Light theme is built in Z9 (Week 5). Until then, fall back to dark.
  static ThemeData get light => dark;
}
