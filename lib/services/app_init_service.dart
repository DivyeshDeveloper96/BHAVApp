import 'package:bhavapp/core/network/network_client_manager.dart';
import 'package:bhavapp/core/services/connectivity_service.dart';
import 'package:bhavapp/flutter_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// App start-up work, kept out of `main.dart`.
class AppInitService {
  AppInitService._();
  static final AppInitService instance = AppInitService._();

  Future<void> initialize() async {
    await _initFirebase();
    await Get.putAsync(() => ConnectivityService().init(), permanent: true);
    NetworkClientManager.registerOfflineReplay();
  }

  /// Replays queued offline mutations when the device is back online.
  void startOfflineReplay(Future<int> Function() processQueue) {
    Get.find<ConnectivityService>().onBackOnline.listen((_) => processQueue());
  }

  Future<void> _initFirebase() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      // Firebase is optional for the core foundation. Do not block start-up.
      debugPrint('[AppInit] Firebase not initialised: $e');
    }
  }
}
