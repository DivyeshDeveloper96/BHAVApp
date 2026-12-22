import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted key/value storage for sensitive data.
///
/// Backed by:
///   * Android: EncryptedSharedPreferences (AES-256)
///   * iOS: Keychain, accessibility `first_unlock_this_device`
///
/// Only sensitive data lives here: auth tokens, user identifiers, cached
/// profile blobs and the offline mutation queue. Non-sensitive UI flags stay
/// in SharedPreferences via `SharedPrefManager`.
class SecureStorage {
  SecureStorage._();

  static final SecureStorage instance = SecureStorage._();

  static const _androidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
  );
  static const _iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: _androidOptions,
    iOptions: _iosOptions,
  );

  // Key names
  static const String kAccessToken = 'secure_access_token';
  static const String kRefreshToken = 'secure_refresh_token';
  static const String kUserId = 'secure_user_id';
  static const String kUserProfile = 'secure_user_profile';
  static const String kOfflineMutationQueue = 'secure_offline_mutation_queue';
  static const String kSadhanaDraft = 'secure_sadhana_draft';

  Future<String?> read(String key) => _storage.read(key: key);

  /// Writes [value] for [key]. A null or empty value deletes the entry.
  Future<void> write(String key, String? value) async {
    if (value == null || value.isEmpty) {
      await _storage.delete(key: key);
      return;
    }
    await _storage.write(key: key, value: value);
  }

  Future<void> delete(String key) => _storage.delete(key: key);

  /// Deletes every entry. Used on logout and forced logout.
  Future<void> deleteAll() => _storage.deleteAll();

  Future<void> setAccessToken(String token) => write(kAccessToken, token);
  Future<String?> getAccessToken() => read(kAccessToken);

  Future<void> setRefreshToken(String token) => write(kRefreshToken, token);
  Future<String?> getRefreshToken() => read(kRefreshToken);
}
