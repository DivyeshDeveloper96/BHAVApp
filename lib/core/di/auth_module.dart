import 'package:bhavapp/modules/auth/controller/login_controller.dart';
import 'package:bhavapp/modules/auth/controller/otp_controller.dart';
import 'package:bhavapp/modules/auth/controller/registration_controller.dart';
import 'package:get/get.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => LoginController());
}

class OtpBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => OtpController());
}

class RegistrationBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => RegistrationController());
}
