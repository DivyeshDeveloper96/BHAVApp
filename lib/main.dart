import 'package:bhavapp/core/di/app_binding.dart';
import 'package:bhavapp/core/navigation/page_factory.dart';
import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/core/network/offline_mutation_queue.dart';
import 'package:bhavapp/core/theme/app_theme.dart';
import 'package:bhavapp/services/app_init_service.dart';
import 'package:bhavapp/services/session_service.dart';
import 'package:bhavapp/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppInitService.instance.initialize();
  AppInitService.instance.startOfflineReplay(
    OfflineMutationQueue().processQueue,
  );
  SessionService.instance.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstants.current.appName,
      initialBinding: AppBinding(),
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      initialRoute: PageIdentifier.initial.path,
      getPages: PageFactory.getPages,
    );
  }
}
