import 'package:bhavapp/core/network/api_input.dart';
import 'package:flutter/foundation.dart';

/// Lets screens be reviewed before their API exists.
///
/// In debug builds only, when an endpoint is not configured yet, a screen may
/// continue as if the call succeeded. In release builds this is always false,
/// so a missing configuration can never skip real authentication.
class DesignPreview {
  const DesignPreview._();

  static bool canBypass(ApiInput input) => kDebugMode && !input.isConfigured;
}
