import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/helper/base_controller.dart';
import 'package:bhavapp/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum HomeTab { home, channel, media, yatra, care }

/// Home screen state: drawer, bottom navigation and navigation shortcuts.
/// Content is sample data until the Home API is available.
class HomeController extends BaseController {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final Rx<HomeTab> tab = HomeTab.home.obs;

  void openDrawer() => scaffoldKey.currentState?.openDrawer();
  void closeDrawer() => scaffoldKey.currentState?.closeDrawer();

  void selectTab(HomeTab t) {
    if (t == HomeTab.home) {
      tab.value = t;
      return;
    }
    if (t == HomeTab.care) {
      Get.toNamed(PageIdentifier.sadhanaReport.path);
      return;
    }
    _comingSoon();
  }

  void openProfile() => Get.toNamed(PageIdentifier.profile.path);

  void openFromDrawer(String route) {
    closeDrawer();
    if (route == PageIdentifier.sadhanaReport.path ||
        route == PageIdentifier.profile.path) {
      Get.toNamed(route);
    } else {
      _comingSoon();
    }
  }

  void comingSoon() => _comingSoon();

  void _comingSoon() =>
      AppToast.show('Coming soon', message: 'This section is being built.');
}
