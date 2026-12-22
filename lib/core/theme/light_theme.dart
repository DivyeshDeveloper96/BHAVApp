import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_text_styles.dart';

/// Central light theme (style guide section 11, step 1).
class LightTheme {
  const LightTheme._();

  static ThemeData get theme {
    const scheme = ColorScheme.light(
      primary: AppColors.saffron,
      onPrimary: Colors.white,
      primaryContainer: AppColors.saffronWash,
      onPrimaryContainer: AppColors.deepOchre,
      secondary: AppColors.terracotta,
      onSecondary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      surface: AppColors.card,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.textHint,
      outlineVariant: AppColors.border,
      surfaceContainerLowest: AppColors.card,
      surfaceContainerLow: AppColors.cream1,
      surfaceContainer: AppColors.cream2,
      surfaceContainerHigh: AppColors.cream3,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimens.radiusInput),
      borderSide: BorderSide(color: AppColors.borderSoft),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      dividerColor: AppColors.borderSoft,
      textTheme: TextTheme(
        headlineLarge: AppTextStyles.headlineLarge,
        headlineMedium: AppTextStyles.headlineMedium,
        headlineSmall: AppTextStyles.headlineSmall,
        titleLarge: AppTextStyles.titleLarge,
        titleMedium: AppTextStyles.titleMedium,
        bodyLarge: AppTextStyles.bodyLarge,
        bodyMedium: AppTextStyles.bodyMedium,
        bodySmall: AppTextStyles.bodySmall,
        labelLarge: AppTextStyles.labelLarge,
        labelMedium: AppTextStyles.labelMedium,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background.withValues(alpha: 0.92),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.textPrimary,
        titleTextStyle: AppTextStyles.headlineSmall.copyWith(color: AppColors.saffron),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: AppColors.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          side: BorderSide(color: AppColors.borderSoft),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStateProperty.all(const Size.fromHeight(AppDimens.minTouch)),
          elevation: WidgetStateProperty.all(0),
          backgroundColor: WidgetStateProperty.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) return AppColors.cream3;
            if (s.contains(WidgetState.pressed)) return AppColors.deepOchre;
            return AppColors.saffron;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.disabled) ? AppColors.textHint : Colors.white),
          textStyle: WidgetStateProperty.all(AppTextStyles.labelLarge),
          shape: WidgetStateProperty.all(RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimens.radiusButton))),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppDimens.minTouch),
          foregroundColor: AppColors.saffron,
          side: const BorderSide(color: AppColors.saffron),
          textStyle: AppTextStyles.labelLarge,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimens.radiusButton)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.saffron,
          textStyle: AppTextStyles.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cream1,
        hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: AppDimens.space16, vertical: AppDimens.space16),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
            borderSide: const BorderSide(color: AppColors.saffron, width: 1.5)),
        errorBorder: inputBorder.copyWith(
            borderSide: const BorderSide(color: AppColors.error)),
        focusedErrorBorder: inputBorder.copyWith(
            borderSide: const BorderSide(color: AppColors.error, width: 1.5)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.cream2,
        selectedColor: AppColors.saffron,
        labelStyle: AppTextStyles.labelMedium,
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.background.withValues(alpha: 0.92),
        indicatorColor: AppColors.saffronWash,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => AppTextStyles.labelMedium.copyWith(
            color: s.contains(WidgetState.selected)
                ? AppColors.saffron
                : AppColors.textSecondary)),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? AppColors.saffron
                : AppColors.textSecondary)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimens.radiusSheet)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusCard)),
      ),
      drawerTheme: const DrawerThemeData(backgroundColor: AppColors.card),
      dividerTheme: DividerThemeData(color: AppColors.borderSoft, thickness: 1, space: 1),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.saffron),
    );
  }
}
