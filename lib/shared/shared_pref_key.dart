import 'dart:convert';

import 'package:bhavapp/modules/login/verifyOtpModel.dart';
import 'package:bhavapp/shared/shared_pref_manager.dart';

/// Enum for all Shared Preferences keys
enum SharedPrefKey {
  isLoggedIn,
  isRegistrationDone,
  accessToken,
  userModel,
  userRole,
  dashboarAddSchoolBtnClicked,
}

extension SharedPref on SharedPrefManager {
  bool isLoggedIn() {
    return getBool(SharedPrefKey.isLoggedIn) ?? false;
  }

  Future<void> setLoginStatus(bool status) async {
    await saveBool(SharedPrefKey.isLoggedIn, status);
  }

  Future<void> setRegistrationStatus(bool status) async {
    await saveBool(SharedPrefKey.isRegistrationDone, status);
  }

  bool isRegistrationDone() {
    return getBool(SharedPrefKey.isRegistrationDone) ?? false;
  }

  String? getAccessToken() {
    return getString(SharedPrefKey.accessToken);
  }

  Future<void> setAccessToken(String token) async {
    await saveString(SharedPrefKey.accessToken, token);
  }

  VerifyOtpModel? getUserModel() {
    final jsonString = getString(SharedPrefKey.userModel);
    if (jsonString == null) return null;
    try {
      final Map<String, dynamic> map =
          jsonDecode(jsonString) as Map<String, dynamic>;
      return VerifyOtpModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> setUserModel(VerifyOtpModel model) async {
    final jsonString = jsonEncode(model.toJson());
    await saveString(SharedPrefKey.userModel, jsonString);
  }
}
