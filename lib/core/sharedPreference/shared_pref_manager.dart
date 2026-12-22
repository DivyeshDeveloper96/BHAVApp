import 'package:bhavapp/core/security/secure_storage.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_key.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared Preference Manager (singleton).
///
/// Holds non-sensitive key/value data. Sensitive data (tokens, user info) is
/// routed to [SecureStorage] through the typed extensions in
/// `shared_pref_key.dart`.
class SharedPrefManager {
  SharedPrefManager._();

  static final SharedPrefManager instance = SharedPrefManager._();

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<void> saveString(SharedPrefKey key, String value) async =>
      (await _prefs).setString(key.name, value);

  Future<String?> getString(SharedPrefKey key) async =>
      (await _prefs).getString(key.name);

  Future<void> saveBool(SharedPrefKey key, bool value) async =>
      (await _prefs).setBool(key.name, value);

  Future<bool?> getBool(SharedPrefKey key) async =>
      (await _prefs).getBool(key.name);

  Future<void> remove(SharedPrefKey key) async =>
      (await _prefs).remove(key.name);

  /// Clears everything for the current user (logout / session expiry):
  /// all SharedPreferences keys and every [SecureStorage] entry.
  Future<void> clearAll() async {
    await (await _prefs).clear();
    await SecureStorage.instance.deleteAll();
  }
}
