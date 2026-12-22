import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

/// Connectivity service — listens to network changes reactively.
/// Register at app startup: Get.putAsync(() => ConnectivityService().init())
class ConnectivityService extends GetxService {
  final _connectivity = Connectivity();
  final isConnected = true.obs;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  Future<ConnectivityService> init() async {
    final results = await _connectivity.checkConnectivity();
    isConnected.value = !results.contains(ConnectivityResult.none);
    _sub = _connectivity.onConnectivityChanged.listen((results) {
      isConnected.value = !results.contains(ConnectivityResult.none);
    });
    return this;
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
