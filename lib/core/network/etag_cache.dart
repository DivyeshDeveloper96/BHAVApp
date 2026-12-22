import 'dart:collection';

/// Stores ETag values per URL for conditional requests (If-None-Match).
///
/// When the server responds with an `ETag` header, we store it.
/// On subsequent requests to the same URL, we send `If-None-Match: <etag>`.
/// If the server responds with 304 Not Modified, the cached data is still valid.
///
/// This reduces bandwidth by avoiding re-downloading unchanged data.
class ETagCache {
  static final ETagCache _instance = ETagCache._();
  factory ETagCache() => _instance;
  ETagCache._();

  /// Max number of stored ETags to prevent unbounded growth.
  static const int maxEntries = 200;

  /// Maps URL (cache key) → ETag value.
  final LinkedHashMap<String, String> _etags = LinkedHashMap();

  /// Maps URL (cache key) → last successful response body.
  /// Used to return cached data when server responds with 304.
  final LinkedHashMap<String, Map<String, dynamic>> _bodies = LinkedHashMap();

  /// Gets the stored ETag for a given URL/key, or `null` if not cached.
  String? getETag(String key) => _etags[key];

  /// Gets the stored response body for a given URL/key.
  Map<String, dynamic>? getBody(String key) => _bodies[key];

  /// Stores an ETag and its associated response body.
  void put(String key, String etag, Map<String, dynamic> body) {
    // LRU eviction
    while (_etags.length >= maxEntries) {
      final oldest = _etags.keys.first;
      _etags.remove(oldest);
      _bodies.remove(oldest);
    }

    _etags[key] = etag;
    _bodies[key] = body;
  }

  /// Removes a specific entry.
  void invalidate(String key) {
    _etags.remove(key);
    _bodies.remove(key);
  }

  /// Clears all stored ETags and bodies.
  void clear() {
    _etags.clear();
    _bodies.clear();
  }

  /// Current number of stored ETags.
  int get length => _etags.length;
}
