import 'package:bhavapp/core/di/auth_module.dart';
import 'package:bhavapp/core/di/home_module.dart';
import 'package:bhavapp/core/di/sadhana_module.dart';
import 'package:bhavapp/modules/sadhana/view/sadhana_entry_step1_screen.dart';
import 'package:bhavapp/modules/sadhana/view/sadhana_home_screen.dart';
import 'package:bhavapp/widgets/app_bottom_nav.dart';
import 'package:bhavapp/modules/auth/view/login_screen.dart';
import 'package:bhavapp/modules/auth/view/otp_screen.dart';
import 'package:bhavapp/modules/auth/view/registration_step3_screen.dart';
import 'package:bhavapp/modules/home/view/home_screen.dart';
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
  sadhanaReport,
  sadhanaEntry;

  static const PageIdentifier initial = PageIdentifier.splash;

  String get path => '/$name';

  /// Maps a route to its screen. Feature screens replace the placeholders
  /// as they are built from the Stitch designs.
  static Widget getPage(PageIdentifier id) {
    switch (id) {
      case PageIdentifier.splash:
        return const SplashScreen();
      case PageIdentifier.login:
        return const LoginScreen();
      case PageIdentifier.otp:
        return const OtpScreen();
      case PageIdentifier.registration:
        return const RegistrationStep3Screen();
      case PageIdentifier.home:
        return const HomeScreen();
      case PageIdentifier.profile:
        return const PlaceholderScreen(title: 'Profile', tab: AppTab.profile);
      case PageIdentifier.sadhanaReport:
        return const SadhanaHomeScreen();
      case PageIdentifier.sadhanaEntry:
        return const SadhanaEntryStep1Screen();
    }
  }

  /// Controllers created for a route. Null when the screen needs none.
  static Bindings? getBinding(PageIdentifier id) {
    switch (id) {
      case PageIdentifier.login:
        return LoginBinding();
      case PageIdentifier.otp:
        return OtpBinding();
      case PageIdentifier.registration:
        return RegistrationBinding();
      case PageIdentifier.home:
        return HomeBinding();
      case PageIdentifier.sadhanaReport:
        return SadhanaBinding();
      case PageIdentifier.sadhanaEntry:
        return SadhanaEntryBinding();
      default:
        return null;
    }
  }
}
