import 'dart:convert';
import 'dart:developer' as dev;

import 'package:flutter/foundation.dart';

/// Logs all API request/response JSON to the debug console.
///
/// Only active in debug mode ([kDebugMode]). Uses `dart:developer` log
/// for full-length output (debugPrint truncates at 1024 chars).
class NetworkLogger {
  const NetworkLogger._();

  static void logRequest(
    String method,
    String url, {
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? headers,
  }) {
    if (!kDebugMode) return;

    final buffer =
        StringBuffer()
          ..writeln('┌──────────────────────────────────────────')
          ..writeln('│ ➡️  REQUEST: $method $url');

    if (queryParams != null && queryParams.isNotEmpty) {
      buffer.writeln('│ 📎 Query: ${_prettyEncode(redact(queryParams))}');
    }

    if (headers != null && headers.isNotEmpty) {
      buffer.writeln('│ 🔑 Headers: ${_prettyEncode(redact(headers))}');
    }

    if (body != null) {
      buffer.writeln('│ 📦 Body:');
      buffer.writeln(_indent(_formatValue(body)));
    }

    buffer.writeln('└──────────────────────────────────────────');
    _log(buffer.toString(), name: 'HTTP-REQ');
  }

  static void logResponse(int statusCode, String url, {dynamic responseBody}) {
    if (!kDebugMode) return;

    final isSuccess = statusCode >= 200 && statusCode < 300;
    final icon = isSuccess ? '✅' : '⚠️';

    final buffer =
        StringBuffer()
          ..writeln('┌──────────────────────────────────────────')
          ..writeln('│ $icon RESPONSE: $statusCode from $url');

    if (responseBody != null) {
      buffer.writeln('│ 📨 Body:');
      buffer.writeln(_indent(_formatValue(responseBody)));
    }

    buffer.writeln('└──────────────────────────────────────────');
    _log(buffer.toString(), name: 'HTTP-RES');
  }

  static void logError(String error, String url, {dynamic errorBody}) {
    if (!kDebugMode) return;

    final buffer =
        StringBuffer()
          ..writeln('┌──────────────────────────────────────────')
          ..writeln('│ ❌ ERROR: $error')
          ..writeln('│ 🔗 URL: $url');

    if (errorBody != null) {
      buffer.writeln('│ 📨 Error Body:');
      buffer.writeln(_indent(_formatValue(errorBody)));
    }

    buffer.writeln('└──────────────────────────────────────────');
    _log(buffer.toString(), name: 'HTTP-ERR');
  }

  // ── Helpers ────────────────────────────────────────────────────────────

  /// Keys whose values must never reach the log (tokens, OTP, phone, passwords).
  static const _sensitiveKeys = {
    'authorization',
    'cookie',
    'set-cookie',
    'token',
    'otp',
    'password',
    'phone',
    'mobile',
    'access_token',
    'accesstoken',
    'refresh_token',
    'refreshtoken',
    'id_token',
    'idtoken',
    'jwt',
  };

  /// Returns a deep copy of [value] with sensitive values replaced by `***`.
  @visibleForTesting
  static dynamic redact(dynamic value) {
    if (value is Map) {
      return value.map(
        (k, v) => MapEntry(
          k,
          _sensitiveKeys.contains(k.toString().toLowerCase())
              ? '***'
              : redact(v),
        ),
      );
    }
    if (value is List) return value.map(redact).toList();
    return value;
  }

  /// Formats any value as pretty-printed JSON if possible.
  static String _formatValue(dynamic value) {
    if (value == null) return 'null';

    // If already a Map/List, encode directly
    if (value is Map || value is List) {
      return _prettyEncode(redact(value));
    }

    // Try to decode string as JSON
    try {
      final decoded = json.decode(value.toString());
      if (decoded is Map || decoded is List) {
        return _prettyEncode(redact(decoded));
      }
    } catch (_) {}

    return value.toString();
  }

  static String _prettyEncode(dynamic value) {
    return const JsonEncoder.withIndent('  ').convert(value);
  }

  /// Indents each line with │ for visual alignment in the log box.
  static String _indent(String text) {
    return text.split('\n').map((line) => '│   $line').join('\n');
  }

  /// Uses dart:developer log for full-length output (no truncation).
  static void _log(String message, {String name = 'HTTP'}) {
    dev.log(message, name: name);
  }
}
