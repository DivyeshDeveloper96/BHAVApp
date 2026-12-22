import 'package:bhavapp/core/theme/app_colors.dart';
import 'package:bhavapp/core/theme/app_dimensions.dart';
import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:bhavapp/modules/auth/controller/otp_controller.dart';
import 'package:bhavapp/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Stitch: "OTP Verification (Full Screen)".
class OtpScreen extends GetView<OtpController> {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 64,
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
        titleSpacing: 4,
        title: Row(
          children: [
            IconButton(
              tooltip: 'Go back',
              icon: const Icon(
                Icons.arrow_back,
                color: AppColors.textSecondary,
              ),
              onPressed: Get.back,
            ),
            const IconBadge(
              icon: Icons.spa,
              size: 32,
              iconSize: 18,
              background: Color(0x99D7E2FF),
            ),
            const SizedBox(width: 6),
            Text(
              'BHAVApp',
              style: AppTextStyles.headlineSm.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppDimens.radiusPill),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'STEP 2 OF 3',
              style: AppTextStyles.labelSm.copyWith(
                letterSpacing: 0.8,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const IconBadge(
                    icon: Icons.mark_email_read,
                    size: 48,
                    iconSize: 28,
                    background: Color(0x99D7E2FF),
                  ),
                  const SizedBox(height: 8),
                  Text('Verify OTP Code', style: AppTextStyles.headlineMd),
                  const SizedBox(height: 4),
                  Text(
                    'Enter the 6-digit verification code sent to your registered mobile number for authentication.',
                    style: AppTextStyles.bodyMd,
                  ),
                  const SizedBox(height: 16),
                  _PhoneSummary(controller: controller),
                  const SizedBox(height: 16),
                  _OtpBoxes(controller: controller),
                  const SizedBox(height: 8),
                  Obx(() {
                    final err = controller.errorText.value;
                    return err == null
                        ? const SizedBox.shrink()
                        : _ErrorBanner(text: err);
                  }),
                  const SizedBox(height: 8),
                  _ResendRow(controller: controller),
                  const SizedBox(height: 32),
                  Obx(
                    () => PrimaryButton(
                      label: 'Verify & Continue',
                      leadingIcon: Icons.verified_user,
                      loading: controller.isLoading.value,
                      onPressed:
                          controller.code.value.length ==
                                  OtpController.otpLength
                              ? controller.verify
                              : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.verified,
                        size: 16,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Secure Vaishnava Community Sign-in • Confidential Devotee Portal',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.labelSm.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhoneSummary extends StatelessWidget {
  final OtpController controller;
  const _PhoneSummary({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.radiusCardSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const IconBadge(
            icon: Icons.smartphone,
            size: 36,
            iconSize: 18,
            background: Color(0x99D7E2FF),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '6-digit verification code sent to',
                  style: AppTextStyles.bodySm,
                ),
                Text(
                  controller.maskedPhone,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelLg.copyWith(letterSpacing: 0.5),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: Get.back,
            icon: const Icon(Icons.edit, size: 14),
            label: const Text('Edit'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              backgroundColor: AppColors.background,
              side: const BorderSide(color: AppColors.border),
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              textStyle: AppTextStyles.labelMd,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Six boxes drawn over one hidden text field, so paste and SMS autofill work.
class _OtpBoxes extends StatelessWidget {
  final OtpController controller;
  const _OtpBoxes({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Obx(() {
          final code = controller.code.value;
          final hasError = controller.errorText.value != null;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: controller.focusNode.requestFocus,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(OtpController.otpLength, (i) {
                final filled = i < code.length;
                final active = i == code.length && i < OtpController.otpLength;
                return _OtpBox(
                  char: filled ? code[i] : null,
                  active: active,
                  error: hasError,
                );
              }),
            ),
          );
        }),
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: controller.otpController,
              focusNode: controller.focusNode,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              maxLength: OtpController.otpLength,
              enableInteractiveSelection: false,
              showCursor: false,
              onChanged: controller.onCodeChanged,
              onSubmitted: (_) => controller.verify(),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(counterText: ''),
            ),
          ),
        ),
      ],
    );
  }
}

class _OtpBox extends StatelessWidget {
  final String? char;
  final bool active;
  final bool error;
  const _OtpBox({this.char, required this.active, required this.error});

  @override
  Widget build(BuildContext context) {
    final borderColor =
        error
            ? AppColors.error
            : active
            ? AppColors.primary
            : AppColors.border;
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.radiusInput),
        border: Border.all(color: borderColor, width: active ? 2 : 1),
        boxShadow:
            active
                ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.20),
                    spreadRadius: 2,
                  ),
                ]
                : null,
      ),
      child:
          char != null
              ? Text(
                char!,
                style: AppTextStyles.headlineMd.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              )
              : active
              ? const _BlinkingCursor()
              : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.border,
                  shape: BoxShape.circle,
                ),
              ),
    );
  }
}

class _BlinkingCursor extends StatefulWidget {
  const _BlinkingCursor();

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _c,
    child: Container(
      width: 2,
      height: 24,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
    ),
  );
}

class _ErrorBanner extends StatelessWidget {
  final String text;
  const _ErrorBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.errorContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppDimens.radiusCardSm),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error, size: 18, color: AppColors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                text,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onErrorContainer,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResendRow extends StatelessWidget {
  final OtpController controller;
  const _ResendRow({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.radiusCardSm),
        border: Border.all(color: AppColors.border),
      ),
      child: Obx(() {
        final canResend = controller.canResend;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: AppTextStyles.labelMd.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text:
                                canResend
                                    ? "Didn't get the code?"
                                    : 'Resend code in ',
                          ),
                          if (!canResend)
                            TextSpan(
                              text: controller.countdownText,
                              style: AppTextStyles.labelLg.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: canResend ? controller.resend : null,
              style: TextButton.styleFrom(
                disabledForegroundColor: AppColors.textHint,
                minimumSize: const Size(0, 32),
              ),
              child: const Text('Resend SMS'),
            ),
          ],
        );
      }),
    );
  }
}
