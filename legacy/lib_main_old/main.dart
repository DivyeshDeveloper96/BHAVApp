import 'package:bhavapp/flutter_options.dart';
import 'package:bhavapp/routes/page_factory.dart';
import 'package:bhavapp/routes/page_identifier.dart';
import 'package:bhavapp/shared/AppConstants.dart';
import 'package:bhavapp/shared/env_config.dart';
import 'package:bhavapp/shared/shared_pref_manager.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/network/Base/Network Manager/NetworkUtilis.dart';
import 'core/themes/app_theme.dart';
import 'core/themes/theme_controller.dart';
import 'modules/home/home_controller.dart';
import 'modules/youtubeSample/controllers/youtube_controller.dart';
import 'modules/youtubeSample/services/youtube_api_service.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Core services
  await SharedPrefManager.instance.init();
  await Get.putAsync(() => ConnectivityService().init());
  await Get.putAsync(() => AuthState().init());

  // Controllers
  Get.put(ThemeController());
  Get.put(HomeController());
  Get.put(YouTubeController(YouTubeApiService(EnvConfig.youtubeApiKey)));

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: "Spiritual Base App",
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeController.themeMode.value,
        initialRoute: PageIdentifier.initial.name,
        getPages: PageFactory.getPages,
      ),
    );
  }
}
