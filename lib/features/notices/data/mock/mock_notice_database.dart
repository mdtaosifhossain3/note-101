import 'dart:convert';

import '../../../../core/time/clock.dart';

/// The mock server's in-memory "database".
///
/// * Seeded once from the bundled JSON (lazily, on first request).
/// * Read flags change in memory, so after a successful save the next
///   `GET /notices` returns the new state (brief: "Keep the Read State").
/// * Timestamps are rebased: the seed is written relative to its
///   `server_time` anchor, and every notice is shifted so that anchor equals
///   "now". The board therefore always shows "2 h ago", "Yesterday"... no
///   matter when the app is run.
///
/// Works with raw JSON maps on purpose: it plays the role of a server, which
/// knows nothing about the app's DTOs.
class MockNoticeDatabase {
  MockNoticeDatabase({
    required Future<String> Function() loadSeed,
    required Clock clock,
  }) : _loadSeed = loadSeed,
       _clock = clock;

  final Future<String> Function() _loadSeed;
  final Clock _clock;

  /// Notices by id. Insertion order is irrelevant; lists are sorted on read.
  final Map<String, Map<String, dynamic>> _rows = {};
  Future<void>? _seeding;

  /// Current server time, sent as `server_time` in list responses.
  Future<DateTime> serverTime() async => _clock().toUtc();

  /// Every notice (or only unread ones), newest first.
  Future<List<Map<String, dynamic>>> listNotices({
    bool unreadOnly = false,
  }) async {
    await _ensureSeeded();
    final rows =
        _rows.values
            .where((row) => !unreadOnly || row['is_read'] == false)
            .map(Map<String, dynamic>.of)
            .toList()
          ..sort(
            (a, b) => (b['published_at'] as String).compareTo(
              a['published_at'] as String,
            ),
          );
    return rows;
  }

  /// Sets one notice's read flag. Returns `false` when the id is unknown.
  Future<bool> setReadState(String id, {required bool isRead}) async {
    await _ensureSeeded();
    final row = _rows[id];
    if (row == null) return false;
    row['is_read'] = isRead;
    return true;
  }

  /// Marks every notice as read and returns how many actually changed.
  Future<int> markAllRead() async {
    await _ensureSeeded();
    var updated = 0;
    for (final row in _rows.values) {
      if (row['is_read'] == false) {
        row['is_read'] = true;
        updated++;
      }
    }
    return updated;
  }

  Future<void> _ensureSeeded() => _seeding ??= _seed();

  Future<void> _seed() async {
    final json = jsonDecode(await _loadSeed()) as Map<String, dynamic>;
    final anchor = DateTime.parse(json['server_time'] as String);
    final shift = _clock().toUtc().difference(anchor);

    for (final raw in (json['notices'] as List).cast<Map<String, dynamic>>()) {
      final published = DateTime.parse(raw['published_at'] as String);
      _rows[raw['id'] as String] = {
        ...raw,
        'published_at': published.add(shift).toUtc().toIso8601String(),
      };
    }
  }
}
