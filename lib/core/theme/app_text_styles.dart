import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography from the Stitch screens: Plus Jakarta Sans for every role.
class AppTextStyles {
  const AppTextStyles._();

  static TextStyle _t(
    double size,
    FontWeight weight, {
    double? height,
    double? spacing,
    Color color = AppColors.textPrimary,
    FontStyle? style,
  }) => GoogleFonts.plusJakartaSans(
    fontSize: size,
    fontWeight: weight,
    height: height != null ? height / size : null,
    letterSpacing: spacing,
    color: color,
    fontStyle: style,
  );

  static TextStyle get largeTitle =>
      _t(34, FontWeight.w600, height: 40, spacing: -0.8);
  static TextStyle get headline =>
      _t(24, FontWeight.w600, height: 32, spacing: -0.4);
  static TextStyle get headlineMd => _t(22, FontWeight.w600, height: 30);
  static TextStyle get title =>
      _t(20, FontWeight.w600, height: 28, spacing: -0.2);
  static TextStyle get headlineSm => _t(18, FontWeight.w600, height: 26);
  static TextStyle get subtitle =>
      _t(16, FontWeight.w600, height: 24, spacing: -0.1);

  static TextStyle get bodyLg => _t(16, FontWeight.w400, height: 24);
  static TextStyle get bodyMd =>
      _t(14, FontWeight.w400, height: 20, color: AppColors.textSecondary);
  static TextStyle get bodySm =>
      _t(12, FontWeight.w400, height: 18, color: AppColors.textSecondary);

  static TextStyle get labelLg => _t(14, FontWeight.w600, height: 20);
  static TextStyle get labelMd => _t(14, FontWeight.w500, height: 20);
  static TextStyle get labelSm => _t(11, FontWeight.w600, height: 14);
  static TextStyle get button =>
      _t(16, FontWeight.w600, height: 24, spacing: -0.1, color: Colors.white);

  /// Small uppercase tag or eyebrow.
  static TextStyle get eyebrow => _t(
    11,
    FontWeight.w600,
    height: 14,
    spacing: 1.0,
    color: AppColors.primary,
  );

  static TextStyle get quote => _t(
    15,
    FontWeight.w400,
    height: 24,
    color: AppColors.textSecondary,
    style: FontStyle.italic,
  );
}
