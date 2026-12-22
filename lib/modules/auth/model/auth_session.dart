import 'package:bhavapp/core/network/api_paths.dart';

/// Result of a successful OTP verification (or token refresh).
///
/// Reads both snake_case and camelCase token names (see [TokenFields]).
/// The full raw payload is kept in [raw] so feature code can read extra
/// fields (for example a `user` object) without changing this class.
class AuthSession {
  final String accessToken;
  final String? refreshToken;
  final Map<String, dynamic> raw;

  const AuthSession({
    required this.accessToken,
    this.refreshToken,
    this.raw = const {},
  });

  static String? _first(Map<String, dynamic> m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v is String && v.isNotEmpty) return v;
    }
    return null;
  }

  /// Throws [FormatException] when no access token is present, so the parser
  /// reports a clear failure instead of storing an empty session.
  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final access = _first(json, TokenFields.accessTokenKeys);
    if (access == null) {
      throw const FormatException('Response has no access token');
    }
    return AuthSession(
      accessToken: access,
      refreshToken: _first(json, TokenFields.refreshTokenKeys),
      raw: json,
    );
  }
}
