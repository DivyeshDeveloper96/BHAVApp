import 'package:flutter/foundation.dart';

import 'package:bhavapp/core/app_flavor.dart';

class Logs {
  const Logs._();

  static void print(String message) {
    if (!AppConfig.isDev) {
      return;
    }

    debugPrint('[DEV LOG] $message');
  }
}
