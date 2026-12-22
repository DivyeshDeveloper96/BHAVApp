import 'package:bhavapp/core/network/api_input.dart';
import 'package:bhavapp/core/network/network_client_manager.dart';
import 'package:bhavapp/core/network/response_cache.dart';
import 'package:bhavapp/core/network/session_expired_notifier.dart';
import 'package:bhavapp/core/network/token_manager.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_key.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_manager.dart';
import 'package:bhavapp/modules/auth/model/auth_requests.dart';
import 'package:bhavapp/modules/auth/model/auth_session.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _base = 'https://api.test';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DioAdapter adapter;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    NetworkClientManager.resetForTesting();
    TokenManager().reset();
    TokenManager.refreshDioFactory = null;
    ResponseCache().clear();

    ServerType.testBaseUrls[ServerType.auth] = _base;
    ServerType.testBaseUrls[ServerType.general] = _base;
    testApiPaths
      ..clear()
      ..[ApiInput.sendOtp] = '/otp'
      ..[ApiInput.verifyOtp] = '/verify'
      ..[ApiInput.refreshToken] = '/refresh'
      ..[ApiInput.getProfile] = '/profile';

    final dio = Dio();
    adapter = DioAdapter(dio: dio);
    NetworkClientManager.testAdapter = adapter;
    TokenManager.refreshDioFactory = () => Dio()..httpClientAdapter = adapter;
  });

  tearDown(() {
    ServerType.testBaseUrls.clear();
    testApiPaths.clear();
    NetworkClientManager.resetForTesting();
  });

  NetworkClientManager client() => NetworkClientManager(baseUrl: _base);

  test('unconfigured endpoint fails clearly without a network call', () async {
    testApiPaths.clear();
    final res = await client().request<dynamic>(ApiInput.getHome);
    expect(res?.isSuccess, isFalse);
    expect(res?.error, 'not_configured');
  });

  test('verifyOtp parses an AuthSession from the envelope', () async {
    adapter.onPost(
      '$_base/verify',
      (s) => s.reply(200, {
        'success': true,
        'data': {'access_token': 'A', 'refresh_token': 'R'},
      }),
      data: {'phone': '+911', 'otp': '1234'},
    );
    final res = await client().request<AuthSession>(
      ApiInput.verifyOtp,
      model: const VerifyOtpRequest(phone: '+911', otp: '1234'),
    );
    expect(res?.isSuccess, isTrue);
    expect(res?.data?.accessToken, 'A');
    expect(res?.data?.refreshToken, 'R');
  });

  test('HTTP 200 with a failed envelope is reported as failure', () async {
    adapter.onPost(
      '$_base/verify',
      (s) => s.reply(200, {
        'ResponseStatus': 'Fail',
        'ResponseMessage': 'Invalid OTP',
      }),
      data: Matchers.any,
    );
    final res = await client().request<AuthSession>(
      ApiInput.verifyOtp,
      model: const VerifyOtpRequest(phone: '+911', otp: '0000'),
    );
    expect(res?.isSuccess, isFalse);
    expect(res?.message, 'Invalid OTP');
  });

  test('401 on a public endpoint does not refresh or log out', () async {
    await TokenManager().saveSession(accessToken: 'old', refreshToken: 'r');
    // If a refresh ran, the stored token would become 'new'.
    adapter.onPost(
      '$_base/refresh',
      (s) => s.reply(200, {
        'data': {'access_token': 'new'},
      }),
      data: Matchers.any,
    );
    adapter.onPost(
      '$_base/verify',
      (s) => s.reply(401, {'success': false, 'message': 'Wrong OTP'}),
      data: Matchers.any,
    );
    final res = await client().request<AuthSession>(
      ApiInput.verifyOtp,
      model: const VerifyOtpRequest(phone: '+911', otp: '0000'),
    );
    expect(res?.isSuccess, isFalse);
    expect(res?.message, 'Wrong OTP');
    expect(await SharedPrefManager.instance.getAccessToken(), 'old');
  });

  test('401 triggers one refresh then retries with the new token', () async {
    await TokenManager().saveSession(accessToken: 'old', refreshToken: 'r1');
    adapter
      ..onGet(
        '$_base/profile',
        (s) => s.reply(401, {'success': false}),
        headers: {'Authorization': 'Bearer old'},
      )
      ..onPost(
        '$_base/refresh',
        (s) => s.reply(200, {
          'success': true,
          'data': {'access_token': 'new', 'refresh_token': 'r2'},
        }),
        data: {'refresh_token': 'r1'},
      )
      ..onGet(
        '$_base/profile',
        (s) => s.reply(200, {
          'success': true,
          'data': {'name': 'Asha'},
        }),
        headers: {'Authorization': 'Bearer new'},
      );

    final res = await client().request<dynamic>(ApiInput.getProfile);
    expect(res?.isSuccess, isTrue);
    expect((res?.data as Map)['name'], 'Asha');
    expect(await SharedPrefManager.instance.getAccessToken(), 'new');
    expect(await SharedPrefManager.instance.getRefreshToken(), 'r2');
  });

  test('refresh failure forces logout and notifies the app', () async {
    await TokenManager().saveSession(accessToken: 'old', refreshToken: 'r1');
    // Move the "fresh login" guard out of the way.
    await Future<void>.delayed(Duration.zero);
    TokenManager().reset();

    adapter
      ..onGet(
        '$_base/profile',
        (s) => s.reply(401, {'success': false}),
        headers: {'Authorization': 'Bearer old'},
      )
      ..onPost(
        '$_base/refresh',
        (s) => s.reply(401, {'success': false}),
        data: Matchers.any,
      );

    var expired = false;
    final sub = SessionExpiredNotifier().onSessionExpired.listen(
      (_) => expired = true,
    );

    // reset() cleared the memory token; reload it from storage.
    await SharedPrefManager.instance.setLoginStatus(true);
    final res = await client().request<dynamic>(ApiInput.getProfile);
    await Future<void>.delayed(Duration.zero);

    expect(res?.isSuccess, isFalse);
    expect(expired, isTrue);
    expect(await SharedPrefManager.instance.getAccessToken(), isNull);
    await sub.cancel();
  });

  test('public endpoints never send an Authorization header', () async {
    await TokenManager().saveSession(accessToken: 'secret', refreshToken: 'r');
    final headers = await ApiInput.sendOtp.headers;
    expect(headers.containsKey('Authorization'), isFalse);
    final authed = await ApiInput.getProfile.headers;
    expect(authed['Authorization'], 'Bearer secret');
  });
}
