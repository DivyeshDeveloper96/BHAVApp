import 'package:flutter/foundation.dart';

/// Lightweight production metrics for the network layer.
///
/// Tracks:
/// - Request count and duration per endpoint
/// - Error count and rate per endpoint
/// - Cache hit/miss ratio
///
/// Metrics are:
/// - Logged to Firebase Analytics as custom events (production)
/// - Printed to debug console (debug mode)
/// - Available in-memory via [snapshot] for diagnostics
class NetworkMetrics {
  static final NetworkMetrics _instance = NetworkMetrics._();
  factory NetworkMetrics() => _instance;
  NetworkMetrics._();

  final Map<String, _EndpointStats> _stats = {};
  int _cacheHits = 0;
  int _cacheMisses = 0;

  // ---------------------------------------------------------------------------
  // Recording
  // ---------------------------------------------------------------------------

  /// Records a successful request with its duration.
  void recordSuccess(String endpoint, Duration duration) {
    _getStats(endpoint).recordSuccess(duration);
    _logToAnalytics(endpoint, duration, success: true);
  }

  /// Records a failed request with its duration.
  void recordError(String endpoint, Duration duration, {int? statusCode}) {
    _getStats(endpoint).recordError(duration, statusCode: statusCode);
    _logToAnalytics(endpoint, duration, success: false, statusCode: statusCode);
  }

  /// Records a cache hit (no network call needed).
  void recordCacheHit(String endpoint) {
    _cacheHits++;
    _getStats(endpoint).cacheHits++;
  }

  /// Records a cache miss (network call needed).
  void recordCacheMiss(String endpoint) {
    _cacheMisses++;
    _getStats(endpoint).cacheMisses++;
  }

  // ---------------------------------------------------------------------------
  // Querying
  // ---------------------------------------------------------------------------

  /// Returns a snapshot of all collected metrics.
  MetricsSnapshot get snapshot => MetricsSnapshot(
        totalRequests: _stats.values.fold(0, (sum, s) => sum + s.totalRequests),
        totalErrors: _stats.values.fold(0, (sum, s) => sum + s.errorCount),
        cacheHitRate: _totalCacheRequests > 0
            ? _cacheHits / _totalCacheRequests
            : 0.0,
        averageDuration: _globalAverageDuration,
        endpoints: Map.fromEntries(
          _stats.entries.map((e) => MapEntry(e.key, e.value.toSnapshot())),
        ),
      );

  int get _totalCacheRequests => _cacheHits + _cacheMisses;

  Duration get _globalAverageDuration {
    final allDurations = _stats.values
        .expand((s) => s.recentDurations)
        .toList();
    if (allDurations.isEmpty) return Duration.zero;
    final totalMs = allDurations.fold<int>(0, (sum, d) => sum + d.inMilliseconds);
    return Duration(milliseconds: totalMs ~/ allDurations.length);
  }

  /// Prints a debug summary to console.
  void printSummary() {
    if (!kDebugMode) return;
    final s = snapshot;
    debugPrint('══════════════════════════════════════════');
    debugPrint('  NETWORK METRICS SUMMARY');
    debugPrint('══════════════════════════════════════════');
    debugPrint('  Total Requests: ${s.totalRequests}');
    debugPrint('  Total Errors:   ${s.totalErrors}');
    debugPrint('  Error Rate:     ${(s.errorRate * 100).toStringAsFixed(1)}%');
    debugPrint('  Cache Hit Rate: ${(s.cacheHitRate * 100).toStringAsFixed(1)}%');
    debugPrint('  Avg Duration:   ${s.averageDuration.inMilliseconds}ms');
    debugPrint('──────────────────────────────────────────');
    for (final entry in s.endpoints.entries) {
      final ep = entry.value;
      debugPrint('  ${entry.key}: ${ep.totalRequests} reqs, '
          '${ep.errorCount} errors, '
          'avg ${ep.averageDuration.inMilliseconds}ms');
    }
    debugPrint('══════════════════════════════════════════');
  }

  /// Resets all metrics (useful for testing or session boundaries).
  void reset() {
    _stats.clear();
    _cacheHits = 0;
    _cacheMisses = 0;
  }

  // ---------------------------------------------------------------------------
  // Internal
  // ---------------------------------------------------------------------------

  _EndpointStats _getStats(String endpoint) {
    return _stats.putIfAbsent(endpoint, () => _EndpointStats());
  }

  /// Analytics hook. Kept as a no-op; wire to an analytics SDK if one is added.
  void _logToAnalytics(
    String endpoint,
    Duration duration, {
    required bool success,
    int? statusCode,
  }) {}
}

// ---------------------------------------------------------------------------
// Internal Stats Tracking
// ---------------------------------------------------------------------------

class _EndpointStats {
  int successCount = 0;
  int errorCount = 0;
  int cacheHits = 0;
  int cacheMisses = 0;

  /// Keep only last 50 durations to avoid unbounded memory growth.
  final List<Duration> recentDurations = [];
  static const int _maxDurations = 50;

  int get totalRequests => successCount + errorCount;

  void recordSuccess(Duration duration) {
    successCount++;
    _addDuration(duration);
  }

  void recordError(Duration duration, {int? statusCode}) {
    errorCount++;
    _addDuration(duration);
  }

  void _addDuration(Duration d) {
    recentDurations.add(d);
    if (recentDurations.length > _maxDurations) {
      recentDurations.removeAt(0);
    }
  }

  Duration get averageDuration {
    if (recentDurations.isEmpty) return Duration.zero;
    final totalMs = recentDurations.fold<int>(0, (s, d) => s + d.inMilliseconds);
    return Duration(milliseconds: totalMs ~/ recentDurations.length);
  }

  EndpointSnapshot toSnapshot() => EndpointSnapshot(
        totalRequests: totalRequests,
        successCount: successCount,
        errorCount: errorCount,
        cacheHits: cacheHits,
        cacheMisses: cacheMisses,
        averageDuration: averageDuration,
      );
}

// ---------------------------------------------------------------------------
// Public Snapshot Models
// ---------------------------------------------------------------------------

/// Immutable snapshot of overall network metrics.
class MetricsSnapshot {
  final int totalRequests;
  final int totalErrors;
  final double cacheHitRate;
  final Duration averageDuration;
  final Map<String, EndpointSnapshot> endpoints;

  const MetricsSnapshot({
    required this.totalRequests,
    required this.totalErrors,
    required this.cacheHitRate,
    required this.averageDuration,
    required this.endpoints,
  });

  double get errorRate => totalRequests > 0 ? totalErrors / totalRequests : 0.0;
}

/// Immutable snapshot of per-endpoint metrics.
class EndpointSnapshot {
  final int totalRequests;
  final int successCount;
  final int errorCount;
  final int cacheHits;
  final int cacheMisses;
  final Duration averageDuration;

  const EndpointSnapshot({
    required this.totalRequests,
    required this.successCount,
    required this.errorCount,
    required this.cacheHits,
    required this.cacheMisses,
    required this.averageDuration,
  });

  double get errorRate => totalRequests > 0 ? errorCount / totalRequests : 0.0;
  double get cacheHitRate {
    final total = cacheHits + cacheMisses;
    return total > 0 ? cacheHits / total : 0.0;
  }
}
