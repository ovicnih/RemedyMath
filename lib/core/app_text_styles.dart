import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Skala tipografi RemedyMath — Neo-Brutalism Editorial dengan tabular numbers.
///
/// Seluruh token dasar memakai [AppColors.ink] agar kontras konsisten AA/AAA
/// (`test/contrast_test.dart`).
class AppTextStyles {
  const AppTextStyles._();

  static const String sans = 'Inter';

  static const List<String> fallback = <String>[
    'Roboto',
    'sans-serif',
  ];

  // --- Display ------------------------------------------------------------

  static const TextStyle displayLg = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 32,
    height: 1.12,
    letterSpacing: -0.8,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );

  static const TextStyle displayNum = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 36,
    height: 1.05,
    letterSpacing: -1.0,
    fontWeight: FontWeight.w900,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
    color: AppColors.ink,
  );

  // --- Matematika ---------------------------------------------------------

  static const TextStyle mathDisplay = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 36,
    height: 1.12,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  static const TextStyle mathFormula = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 24,
    height: 1.35,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  static const TextStyle mathInline = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 17,
    height: 1.5,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  // --- Judul --------------------------------------------------------------

  static const TextStyle titleLg = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 20,
    height: 1.28,
    letterSpacing: -0.4,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );

  static const TextStyle titleMd = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 17,
    height: 1.35,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );

  static const TextStyle titleSm = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );

  // --- Angka Stat ---------------------------------------------------------

  static const TextStyle statNumber = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 26,
    height: 1.15,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w900,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
    color: AppColors.ink,
  );

  static const TextStyle statValue = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 22,
    height: 1.2,
    letterSpacing: -0.4,
    fontWeight: FontWeight.w900,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
    color: AppColors.ink,
  );

  // --- Paragraf -----------------------------------------------------------

  static const TextStyle bodyLg = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 16,
    height: 1.55,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 14,
    height: 1.55,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  // --- Label --------------------------------------------------------------

  static const TextStyle labelStrong = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 14,
    height: 1.35,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );

  static const TextStyle labelMd = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  static const TextStyle labelSm = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  static const TextStyle eyebrow = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 11,
    height: 1.2,
    letterSpacing: 0.8,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: fallback,
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );
}
