import 'package:flutter/material.dart';

/// BHAVApp colour tokens. Source: Stitch project "BAVS APP",
/// `BHAVApp-UI-Style-Guide.md` section 3. Light mode only, warm neutrals.
class AppColors {
  const AppColors._();

  // Accent
  static const saffron = Color(0xFFB45309); // main action / active state
  static const deepOchre = Color(0xFF903F00); // pressed / strong accent text
  static const saffronWash = Color(0xFFFFDBCA); // soft accent tint
  static const terracotta = Color(0xFF9B4427); // secondary accent

  // Status
  static const success = Color(0xFF00652C);
  static const successStrong = Color(0xFF15803D);
  static const error = Color(0xFFBA1A1A);

  // Surfaces
  static const background = Color(0xFFFFF8F5); // parchment
  static const card = Color(0xFFFFFFFF);
  static const cream1 = Color(0xFFFCF2EB);
  static const cream2 = Color(0xFFF6ECE6);
  static const cream3 = Color(0xFFF0E6E0);

  // Text
  static const textPrimary = Color(0xFF1F1B17);
  static const textSecondary = Color(0xFF564338);
  static const textHint = Color(0xFF897267);

  // Borders
  static const border = Color(0xFFDDC1B3);
  static Color get borderSoft => border.withValues(alpha: 0.5);

  // Warm shadow (never pure black)
  static Color get shadow => const Color(0xFF564338).withValues(alpha: 0.08);

  // Status tints for chips
  static Color get successTint => success.withValues(alpha: 0.10);
  static Color get errorTint => error.withValues(alpha: 0.10);
  static Color get terracottaTint => terracotta.withValues(alpha: 0.12);
}
