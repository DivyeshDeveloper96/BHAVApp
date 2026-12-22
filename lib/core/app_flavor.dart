enum AppFlavor {
  dev,
  prod;

  static AppFlavor fromEnvironment() {
    const value = String.fromEnvironment('FLAVOR', defaultValue: 'prod');
    return switch (value) {
      'dev' => AppFlavor.dev,
      _ => AppFlavor.prod,
    };
  }
}

class AppConfig {
  const AppConfig._();

  static final AppFlavor flavor = AppFlavor.fromEnvironment();

  static bool get isDev => flavor == AppFlavor.dev;

  static bool get isProd => flavor == AppFlavor.prod;
}

// Run commands:
//   flutter run --dart-define=FLAVOR=dev  --dart-define=AUTH_BASE_URL=... --dart-define=API_BASE_URL=...
//   flutter run --dart-define=FLAVOR=prod --dart-define=AUTH_BASE_URL=... --dart-define=API_BASE_URL=...
