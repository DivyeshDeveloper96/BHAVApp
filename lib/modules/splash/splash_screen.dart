import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_key.dart';
import 'package:bhavapp/core/sharedPreference/shared_pref_manager.dart';
import 'package:bhavapp/core/theme/app_colors.dart';
import 'package:bhavapp/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Placeholder splash. Routes to Home when a session exists, else to Login.
/// Replaced by the Stitch "Gradient Splash Screen" design.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    final loggedIn = await SharedPrefManager.instance.isLoggedIn();
    Get.offAllNamed(
      loggedIn ? PageIdentifier.home.path : PageIdentifier.login.path,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(child: Text('BHAVApp', style: AppTextStyles.headlineLarge)),
    );
  }
}
