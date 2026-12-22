import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/helper/base_controller.dart';
import 'package:bhavapp/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Home screen state. Content is sample data until the Home API is available.
class HomeController extends BaseController {
  final scaffoldKey = GlobalKey<ScaffoldState>();

  void openDrawer() => scaffoldKey.currentState?.openDrawer();

  void openProfile() => Get.offAllNamed(PageIdentifier.profile.path);

  void comingSoon() =>
      AppToast.show('Coming soon', message: 'This section is being built.');
}
