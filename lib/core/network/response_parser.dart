import 'package:bhavapp/core/network/api_input.dart';
import 'package:bhavapp/modules/auth/model/auth_session.dart';

/// Outcome of parsing one response payload.
class ParseResult<T> {
  final bool isSuccess;
  final T? data;
  final String? error;

  const ParseResult.success(this.data)
      : isSuccess = true,
        error = null;

  const ParseResult.failure(this.error)
      : isSuccess = false,
        data = null;
}

/// Maps each [ApiInput] to the function that turns its response payload into
/// a typed model. Add one entry per endpoint as models are created.
class TaskParserRegistry {
  const TaskParserRegistry._();

  static Map<String, dynamic> _asMap(dynamic json) =>
      json is Map ? Map<String, dynamic>.from(json) : <String, dynamic>{};

  static final Map<ApiInput, dynamic Function(dynamic)> _parsers = {
    ApiInput.sendOtp: (json) => _asMap(json),
    ApiInput.verifyOtp: (json) => AuthSession.fromJson(_asMap(json)),
    ApiInput.refreshToken: (json) => AuthSession.fromJson(_asMap(json)),
    ApiInput.logout: (json) => _asMap(json),
    ApiInput.completeRegistration: (json) => _asMap(json),
    // Profile, Home and Sadhana return raw maps/lists until their models exist.
    ApiInput.getProfile: (json) => json,
    ApiInput.updateProfile: (json) => json,
    ApiInput.getHome: (json) => json,
    ApiInput.getSadhanaReports: (json) => json,
    ApiInput.getSadhanaReportDetail: (json) => json,
    ApiInput.saveSadhanaDraft: (json) => json,
    ApiInput.submitSadhanaReport: (json) => json,
  };

  /// Endpoints whose parser needs the whole body, not only the data field.
  static bool usesFullBody(ApiInput task) => false;

  static ParseResult<T> parse<T>(ApiInput task, dynamic data) {
    final parser = _parsers[task];
    if (parser == null) {
      return ParseResult<T>.failure('No parser registered for ${task.name}');
    }
    try {
      return ParseResult<T>.success(parser(data) as T);
    } catch (e) {
      return ParseResult<T>.failure('Parsing error for ${task.name}: $e');
    }
  }
}
