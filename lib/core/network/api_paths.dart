/// Endpoint paths for the BHAVApp backend.
///
/// TODO(api): fill these from the API documentation. An empty path means the
/// endpoint is not configured yet; the network layer returns a clear
/// "not configured" failure instead of calling a wrong URL.
///
/// Use `{id}` for a path parameter, for example `/reports/{id}`.
class ApiPaths {
  const ApiPaths._();

  // Auth server
  static const sendOtp = '';
  static const verifyOtp = '';
  static const refreshToken = '';
  static const logout = '';
  static const completeRegistration = '';

  // API server
  static const getProfile = '';
  static const updateProfile = '';
  static const getHome = '';
  static const getSadhanaReports = '';
  static const getSadhanaReportDetail = ''; // e.g. '/sadhana/reports/{id}'
  static const saveSadhanaDraft = '';
  static const submitSadhanaReport = '';
}

/// Field names used by the token refresh call and token responses.
///
/// TODO(api): confirm with the backend. Reading accepts both styles.
class TokenFields {
  const TokenFields._();

  static const accessTokenKeys = ['access_token', 'accessToken', 'token'];
  static const refreshTokenKeys = ['refresh_token', 'refreshToken'];

  /// Key used to send the refresh token in the refresh request body.
  static const refreshRequestKey = 'refresh_token';
}

/// Request body field names.
///
/// TODO(api): confirm with the backend.
class RequestFields {
  const RequestFields._();

  static const phone = 'phone';
  static const otp = 'otp';
}
