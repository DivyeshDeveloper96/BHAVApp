import 'dart:async';

import 'package:bhavapp/core/network/api_input.dart';
import 'package:bhavapp/core/network/api_paths.dart';
import 'package:bhavapp/core/network/base_response.dart';
import 'package:bhavapp/core/network/offline_mutation_queue.dart';
import 'package:bhavapp/core/network/response_cache.dart';
import 'package:bhavapp/core/network/session_expired_notifier.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_key.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_manager.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

/// Central token management for the network layer.
///
/// - Caches the access token in memory (no storage read on every request).
/// - Refreshes the token with a single in-flight call. Every request that hits
///   a 401 while a refresh is running awaits that same call, so none can hang.
/// - Forces logout when refresh fails and notifies the app layer.
///
/// Singleton. Call [reset] in tests.
class TokenManager {
  static final TokenManager _instance = TokenManager._();
  factory TokenManager() => _instance;
  TokenManager._();

  String? _accessToken;
  bool _tokenLoaded = false;
  bool _isLoggingOut = false;
  Future<String?>? _refreshFuture;
  DateTime? _lastTokenUpdate;

  /// Test seam: builds the interceptor-free Dio used for the refresh call.
  @visibleForTesting
  static Dio Function()? refreshDioFactory;

  bool get isRefreshing => _refreshFuture != null;

  /// Returns the cached access token, loading it from secure storage once.
  Future<String?> getAccessToken() async {
    if (!_tokenLoaded) {
      final loggedIn = await SharedPrefManager.instance.isLoggedIn();
      if (loggedIn) {
        _accessToken = await SharedPrefManager.instance.getAccessToken();
      }
      _tokenLoaded = true;
    }
    return _accessToken;
  }

  /// JSON headers plus `Authorization: Bearer <token>` when a token exists.
  Future<Map<String, dynamic>> getAuthHeaders() async {
    final token = await getAccessToken();
    final headers = <String, dynamic>{'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Updates the in-memory token. Call after login or refresh.
  void updateToken(String? token) {
    _accessToken = token;
    _tokenLoaded = true;
    if (token != null && token.isNotEmpty) _lastTokenUpdate = DateTime.now();
  }

  /// Clears the in-memory token. Call on logout.
  void clearToken() {
    _accessToken = null;
    _tokenLoaded = false;
  }

  /// Stores tokens securely after login. Also updates the memory cache.
  Future<void> saveSession({
    required String accessToken,
    String? refreshToken,
  }) async {
    await SharedPrefManager.instance.setAccessToken(accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await SharedPrefManager.instance.setRefreshToken(refreshToken);
    }
    await SharedPrefManager.instance.setLoginStatus(true);
    updateToken(accessToken);
  }

  /// Refreshes the access token with the stored refresh token.
  /// Concurrent callers share one call. Returns the new token or null.
  Future<String?> tryRefreshToken() {
    return _refreshFuture ??= _doRefresh().whenComplete(() {
      _refreshFuture = null;
    });
  }

  static String? _firstString(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v is String && v.isNotEmpty) return v;
    }
    return null;
  }

  Future<String?> _doRefresh() async {
    try {
      final stored = await SharedPrefManager.instance.getRefreshToken();
      if (stored == null || stored.isEmpty) return null;
      if (!ApiInput.refreshToken.isConfigured) return null;

      // Fresh Dio without interceptors to avoid refresh loops.
      final dio = refreshDioFactory?.call() ?? Dio();
      final url = ApiInput.refreshToken.url(
        ApiInput.refreshToken.server.baseUrl,
      );

      final response = await dio.post(
        url,
        data: {TokenFields.refreshRequestKey: stored},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode != 200 && response.statusCode != 201) return null;
      final body = response.data;
      if (body is! Map<String, dynamic>) return null;

      final payload = BaseResponse.envelopeData(body);
      final map = payload is Map<String, dynamic> ? payload : body;
      final newAccess = _firstString(map, TokenFields.accessTokenKeys);
      final newRefresh = _firstString(map, TokenFields.refreshTokenKeys);
      if (newAccess == null) return null;

      await saveSession(accessToken: newAccess, refreshToken: newRefresh);
      return newAccess;
    } catch (_) {
      return null;
    }
  }

  /// Clears every credential and tells the app the session ended.
  /// Skipped within 5 seconds of a token update, so a stale 401 from a
  /// pre-login request cannot log out a fresh login.
  Future<void> forceLogout() async {
    if (_isLoggingOut) return;
    final last = _lastTokenUpdate;
    if (last != null && DateTime.now().difference(last).inSeconds < 5) return;

    _isLoggingOut = true;
    try {
      clearToken();
      ResponseCache().clear();
      await OfflineMutationQueue().clear();
      await SharedPrefManager.instance.clearAll();
      SessionExpiredNotifier().notifySessionExpired();
    } finally {
      _isLoggingOut = false;
    }
  }

  /// Resets all internal state. Tests only.
  @visibleForTesting
  void reset() {
    _accessToken = null;
    _tokenLoaded = false;
    _isLoggingOut = false;
    _refreshFuture = null;
    _lastTokenUpdate = null;
  }
}
