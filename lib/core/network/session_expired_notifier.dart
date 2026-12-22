import 'dart:async';

/// Decouples session expiry handling from the network layer.
/// The network layer calls [notifySessionExpired] when a token refresh fails.
/// The app layer (e.g., main.dart or a root controller) listens to [onSessionExpired]
/// and performs navigation/cleanup.
class SessionExpiredNotifier {
  static final SessionExpiredNotifier _instance = SessionExpiredNotifier._();
  factory SessionExpiredNotifier() => _instance;
  SessionExpiredNotifier._();

  final StreamController<void> _controller = StreamController<void>.broadcast();

  /// Stream that emits when the session has expired and user must be logged out.
  Stream<void> get onSessionExpired => _controller.stream;

  /// Called by the network layer when token refresh fails.
  void notifySessionExpired() {
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}
