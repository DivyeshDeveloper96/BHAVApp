import 'package:bhavapp/core/security/secure_storage.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_manager.dart';

/// Keys for values stored in SharedPreferences (non-sensitive only).
///
/// Auth tokens and user data live in [SecureStorage] and are reached only
/// through the typed extension below.
enum SharedPrefKey {
  isLoggedIn,
  isRegistrationDone,
}

extension SharedPrefAuth on SharedPrefManager {
  Future<bool> isLoggedIn() async =>
      await getBool(SharedPrefKey.isLoggedIn) ?? false;

  Future<void> setLoginStatus(bool status) =>
      saveBool(SharedPrefKey.isLoggedIn, status);

  Future<bool> isRegistrationDone() async =>
      await getBool(SharedPrefKey.isRegistrationDone) ?? false;

  Future<void> setRegistrationStatus(bool status) =>
      saveBool(SharedPrefKey.isRegistrationDone, status);

  Future<String?> getAccessToken() => SecureStorage.instance.getAccessToken();

  Future<void> setAccessToken(String token) =>
      SecureStorage.instance.setAccessToken(token);

  Future<String?> getRefreshToken() => SecureStorage.instance.getRefreshToken();

  Future<void> setRefreshToken(String token) =>
      SecureStorage.instance.setRefreshToken(token);
}
