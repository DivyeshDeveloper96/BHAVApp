import 'dart:async';

import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/core/network/session_expired_notifier.dart';
import 'package:get/get.dart';

/// Sends the user to the login screen when the session expires
/// (token refresh failed, forced logout).
class SessionService {
  SessionService._();
  static final SessionService instance = SessionService._();

  StreamSubscription<void>? _sub;

  void initialize() {
    _sub ??= SessionExpiredNotifier().onSessionExpired.listen((_) {
      Get.offAllNamed(PageIdentifier.login.path);
    });
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
