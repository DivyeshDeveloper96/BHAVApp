import 'package:bhavapp/core/app_flavor.dart';

/// Environment values. Base URLs are injected at build time with
/// `--dart-define` so no host is hard-coded and dev/prod can differ.
///
/// Example:
///   flutter run --dart-define=FLAVOR=dev \
///     --dart-define=AUTH_BASE_URL=https://auth.example.com \
///     --dart-define=API_BASE_URL=https://api.example.com
class EnvironmentConfig {
  const EnvironmentConfig({
    required this.name,
    required this.appName,
    required this.authBaseUrl,
    required this.apiBaseUrl,
    required this.isProduction,
  });

  final String name;
  final String appName;

  /// Login, OTP, registration and token refresh.
  final String authBaseUrl;

  /// Profile, home, Sadhana Report and everything else.
  final String apiBaseUrl;
  final bool isProduction;
}

class AppConstants {
  const AppConstants._();

  static const String _authBaseUrl = String.fromEnvironment('AUTH_BASE_URL');
  static const String _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static const EnvironmentConfig dev = EnvironmentConfig(
    name: 'dev',
    appName: 'BHAVApp Dev',
    authBaseUrl: _authBaseUrl,
    apiBaseUrl: _apiBaseUrl,
    isProduction: false,
  );

  static const EnvironmentConfig prod = EnvironmentConfig(
    name: 'prod',
    appName: 'BHAVApp',
    authBaseUrl: _authBaseUrl,
    apiBaseUrl: _apiBaseUrl,
    isProduction: true,
  );

  static EnvironmentConfig get current =>
      AppConfig.isDev ? dev : prod;
}
