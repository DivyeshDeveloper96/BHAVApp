import 'package:bhavapp/core/theme/app_colors.dart';
import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Short message at the bottom of the screen.
class AppToast {
  const AppToast._();

  /// Test seam: GetX keeps its snackbar queue in static state, which leaks
  /// between widget tests. Tests that do not check toasts turn them off.
  @visibleForTesting
  static bool suppress = false;

  static void show(String title, {String? message, bool isError = false}) {
    if (suppress) return;
    // A message is never worth breaking the flow that asked for it.
    if (Get.overlayContext == null) return;
    try {
      _show(title, message, isError);
    } catch (e) {
      debugPrint('[AppToast] Could not show "$title": $e');
    }
  }

  static void _show(String title, String? message, bool isError) {
    Get.rawSnackbar(
      backgroundColor: AppColors.textPrimary,
      borderRadius: 12,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      messageText: Row(
        children: [
          Icon(
            isError ? Icons.error : Icons.check_circle,
            color: isError ? const Color(0xFFFFB4AB) : const Color(0xFF4ADE80),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelLg.copyWith(color: Colors.white),
                ),
                if (message != null)
                  Text(
                    message,
                    style: AppTextStyles.bodySm.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
