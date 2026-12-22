import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

/// Reactive connectivity state. Replaces Diksha's `SyncService.isOffline`.
/// Register at startup: `await Get.putAsync(() => ConnectivityService().init())`.
class ConnectivityService extends GetxService {
  final Connectivity _connectivity = Connectivity();
  final RxBool isOffline = false.obs;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  /// Fires whenever the device goes from offline to online.
  final StreamController<void> _backOnline = StreamController<void>.broadcast();
  Stream<void> get onBackOnline => _backOnline.stream;

  Future<ConnectivityService> init() async {
    final initial = await _connectivity.checkConnectivity();
    isOffline.value = initial.contains(ConnectivityResult.none);
    _sub = _connectivity.onConnectivityChanged.listen((results) {
      final offline = results.contains(ConnectivityResult.none);
      final wasOffline = isOffline.value;
      isOffline.value = offline;
      if (wasOffline && !offline) _backOnline.add(null);
    });
    return this;
  }

  @override
  void onClose() {
    _sub?.cancel();
    _backOnline.close();
    super.onClose();
  }
}
