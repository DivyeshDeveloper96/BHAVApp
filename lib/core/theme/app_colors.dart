import 'package:flutter/material.dart';

/// BHAVApp colour tokens.
///
/// Source: the Stitch screens (project "BAVS APP") for Splash, Login, OTP,
/// Registration and Home, which use the "Calm Institutional" palette:
/// one strong brand blue, neutral surfaces, white cards with soft borders.
///
/// The earlier style guide (`BHAVApp-UI-Style-Guide.md`) describes a saffron
/// palette instead (primary `#B45309`, parchment `#FFF8F5`). The two do not
/// match. To switch, change the values in this file only. No screen reads a
/// hex value directly.
class AppColors {
  const AppColors._();

  // Brand
  static const primary = Color(0xFF0D4081);
  static const primaryHover = Color(0xFF002A5D);
  static const primaryDeep = Color(0xFF001E49); // splash gradient start
  static const primaryTint = Color(0xFFD7E2FF); // icon chips, badges
  static const primaryWash = Color(0xFFF2F7FF); // selected tab, soft buttons
  static const onPrimaryMuted = Color(0xFF88AEF6);
  static const link = Color(0xFF1157CE);

  // Surfaces
  static const background = Color(0xFFFAFAFA);
  static const card = Color(0xFFFFFFFF);
  static const sunken = Color(0xFFF5F5F5);
  static const sunkenAlt = Color(0xFFF3F4F6);
  static const imagePlaceholder = Color(0xFFEFEDED);

  // Text
  static const textPrimary = Color(0xFF171717);
  static const textSecondary = Color(0xFF525252);
  static const textHint = Color(0xFF737781);

  // Borders
  static const border = Color(0xFFE5E5E5);

  // Status
  static const success = Color(0xFF006C35);
  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);
  static const warning = Color(0xFFAD4E00);

  static Color get shadow => primary.withValues(alpha: 0.12);
}
