import 'package:get/get.dart';
import 'shared_pref_manager.dart';
import 'shared_pref_key.dart';

/// Reactive auth state — register via Get.put() at app startup.
class AuthState extends GetxService {
  final isLoggedIn = false.obs;

  Future<AuthState> init() async {
    isLoggedIn.value = SharedPrefManager.instance.isLoggedIn();
    return this;
  }

  void setLoggedIn(bool value) {
    isLoggedIn.value = value;
    SharedPrefManager.instance.setLoginStatus(value);
  }
}
