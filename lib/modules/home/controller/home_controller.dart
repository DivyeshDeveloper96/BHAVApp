import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/helper/base_controller.dart';
import 'package:bhavapp/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum HomeTab { home, sadhana, profile }

/// Home screen state: drawer, bottom navigation and navigation shortcuts.
/// Content is sample data until the Home API is available.
class HomeController extends BaseController {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final Rx<HomeTab> tab = HomeTab.home.obs;

  void openDrawer() => scaffoldKey.currentState?.openDrawer();
  void closeDrawer() => scaffoldKey.currentState?.closeDrawer();

  /// Home stays on this screen. Sadhana and Profile open their own screens.
  Future<void> selectTab(HomeTab t) async {
    switch (t) {
      case HomeTab.home:
        tab.value = HomeTab.home;
      case HomeTab.sadhana:
        await Get.toNamed(PageIdentifier.sadhanaReport.path);
      case HomeTab.profile:
        await Get.toNamed(PageIdentifier.profile.path);
    }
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
