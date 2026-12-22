import 'package:bhavapp/core/network/api_paths.dart';
import 'package:bhavapp/core/network/api_request.dart';
import 'package:bhavapp/core/network/response_cache.dart';
import 'package:bhavapp/core/network/token_manager.dart';
import 'package:bhavapp/utils/app_constants.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

/// Which backend an endpoint talks to. Base URLs come from
/// [AppConstants] (set with `--dart-define`).
enum ServerType {
  /// Login, OTP, registration, token refresh.
  auth,

  /// Profile, home, Sadhana Report and everything else.
  general;

  /// Test seam: per-server base URL overrides.
  @visibleForTesting
  static final Map<ServerType, String> testBaseUrls = {};

  String get baseUrl {
    final override = testBaseUrls[this];
    if (override != null) return override;
    switch (this) {
      case ServerType.auth:
        return AppConstants.current.authBaseUrl;
      case ServerType.general:
        return AppConstants.current.apiBaseUrl;
    }
  }
}

/// One value per endpoint. Path, method, server, caching and auth rules for
/// each call live here, so adding an endpoint is a change in this file plus
/// a method in `ApiService`.
enum ApiInput {
  // Auth
  sendOtp,
  verifyOtp,
  refreshToken,
  logout,
  completeRegistration,
  // Profile
  getProfile,
  updateProfile,
  // Home
  getHome,
  // Sadhana Report
  getSadhanaReports,
  getSadhanaReportDetail,
  saveSadhanaDraft,
  submitSadhanaReport,
}

/// Test seam: per-endpoint path overrides.
@visibleForTesting
final Map<ApiInput, String> testApiPaths = {};

extension ApiInputExtension on ApiInput {
  ServerType get server {
    switch (this) {
      case ApiInput.sendOtp:
      case ApiInput.verifyOtp:
      case ApiInput.refreshToken:
      case ApiInput.logout:
      case ApiInput.completeRegistration:
        return ServerType.auth;
      default:
        return ServerType.general;
    }
  }

  String get path {
    final override = testApiPaths[this];
    if (override != null) return override;
    switch (this) {
      case ApiInput.sendOtp:
        return ApiPaths.sendOtp;
      case ApiInput.verifyOtp:
        return ApiPaths.verifyOtp;
      case ApiInput.refreshToken:
        return ApiPaths.refreshToken;
      case ApiInput.logout:
        return ApiPaths.logout;
      case ApiInput.completeRegistration:
        return ApiPaths.completeRegistration;
      case ApiInput.getProfile:
        return ApiPaths.getProfile;
      case ApiInput.updateProfile:
        return ApiPaths.updateProfile;
      case ApiInput.getHome:
        return ApiPaths.getHome;
      case ApiInput.getSadhanaReports:
        return ApiPaths.getSadhanaReports;
      case ApiInput.getSadhanaReportDetail:
        return ApiPaths.getSadhanaReportDetail;
      case ApiInput.saveSadhanaDraft:
        return ApiPaths.saveSadhanaDraft;
      case ApiInput.submitSadhanaReport:
        return ApiPaths.submitSadhanaReport;
    }
  }

  /// True when the path (and base URL) are filled in.
  bool get isConfigured => path.isNotEmpty && server.baseUrl.isNotEmpty;

  String url(String baseUrl) => '$baseUrl$path';

  String urlWithParam(String baseUrl, String param) =>
      '$baseUrl${path.replaceFirst('{id}', Uri.encodeComponent(param))}';

  RequestType get requestType {
    switch (this) {
      case ApiInput.sendOtp:
      case ApiInput.verifyOtp:
      case ApiInput.refreshToken:
      case ApiInput.logout:
      case ApiInput.completeRegistration:
      case ApiInput.saveSadhanaDraft:
      case ApiInput.submitSadhanaReport:
        return RequestType.post;
      case ApiInput.updateProfile:
        return RequestType.put;
      case ApiInput.getProfile:
      case ApiInput.getHome:
      case ApiInput.getSadhanaReports:
      case ApiInput.getSadhanaReportDetail:
        return RequestType.get;
    }
  }

  /// Query parameters: GET requests send the model as query.
  Map<String, dynamic>? query(BaseRequestModel? model) =>
      requestType == RequestType.get ? model?.toCleanMap() : null;

  /// JSON body: every other method sends the model as body.
  Map<String, dynamic>? body(BaseRequestModel? model) =>
      requestType == RequestType.get ? null : model?.toCleanMap();

  /// Endpoints that must not carry (or refresh) a bearer token.
  /// A 401 on these means wrong credentials, not an expired session.
  bool get isPublic {
    switch (this) {
      case ApiInput.sendOtp:
      case ApiInput.verifyOtp:
      case ApiInput.refreshToken:
      case ApiInput.completeRegistration:
        return true;
      default:
        return false;
    }
  }

  CacheGroup get cacheGroup {
    switch (this) {
      case ApiInput.sendOtp:
      case ApiInput.verifyOtp:
      case ApiInput.refreshToken:
      case ApiInput.logout:
      case ApiInput.completeRegistration:
        return CacheGroup.auth;
      case ApiInput.getProfile:
      case ApiInput.updateProfile:
        return CacheGroup.profile;
      case ApiInput.getHome:
        return CacheGroup.home;
      case ApiInput.getSadhanaReports:
      case ApiInput.getSadhanaReportDetail:
      case ApiInput.saveSadhanaDraft:
      case ApiInput.submitSadhanaReport:
        return CacheGroup.sadhana;
    }
  }

  /// Cache lifetime for GET responses.
  Duration get cacheTtl {
    switch (this) {
      case ApiInput.getHome:
        return const Duration(minutes: 2);
      case ApiInput.getProfile:
        return const Duration(minutes: 5);
      case ApiInput.getSadhanaReports:
      case ApiInput.getSadhanaReportDetail:
        return const Duration(seconds: 30);
      default:
        return ResponseCache.defaultTtl;
    }
  }

  /// Per-endpoint timeout. Null uses the client default.
  Duration? get requestTimeout {
    switch (this) {
      case ApiInput.sendOtp:
      case ApiInput.verifyOtp:
      case ApiInput.refreshToken:
        return const Duration(seconds: 30);
      default:
        return null;
    }
  }

  /// Cache groups to invalidate after this mutation succeeds.
  List<CacheGroup> get invalidatesGroups {
    switch (this) {
      case ApiInput.updateProfile:
        return [CacheGroup.profile];
      case ApiInput.saveSadhanaDraft:
      case ApiInput.submitSadhanaReport:
        return [CacheGroup.sadhana, CacheGroup.home];
      case ApiInput.logout:
        return CacheGroup.values;
      default:
        return [];
    }
  }

  /// Whether the body is sent as form-urlencoded instead of JSON.
  bool get isFormUrlEncoded => false;

  /// Authorization headers. Public endpoints get no token.
  Future<Map<String, dynamic>> get headers async {
    if (isPublic) return <String, dynamic>{'Content-Type': 'application/json'};
    return TokenManager().getAuthHeaders();
  }

  /// Call after login or refresh to update the in-memory token.
  static void updateCachedToken(String? token) =>
      TokenManager().updateToken(token);

  /// Call on logout.
  static void clearCachedToken() => TokenManager().clearToken();
}
