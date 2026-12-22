import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/core/network/api_input.dart';
import 'package:bhavapp/core/network/api_service.dart';
import 'package:bhavapp/helper/base_controller.dart';
import 'package:bhavapp/modules/auth/model/auth_requests.dart';
import 'package:bhavapp/utils/design_preview.dart';
import 'package:bhavapp/widgets/app_toast.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Mobile number entry. Sends the OTP and opens the OTP screen.
class LoginController extends BaseController {
  final phoneController = TextEditingController();
  final RxBool isValid = false.obs;

  /// Indian mobile numbers: 10 digits starting with 6 to 9.
  static final _phonePattern = RegExp(r'^[6-9]\d{9}$');

  String get digits => phoneController.text.replaceAll(RegExp(r'\D'), '');

  /// Full number sent to the server and shown on the OTP screen.
  String get fullPhone => '+91$digits';

  void onPhoneChanged(String _) =>
      isValid.value = _phonePattern.hasMatch(digits);

  Future<void> sendOtp() async {
    if (!isValid.value || isLoading.value) return;
    FocusManager.instance.primaryFocus?.unfocus();

    if (DesignPreview.canBypass(ApiInput.sendOtp)) {
      Get.toNamed(PageIdentifier.otp.path, arguments: fullPhone);
      return;
    }

    final res = await execute(
      ApiInput.sendOtp,
      () => ApiService.instance.sendOtp(SendOtpRequest(phone: fullPhone)),
    );
    if (res?.isSuccess == true) {
      Get.toNamed(PageIdentifier.otp.path, arguments: fullPhone);
    } else {
      AppToast.show(
        "Couldn't send the OTP",
        message:
            res?.message.isNotEmpty == true
                ? res!.message
                : 'Please check your number and try again.',
        isError: true,
      );
    }
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}
