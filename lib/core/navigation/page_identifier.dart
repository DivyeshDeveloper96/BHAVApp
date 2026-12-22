import 'package:bhavapp/modules/placeholder/placeholder_screen.dart';
import 'package:bhavapp/modules/splash/splash_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Every named route in the app. Add a value here, then map it in
/// [PageIdentifier.getPage] (and [PageIdentifier.getBinding] if the screen
/// needs controllers).
enum PageIdentifier {
  splash,
  login,
  otp,
  registration,
  home,
  profile,
  sadhanaReport;

  static const PageIdentifier initial = PageIdentifier.splash;

  String get path => '/$name';

  /// Maps a route to its screen. Feature screens replace the placeholders
  /// as they are built from the Stitch designs.
  static Widget getPage(PageIdentifier id) {
    switch (id) {
      case PageIdentifier.splash:
        return const SplashScreen();
      case PageIdentifier.login:
        return const PlaceholderScreen(title: 'Login');
      case PageIdentifier.otp:
        return const PlaceholderScreen(title: 'OTP Verification');
      case PageIdentifier.registration:
        return const PlaceholderScreen(title: 'Registration');
      case PageIdentifier.home:
        return const PlaceholderScreen(title: 'Home');
      case PageIdentifier.profile:
        return const PlaceholderScreen(title: 'Profile');
      case PageIdentifier.sadhanaReport:
        return const PlaceholderScreen(title: 'Sadhana Report');
    }
  }

  /// Controllers created for a route. Null when the screen needs none.
  static Bindings? getBinding(PageIdentifier id) => null;
}
