import 'dart:collection';
import 'dart:convert';

/// Cache groups for targeted invalidation.
/// Each API endpoint belongs to a group; mutations only invalidate their own group.
enum CacheGroup { auth, profile, home, sadhana, general }

/// In-memory response cache with TTL, group-based invalidation, and LRU eviction.
class ResponseCache {
  static final ResponseCache _instance = ResponseCache._();
  factory ResponseCache() => _instance;
  ResponseCache._();

  /// Maximum number of cache entries before LRU eviction kicks in.
  static const int maxEntries = 100;

  /// Default TTL: 1 minute
  static const Duration defaultTtl = Duration(minutes: 1);

  /// Ordered map for LRU tracking (most recently accessed entries are last).
  final LinkedHashMap<String, _CacheEntry> _cache = LinkedHashMap();

  /// Maps each cache key to its group for targeted invalidation.
  final Map<String, CacheGroup> _keyGroupMap = {};

  /// Get cached response if available and not expired.
  /// Moves the entry to the end (most recently used) on access.
  Map<String, dynamic>? get(String key) {
    final entry = _cache[key];
    if (entry == null) return null;
    if (DateTime.now().isAfter(entry.expiresAt)) {
      _cache.remove(key);
      _keyGroupMap.remove(key);
      return null;
    }
    // Move to end for LRU tracking
    _cache.remove(key);
    _cache[key] = entry;
    return entry.data;
  }

  /// Store response in cache with an optional TTL and group.
  void put(
    String key,
    Map<String, dynamic> data, {
    Duration? ttl,
    CacheGroup group = CacheGroup.general,
  }) {
    // Evict LRU entries if we're at capacity
    while (_cache.length >= maxEntries) {
      final oldestKey = _cache.keys.first;
      _cache.remove(oldestKey);
      _keyGroupMap.remove(oldestKey);
    }

    _cache[key] = _CacheEntry(
      data: data,
      expiresAt: DateTime.now().add(ttl ?? defaultTtl),
    );
    _keyGroupMap[key] = group;
  }

  /// Build a cache key from URL and query params.
  static String buildKey(String url, Map<String, dynamic>? query) {
    final queryStr = query != null ? jsonEncode(query) : '';
    return '$url|$queryStr';
  }

  /// Clear all cached entries.
  void clear() {
    _cache.clear();
    _keyGroupMap.clear();
  }

  /// Invalidate all entries belonging to a specific group.
  void invalidateGroup(CacheGroup group) {
    final keysToRemove =
        _keyGroupMap.entries
            .where((e) => e.value == group)
            .map((e) => e.key)
            .toList();
    for (final key in keysToRemove) {
      _cache.remove(key);
      _keyGroupMap.remove(key);
    }
  }

  /// Invalidate entries belonging to multiple groups.
  void invalidateGroups(List<CacheGroup> groups) {
    for (final group in groups) {
      invalidateGroup(group);
    }
  }

  /// Clear a specific entry by key.
  void invalidate(String key) {
    _cache.remove(key);
    _keyGroupMap.remove(key);
  }

  /// Current number of entries (useful for debugging/tests).
  int get length => _cache.length;
}

class _CacheEntry {
  final Map<String, dynamic> data;
  final DateTime expiresAt;

  _CacheEntry({required this.data, required this.expiresAt});
}
