import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/mock/mock_notice_database.dart';

import '../../../../helpers/seed.dart';

void main() {
  // "Now" is exactly one day after the seed's anchor time.
  final now = DateTime.utc(2026, 1, 16, 12);

  MockNoticeDatabase createDb() =>
      MockNoticeDatabase(loadSeed: () async => testSeedJson, clock: () => now);

  test('lists every notice, newest first', () async {
    final notices = await createDb().listNotices();
    expect(notices.map((n) => n['id']), ['n_001', 'n_003', 'n_002']);
  });

  test('rebases timestamps so the seed always looks fresh', () async {
    final db = createDb();
    final first = (await db.listNotices()).first;
    // Seed: 2 h before the anchor -> 2 h before "now".
    expect(
      DateTime.parse(first['published_at'] as String),
      now.subtract(const Duration(hours: 2)),
    );
    expect(await db.serverTime(), now);
  });

  test('filters unread notices only', () async {
    final unread = await createDb().listNotices(unreadOnly: true);
    expect(unread.map((n) => n['id']), ['n_001', 'n_003']);
  });

  test('keeps read flags in memory between calls', () async {
    final db = createDb();
    expect(await db.setReadState('n_001', isRead: true), isTrue);

    final unread = await db.listNotices(unreadOnly: true);
    expect(unread.map((n) => n['id']), ['n_003']);
  });

  test('setReadState returns false for an unknown id', () async {
    expect(await createDb().setReadState('nope', isRead: true), isFalse);
  });

  test('markAllRead returns how many notices changed', () async {
    final db = createDb();
    expect(await db.markAllRead(), 2);
    expect(await db.markAllRead(), 0);
    expect(await db.listNotices(unreadOnly: true), isEmpty);
  });
}
