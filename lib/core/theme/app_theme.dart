import 'package:flutter/material.dart';

import 'light_theme.dart';

/// App theme entry point. The design is light mode only.
class AppTheme {
  const AppTheme._();

  static ThemeData get light => LightTheme.theme;
}
