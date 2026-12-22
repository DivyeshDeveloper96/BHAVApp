import 'package:bhavapp/core/services/connectivity_service.dart';
import 'package:get/get.dart';

/// Global dependencies available to every screen.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    // ConnectivityService is created at startup (needs async init).
    // Register feature controllers in per-feature modules, for example
    // `auth_module.dart`, and attach them in PageIdentifier.getBinding.
    if (!Get.isRegistered<ConnectivityService>()) {
      Get.putAsync(() => ConnectivityService().init(), permanent: true);
    }
  }
}
