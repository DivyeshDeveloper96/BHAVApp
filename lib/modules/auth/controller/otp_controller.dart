import 'dart:async';

import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/core/network/api_input.dart';
import 'package:bhavapp/core/network/api_service.dart';
import 'package:bhavapp/core/network/token_manager.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_key.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_manager.dart';
import 'package:bhavapp/helper/base_controller.dart';
import 'package:bhavapp/modules/auth/model/auth_requests.dart';
import 'package:bhavapp/utils/design_preview.dart';
import 'package:bhavapp/widgets/app_toast.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// OTP entry and verification.
class OtpController extends BaseController {
  static const otpLength = 6;
  static const resendSeconds = 40;

  final otpController = TextEditingController();
  final focusNode = FocusNode();

  final RxString code = ''.obs;
  final RxnString errorText = RxnString();
  final RxInt secondsLeft = resendSeconds.obs;

  late final String phone =
      (Get.arguments is String) ? Get.arguments as String : '';
  Timer? _timer;

  bool get canResend => secondsLeft.value == 0;
  bool get isComplete => code.value.length == otpLength;

  /// `+91 98••••210` style mask for display.
  String get maskedPhone {
    final d = phone.replaceFirst('+91', '').trim();
    if (d.length < 6) return phone;
    return '+91 ${d.substring(0, 2)}••••${d.substring(d.length - 3)}';
  }

  @override
  void onInit() {
    super.onInit();
    _startTimer();
  }

  @override
  void onReady() {
    super.onReady();
    focusNode.requestFocus();
  }

  void onCodeChanged(String value) {
    code.value = value;
    if (errorText.value != null) errorText.value = null;
  }

  void _startTimer() {
    _timer?.cancel();
    secondsLeft.value = resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft.value <= 1) {
        secondsLeft.value = 0;
        t.cancel();
      } else {
        secondsLeft.value--;
      }
    });
  }

  String get countdownText {
    final s = secondsLeft.value;
    return '00:${s.toString().padLeft(2, '0')}';
  }

  Future<void> resend() async {
    if (!canResend || isLoading.value) return;
    otpController.clear();
    code.value = '';
    errorText.value = null;

    if (!DesignPreview.canBypass(ApiInput.sendOtp)) {
      final res = await execute(
        ApiInput.sendOtp,
        () => ApiService.instance.sendOtp(SendOtpRequest(phone: phone)),
      );
      if (res?.isSuccess != true) {
        AppToast.show(
          "Couldn't resend the code",
          message: res?.message,
          isError: true,
        );
        return;
      }
    }
    _startTimer();
    AppToast.show('Code sent', message: 'A new code is on its way.');
  }

  Future<void> verify() async {
    if (!isComplete || isLoading.value) return;
    FocusManager.instance.primaryFocus?.unfocus();

    if (DesignPreview.canBypass(ApiInput.verifyOtp)) {
      await _afterLogin();
      return;
    }

    final res = await execute(
      ApiInput.verifyOtp,
      () => ApiService.instance.verifyOtp(
        VerifyOtpRequest(phone: phone, otp: code.value),
      ),
    );
    final session = res?.data;
    if (res?.isSuccess == true && session != null) {
      await TokenManager().saveSession(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      );
      await _afterLogin();
    } else {
      errorText.value =
          res?.message.isNotEmpty == true
              ? res!.message
              : 'Invalid or expired code. Please check SMS or wait to resend.';
    }
  }

  Future<void> _afterLogin() async {
    final registered = await SharedPrefManager.instance.isRegistrationDone();
    Get.offAllNamed(
      registered ? PageIdentifier.home.path : PageIdentifier.registration.path,
    );
  }

  @override
  void onClose() {
    _timer?.cancel();
    otpController.dispose();
    focusNode.dispose();
    super.onClose();
  }
}
