import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:bhavapp/core/network/api_request.dart';
import 'package:bhavapp/core/security/secure_storage.dart';
import 'api_input.dart';

/// Represents a queued mutation request that failed due to offline state.
class QueuedMutation {
  final String id;
  final String apiInputName;
  final String? modelJson;
  final String? jwtToken;
  final String? pathParam;
  final DateTime createdAt;
  int retryCount;

  QueuedMutation({
    required this.id,
    required this.apiInputName,
    this.modelJson,
    this.jwtToken,
    this.pathParam,
    required this.createdAt,
    this.retryCount = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'apiInputName': apiInputName,
    'modelJson': modelJson,
    'jwtToken': jwtToken,
    'pathParam': pathParam,
    'createdAt': createdAt.toIso8601String(),
    'retryCount': retryCount,
  };

  factory QueuedMutation.fromJson(Map<String, dynamic> json) => QueuedMutation(
    id: json['id'] as String,
    apiInputName: json['apiInputName'] as String,
    modelJson: json['modelJson'] as String?,
    jwtToken: json['jwtToken'] as String?,
    pathParam: json['pathParam'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    retryCount: json['retryCount'] as int? ?? 0,
  );
}

/// Persists failed mutation requests and replays them when connectivity returns.
///
/// Usage:
/// - Call [enqueue] when a mutation fails due to offline state.
/// - Call [processQueue] when connectivity is restored (e.g., from SyncService).
/// - Call [clear] on logout to discard stale queued mutations.
///
/// Mutations are stored in [SecureStorage] as JSON — the payload includes
/// bearer tokens and PII inside request bodies, so it must be encrypted at
/// rest.
class OfflineMutationQueue {
  static final OfflineMutationQueue _instance = OfflineMutationQueue._();
  factory OfflineMutationQueue() => _instance;
  OfflineMutationQueue._();

  static const String _storageKey = SecureStorage.kOfflineMutationQueue;
  static const int maxRetries = 3;
  static const int maxQueueSize = 50;

  /// In-memory queue (loaded from disk on first access).
  List<QueuedMutation>? _queue;
  bool _isProcessing = false;

  /// Callback to execute a queued mutation. Set this from the network layer.
  /// Returns `true` if the request succeeded, `false` if it failed.
  Future<bool> Function(QueuedMutation mutation)? onReplay;

  /// Resets all in-memory state (queue, processing flag, replay handler).
  /// Test-only; the singleton otherwise persists across the whole app session.
  @visibleForTesting
  void resetForTesting() {
    _queue = null;
    _isProcessing = false;
    onReplay = null;
  }

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Enqueues a failed mutation for later replay.
  Future<void> enqueue({
    required ApiInput apiInput,
    BaseRequestModel? model,
    String? jwtToken,
    String? pathParam,
  }) async {
    final queue = await _loadQueue();

    // Don't exceed max queue size
    if (queue.length >= maxQueueSize) {
      debugPrint('[OfflineMutationQueue] Queue full, dropping oldest entry.');
      queue.removeAt(0);
    }

    final mutation = QueuedMutation(
      id: '${DateTime.now().millisecondsSinceEpoch}_${apiInput.name}',
      apiInputName: apiInput.name,
      modelJson: model != null ? jsonEncode(model.toCleanMap()) : null,
      jwtToken: jwtToken,
      pathParam: pathParam,
      createdAt: DateTime.now(),
    );

    queue.add(mutation);
    await _persist(queue);
    debugPrint(
      '[OfflineMutationQueue] Enqueued: ${apiInput.name} (${queue.length} pending)',
    );
  }

  /// Processes all queued mutations. Call this when connectivity is restored.
  /// Returns the number of successfully replayed mutations.
  Future<int> processQueue() async {
    if (_isProcessing) return 0;
    if (onReplay == null) {
      debugPrint('[OfflineMutationQueue] No replay handler set, skipping.');
      return 0;
    }

    _isProcessing = true;
    int successCount = 0;

    try {
      final queue = await _loadQueue();
      final toRemove = <String>[];

      for (final mutation in queue) {
        // Skip expired mutations (older than 24 hours)
        if (DateTime.now().difference(mutation.createdAt).inHours > 24) {
          toRemove.add(mutation.id);
          debugPrint(
            '[OfflineMutationQueue] Expired: ${mutation.apiInputName}',
          );
          continue;
        }

        // Skip mutations that have exceeded max retries
        if (mutation.retryCount >= maxRetries) {
          toRemove.add(mutation.id);
          debugPrint(
            '[OfflineMutationQueue] Max retries exceeded: ${mutation.apiInputName}',
          );
          continue;
        }

        mutation.retryCount++;
        final success = await onReplay!(mutation);

        if (success) {
          toRemove.add(mutation.id);
          successCount++;
          debugPrint(
            '[OfflineMutationQueue] Replayed: ${mutation.apiInputName}',
          );
        } else {
          debugPrint(
            '[OfflineMutationQueue] Retry failed: ${mutation.apiInputName} (attempt ${mutation.retryCount})',
          );
        }
      }

      // Remove completed/expired/max-retried mutations
      queue.removeWhere((m) => toRemove.contains(m.id));
      await _persist(queue);
    } finally {
      _isProcessing = false;
    }

    return successCount;
  }

  /// Returns the current number of queued mutations.
  Future<int> get pendingCount async {
    final queue = await _loadQueue();
    return queue.length;
  }

  /// Clears all queued mutations (e.g., on logout).
  Future<void> clear() async {
    _queue = [];
    await SecureStorage.instance.delete(_storageKey);
  }

  /// Whether there are mutations waiting to be processed.
  Future<bool> get hasPending async => (await pendingCount) > 0;

  // ---------------------------------------------------------------------------
  // Persistence
  // ---------------------------------------------------------------------------

  Future<List<QueuedMutation>> _loadQueue() async {
    if (_queue != null) return _queue!;

    final raw = await SecureStorage.instance.read(_storageKey);
    if (raw == null || raw.isEmpty) {
      _queue = [];
      return _queue!;
    }

    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _queue =
          list
              .map((e) => QueuedMutation.fromJson(e as Map<String, dynamic>))
              .toList();
    } catch (e) {
      debugPrint('[OfflineMutationQueue] Failed to parse stored queue: $e');
      _queue = [];
    }

    return _queue!;
  }

  Future<void> _persist(List<QueuedMutation> queue) async {
    _queue = queue;
    final json = jsonEncode(queue.map((m) => m.toJson()).toList());
    await SecureStorage.instance.write(_storageKey, json);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Resolves an [ApiInput] from its enum name. Returns `null` if not found.
  static ApiInput? resolveApiInput(String name) {
    try {
      return ApiInput.values.firstWhere((e) => e.name == name);
    } catch (_) {
      return null;
    }
  }
}
