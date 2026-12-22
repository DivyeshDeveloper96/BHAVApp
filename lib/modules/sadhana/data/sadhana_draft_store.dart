import 'dart:convert';

import 'package:bhavapp/core/security/secure_storage.dart';
import 'package:bhavapp/modules/sadhana/model/sadhana_entry.dart';
import 'package:flutter/foundation.dart';

/// Keeps one unfinished weekly report on the device, in encrypted storage.
///
/// Only one draft exists at a time. Saving for another week replaces it.
class SadhanaDraftStore {
  const SadhanaDraftStore._();

  static Future<void> save(StoredDraft draft) => SecureStorage.instance.write(
    SecureStorage.kSadhanaDraft,
    jsonEncode(draft.toJson()),
  );

  /// The saved draft, or null when there is none or it cannot be read.
  static Future<StoredDraft?> load() async {
    final raw = await SecureStorage.instance.read(SecureStorage.kSadhanaDraft);
    if (raw == null || raw.isEmpty) return null;
    try {
      return StoredDraft.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (e) {
      debugPrint('[SadhanaDraftStore] Discarding unreadable draft: $e');
      await clear();
      return null;
    }
  }

  static Future<void> clear() =>
      SecureStorage.instance.delete(SecureStorage.kSadhanaDraft);
}
