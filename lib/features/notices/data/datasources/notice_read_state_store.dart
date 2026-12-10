import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local, persistent memory of read flags (`noticeId -> isRead`), so read
/// state survives an app restart even though the mock server forgets.
abstract interface class NoticeReadStateStore {
  /// Every saved flag. Synchronous: the store is loaded at startup.
  Map<String, bool> readFlags();

  /// Merges [changes] into the saved flags.
  Future<void> saveFlags(Map<String, bool> changes);
}

/// [NoticeReadStateStore] backed by SharedPreferences, saved as one JSON map.
class SharedPrefsNoticeReadStateStore implements NoticeReadStateStore {
  const SharedPrefsNoticeReadStateStore(this._prefs);

  /// Versioned key: a future format change can migrate instead of misreading.
  @visibleForTesting
  static const storageKey = 'notices.read_flags.v1';

  final SharedPreferences _prefs;

  @override
  Map<String, bool> readFlags() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((id, value) => MapEntry(id, value == true));
    } on FormatException catch (error) {
      // Corrupted storage must never break the board: start clean.
      debugPrint('Ignoring unreadable read flags: $error');
      return {};
    } on TypeError catch (error) {
      debugPrint('Ignoring unreadable read flags: $error');
      return {};
    }
  }

  @override
  Future<void> saveFlags(Map<String, bool> changes) async {
    final merged = readFlags()..addAll(changes);
    await _prefs.setString(storageKey, jsonEncode(merged));
  }
}
