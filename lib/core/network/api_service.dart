import 'package:bhavapp/core/network/api_input.dart';
import 'package:bhavapp/core/network/api_request.dart';
import 'package:bhavapp/core/network/base_response.dart';
import 'package:bhavapp/core/network/network_client_manager.dart';
import 'package:bhavapp/modules/auth/model/auth_requests.dart';
import 'package:bhavapp/modules/auth/model/auth_session.dart';

/// Single entry point for every network call.
///
/// A proper class (not static helpers), so it can be injected and replaced
/// with a fake in tests: `ApiService.instance = FakeApiService();`.
///
/// Add one method per endpoint. Each method names the [ApiInput] and the
/// response type, and nothing else. Headers, tokens, retry, cache and error
/// handling all happen in [NetworkClientManager].
class ApiService {
  /// Singleton. Replace in tests.
  static ApiService instance = ApiService._();

  ApiService._();
  ApiService.forTesting();

  NetworkClientManager _clientFor(ApiInput input) =>
      NetworkClientManager(baseUrl: input.server.baseUrl);

  Future<BaseResponse<T>?> _call<T>(
    ApiInput input, {
    BaseRequestModel? model,
    String? pathParam,
  }) => _clientFor(input).request<T>(input, model: model, pathParam: pathParam);

  // ── Auth ────────────────────────────────────────────────────────────────

  Future<BaseResponse<Map<String, dynamic>>?> sendOtp(SendOtpRequest request) =>
      _call<Map<String, dynamic>>(ApiInput.sendOtp, model: request);

  Future<BaseResponse<AuthSession>?> verifyOtp(VerifyOtpRequest request) =>
      _call<AuthSession>(ApiInput.verifyOtp, model: request);

  Future<BaseResponse<Map<String, dynamic>>?> completeRegistration(
    BaseRequestModel request,
  ) => _call<Map<String, dynamic>>(
    ApiInput.completeRegistration,
    model: request,
  );

  Future<BaseResponse<Map<String, dynamic>>?> logout() =>
      _call<Map<String, dynamic>>(ApiInput.logout);

  // ── Profile ─────────────────────────────────────────────────────────────

  Future<BaseResponse<dynamic>?> getProfile() =>
      _call<dynamic>(ApiInput.getProfile);

  Future<BaseResponse<dynamic>?> updateProfile(BaseRequestModel request) =>
      _call<dynamic>(ApiInput.updateProfile, model: request);

  // ── Home ────────────────────────────────────────────────────────────────

  Future<BaseResponse<dynamic>?> getHome() => _call<dynamic>(ApiInput.getHome);

  // ── Sadhana Report ──────────────────────────────────────────────────────

  Future<BaseResponse<dynamic>?> getSadhanaReports({BaseRequestModel? query}) =>
      _call<dynamic>(ApiInput.getSadhanaReports, model: query);

  Future<BaseResponse<dynamic>?> getSadhanaReportDetail(String id) =>
      _call<dynamic>(ApiInput.getSadhanaReportDetail, pathParam: id);

  Future<BaseResponse<dynamic>?> saveSadhanaDraft(BaseRequestModel request) =>
      _call<dynamic>(ApiInput.saveSadhanaDraft, model: request);

  Future<BaseResponse<dynamic>?> submitSadhanaReport(
    BaseRequestModel request,
  ) => _call<dynamic>(ApiInput.submitSadhanaReport, model: request);
}
