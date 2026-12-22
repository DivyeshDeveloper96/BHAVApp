import 'package:bhavapp/core/theme/app_colors.dart';
import 'package:bhavapp/core/theme/app_dimensions.dart';
import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:bhavapp/modules/auth/controller/login_controller.dart';
import 'package:bhavapp/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Stitch: "Login - Mobile No. (Full Screen)".
class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _Invocation(),
                  const SizedBox(height: 16),
                  _PhoneCard(controller: controller),
                  const SizedBox(height: 16),
                  const _TrustFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Invocation extends StatelessWidget {
  const _Invocation();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'ŚRĪ ŚRĪ GURU GAURĀṄGA JAYATAḤ',
          style: AppTextStyles.eyebrow,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.10),
              width: 4,
            ),
          ),
          child: const Icon(Icons.spa, size: 34, color: AppColors.primary),
        ),
        const SizedBox(height: 12),
        Text('Welcome to BHAVApp', style: AppTextStyles.headlineMd),
        const SizedBox(height: 2),
        Text(
          'Devotee Companion',
          style: AppTextStyles.labelMd.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            'Under the Divine Guidance of HH Bhakti Ashraya Vaishnava Swami',
            textAlign: TextAlign.center,
            style: AppTextStyles.quote.copyWith(fontSize: 12, height: 1.5),
          ),
        ),
      ],
    );
  }
}

class _PhoneCard extends StatelessWidget {
  final LoginController controller;
  const _PhoneCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mobile Number',
                style: AppTextStyles.labelLg.copyWith(fontSize: 12),
              ),
              Text(
                'OTP Verification',
                style: AppTextStyles.labelSm.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            height: AppDimens.fieldHeight,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppDimens.radiusSegment),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.only(left: 12, right: 8),
                  decoration: const BoxDecoration(
                    color: AppColors.sunkenAlt,
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(11),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Text('🇮🇳', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 6),
                      Text(
                        '+91',
                        style: AppTextStyles.labelLg.copyWith(
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: controller.phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    maxLength: 10,
                    onChanged: controller.onPhoneChanged,
                    onSubmitted: (_) => controller.sendOtp(),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: AppTextStyles.bodyLg.copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: '98765 43210',
                      hintStyle: AppTextStyles.bodyLg.copyWith(
                        color: AppColors.textHint,
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(
                    Icons.phone_iphone,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.sms_outlined,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'We will send a one-time passcode (OTP) via SMS.',
                  style: AppTextStyles.bodySm,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Obx(
            () => PrimaryButton(
              label: 'Get Verification OTP',
              trailingIcon: Icons.arrow_forward,
              loading: controller.isLoading.value,
              onPressed: controller.isValid.value ? controller.sendOtp : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustFooter extends StatelessWidget {
  const _TrustFooter();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.verified_user_outlined,
              size: 15,
              color: AppColors.primary,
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
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            style: AppTextStyles.bodySm,
            children: [
              const TextSpan(text: "By continuing, you agree to BHAVApp's "),
              TextSpan(
                text: 'Terms of Seva',
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const TextSpan(text: ' and '),
              TextSpan(
                text: 'Privacy Policy',
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const TextSpan(text: '.'),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
