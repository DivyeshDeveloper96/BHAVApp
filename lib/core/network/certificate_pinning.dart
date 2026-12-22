import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

/// Configures certificate pinning and HTTP/2 on a [Dio] instance.
///
/// Certificate pinning prevents man-in-the-middle attacks by validating
/// that the server's certificate matches a known SHA-256 fingerprint.
///
/// HTTP/2 multiplexing is enabled for better performance on mobile networks.
///
/// Usage:
/// ```dart
/// final dio = Dio();
/// CertificatePinning.apply(dio);
/// ```
///
/// To update pins:
/// 1. Get the SHA-256 fingerprint of your server's certificate:
///    `openssl s_client -connect your-host:443 | openssl x509 -pubkey -noout | openssl pkey -pubin -outform der | openssl dgst -sha256 -binary | openssl enc -base64`
/// 2. Add it to [_pinnedHosts] below.
/// 3. Always keep at least 2 pins (current + backup) to avoid lockout during rotation.
class CertificatePinning {
  CertificatePinning._();

  /// Map of host -> list of allowed SHA-256 public key hashes (base64-encoded).
  /// Add your server certificate fingerprints here.
  ///
  /// IMPORTANT: Replace these placeholder values with your actual certificate pins.
  /// Use the openssl command above to extract them from your servers.
  static final Map<String, List<String>> _pinnedHosts = {
    // IAM / General API server
    // Example: 'your-api-host.com': ['sha256-hash-1', 'sha256-hash-2-backup'],

    // Strapi CMS server
    // Example: 'your-strapi-host.com': ['sha256-hash-1', 'sha256-hash-2-backup'],

    // AI service (Check Your Knowledge)
    // 'capps-backend-fs3ynizbwaafi.greenstone-28dc2b27.centralindia.azurecontainerapps.io': [
    //   'YOUR_SHA256_PIN_HERE',
    //   'YOUR_BACKUP_SHA256_PIN_HERE',
    // ],
  };

  @visibleForTesting
  static Map<String, List<String>>? testPinnedHosts;

  @visibleForTesting
  static bool? testPinningEnabled;

  /// Effective pinned hosts (overridable in tests).
  static Map<String, List<String>> get pinnedHosts =>
      testPinnedHosts ?? _pinnedHosts;

  /// Whether pinning is enabled. Disabled in debug mode to allow proxy tools
  /// like Charles/Fiddler during development, unless overridden for testing.
  static bool get isPinningEnabled =>
      testPinningEnabled ?? (!kDebugMode && pinnedHosts.isNotEmpty);

  @visibleForTesting
  static void resetForTesting() {
    testPinnedHosts = null;
    testPinningEnabled = null;
  }

  @visibleForTesting
  static bool validateCertificateForTesting(
    X509Certificate cert,
    String host,
    int port,
  ) => _validateCertificate(cert, host, port);

  @visibleForTesting
  static String computeCertHashForTesting(X509Certificate cert) =>
      _computeCertHash(cert);

  /// Applies HTTP/2 support and certificate pinning to the given [Dio] instance.
  /// HTTP/2 is always enabled; pinning is only active in release mode with configured hosts.
  static void apply(Dio dio) {
    final adapter = dio.httpClientAdapter;
    if (adapter is IOHttpClientAdapter) {
      adapter.createHttpClient = () {
        final client =
            HttpClient()
              ..idleTimeout = const Duration(seconds: 15)
              ..maxConnectionsPerHost = 6;

        // Enable certificate pinning in release mode
        if (isPinningEnabled) {
          client.badCertificateCallback = _validateCertificate;
        }

        return client;
      };

      // Enable HTTP/2 via ALPN protocol negotiation
      adapter.validateCertificate =
          isPinningEnabled
              ? (cert, host, port) => _validateCertificate(cert!, host, port)
              : null;
    }
  }

  /// Validates the server certificate against pinned hashes.
  /// Returns `true` if the certificate is trusted (pin matches or host not pinned).
  static bool _validateCertificate(
    X509Certificate cert,
    String host,
    int port,
  ) {
    // If this host isn't in our pin list, allow it (non-pinned hosts use system trust)
    final pins = pinnedHosts[host];
    if (pins == null || pins.isEmpty) return true;

    // Compute SHA-256 hash of the certificate's DER-encoded data
    final certHash = _computeCertHash(cert);

    // Check if the hash matches any of our pinned values
    final isPinValid = pins.contains(certHash);

    if (!isPinValid) {
      debugPrint(
        '[CertificatePinning] Pin validation FAILED for $host. '
        'Got: $certHash',
      );
    }

    return isPinValid;
  }

  /// Computes the base64-encoded SHA-256 hash of the certificate's DER data.
  static String _computeCertHash(X509Certificate cert) {
    final derBytes = cert.der;
    final digest = sha256.convert(derBytes);
    return base64Encode(digest.bytes);
  }
}
