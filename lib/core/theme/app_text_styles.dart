import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography (style guide section 4).
/// Headings and quotes: Noto Serif. Everything else: Plus Jakarta Sans.
class AppTextStyles {
  const AppTextStyles._();

  static TextStyle _serif(double size, FontWeight w, {double? height, FontStyle? style}) =>
      GoogleFonts.notoSerif(
        fontSize: size,
        fontWeight: w,
        height: height,
        fontStyle: style,
        color: AppColors.textPrimary,
      );

  static TextStyle _sans(double size, FontWeight w, {double? height, double? spacing}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: w,
        height: height,
        letterSpacing: spacing,
        color: AppColors.textPrimary,
      );

  // Headlines (serif, semibold)
  static TextStyle get headlineLarge => _serif(28, FontWeight.w600, height: 1.3);
  static TextStyle get headlineMedium => _serif(24, FontWeight.w600, height: 1.3);
  static TextStyle get headlineSmall => _serif(20, FontWeight.w600, height: 1.35);

  // Titles (sans, semibold)
  static TextStyle get titleLarge => _sans(18, FontWeight.w600, height: 1.4);
  static TextStyle get titleMedium => _sans(16, FontWeight.w600, height: 1.4);

  // Body (sans, regular, relaxed line height)
  static TextStyle get bodyLarge => _sans(16, FontWeight.w400, height: 1.55);
  static TextStyle get bodyMedium =>
      _sans(14, FontWeight.w400, height: 1.55).copyWith(color: AppColors.textSecondary);
  static TextStyle get bodySmall =>
      _sans(12, FontWeight.w400, height: 1.5).copyWith(color: AppColors.textHint);

  // Labels (sans, medium/semibold)
  static TextStyle get labelLarge => _sans(14, FontWeight.w600, height: 1.4);
  static TextStyle get labelMedium => _sans(12, FontWeight.w500, height: 1.4);

  /// Small status tags and eyebrow text: uppercase, wide letter spacing.
  static TextStyle get eyebrow => _sans(11, FontWeight.w700, spacing: 1.2)
      .copyWith(color: AppColors.saffron);

  /// Scripture quotes, blessings: serif italic.
  static TextStyle get quote =>
      _serif(16, FontWeight.w400, height: 1.6, style: FontStyle.italic)
          .copyWith(color: AppColors.textSecondary);
}
