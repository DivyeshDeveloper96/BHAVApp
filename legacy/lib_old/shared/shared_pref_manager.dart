import 'dart:convert';
import 'package:bhavapp/shared/shared_pref_key.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared Preference Manager (Singleton) with cached instance.
class SharedPrefManager {
  SharedPrefManager._privateConstructor();

  static final SharedPrefManager instance =
      SharedPrefManager._privateConstructor();

  SharedPreferences? _prefsCache;

  /// Call once at app startup (before runApp or in main).
  Future<void> init() async {
    _prefsCache ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _prefs {
    assert(_prefsCache != null, 'Call SharedPrefManager.instance.init() first');
    return _prefsCache!;
  }

  // Save String
  Future<void> saveString(SharedPrefKey key, String value) async {
    await _prefs.setString(key.name, value);
  }

  // Get String
  String? getString(SharedPrefKey key) {
    return _prefs.getString(key.name);
  }

  // Save Bool
  Future<void> saveBool(SharedPrefKey key, bool value) async {
    await _prefs.setBool(key.name, value);
  }

  // Get Bool
  bool? getBool(SharedPrefKey key) {
    return _prefs.getBool(key.name);
  }

  // Save Model
  Future<void> saveModel<T>(
    SharedPrefKey key,
    T model,
    Map<String, dynamic> Function(T) toJson,
  ) async {
    final jsonString = jsonEncode(toJson(model));
    await _prefs.setString(key.name, jsonString);
  }

  // Get Model
  T? getModel<T>(
    SharedPrefKey key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final jsonString = _prefs.getString(key.name);
    if (jsonString == null) return null;
    try {
      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return fromJson(jsonMap);
    } catch (e) {
      return null;
    }
  }

  // Remove key
  Future<void> remove(SharedPrefKey key) async {
    await _prefs.remove(key.name);
  }

  // Clear all
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
