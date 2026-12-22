import 'package:bhavapp/modules/login/login_view.dart';
import 'package:bhavapp/modules/more/socialmedia/followUsOnSocialMedia.dart';
import 'package:bhavapp/modules/splash/splash_view.dart';
import 'package:bhavapp/modules/youtubeSample/pages/youtube_list_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../modules/dashboard/dashboard_view.dart';
import '../modules/home/home_view.dart';
import '../modules/login/verifyOtp_view.dart';
import '../modules/settings/settings_view.dart';
import '../modules/yatras/billpaymentHistory_view.dart';
import '../modules/yatras/contactUs_view.dart';
import '../modules/yatras/myRegistrations_view.dart';
import '../modules/yatras/registrationDetails_view.dart';
import '../modules/yatras/yatraDetails_view.dart';

enum PageIdentifier {
  initial,
  login,
  dashboard,
  home,
  settings,
  myRegistraions,
  yatraDetails,
  billPaymentHistory,
  contactUs,
  registraionDeatils,
  verifyotp,
  youtubepage,
  followsocialmedia;

  get name {
    switch (this) {
      case initial: return '/';
      case login: return '/login';
      case dashboard: return '/dashboard';
      case home: return '/home';
      case settings: return '/settings';
      case myRegistraions: return '/myRegistraions';
      case yatraDetails: return '/yatraDetails';
      case billPaymentHistory: return '/billPaymentHistory';
      case contactUs: return '/contactUs';
      case registraionDeatils: return '/registraionDeatils';
      case verifyotp: return '/verifyotp';
      case youtubepage: return '/youtubepage';
      case followsocialmedia: return '/followsocialmedia';
    }
  }

  static Widget getPage(PageIdentifier id) {
    switch (id) {
      case initial: return const SplashView();
      case login: return const LoginView();
      case dashboard: return const DashboardView();
      case home: return const HomeView();
      case settings: return SettingsView();
      case myRegistraions: return const MyRegistrationsView();
      case yatraDetails: return const YatraDetailsView();
      case billPaymentHistory: return BillPaymentPage();
      case contactUs: return const ContactView();
      case registraionDeatils: return RegistrationDetailsView();
      case verifyotp: return OtpVerificationView(Get.arguments as String);
      case youtubepage: return YouTubeListPage();
      case followsocialmedia: return const SocialMediaLinksPage();
    }
  }
}
