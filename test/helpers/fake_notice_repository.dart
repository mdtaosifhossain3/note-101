import 'dart:async';

import 'package:notice_board/core/error/app_failure.dart';
import 'package:notice_board/core/result/result.dart';
import 'package:notice_board/features/notices/domain/entities/localized_text.dart';
import 'package:notice_board/features/notices/domain/entities/notice.dart';
import 'package:notice_board/features/notices/domain/entities/notice_category.dart';
import 'package:notice_board/features/notices/domain/entities/notice_read_filter.dart';
import 'package:notice_board/features/notices/domain/repositories/notice_repository.dart';

/// Builds a notice with sensible defaults for tests.
Notice buildNotice(
  String id, {
  bool isRead = false,
  NoticeCategory category = NoticeCategory.general,
  DateTime? publishedAt,
  Uri? attachmentUrl,
}) => Notice(
  id: id,
  category: category,
  title: LocalizedText(en: 'Title $id', bn: 'শিরোনাম $id'),
  body: LocalizedText(en: 'Body of $id', bn: 'বিবরণ $id'),
  publishedAt: publishedAt ?? DateTime.utc(2026, 1, 15, 10),
  isRead: isRead,
  attachmentUrl: attachmentUrl,
);

/// Scriptable [NoticeRepository] for controller and widget tests.
///
/// * [notices] is what fetches return.
/// * [failNextFetch] / [failNextSave] make one call fail.
/// * [holdSaves] keeps saves pending until [releaseSaves] is called, so tests
///   can observe the optimistic state while a save is in flight.
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(this.notices);

  List<Notice> notices;
  bool failNextFetch = false;
  bool failNextSave = false;
  bool holdSaves = false;

  /// Simulated network latency for fetches (the real mock waits 5 s).
  Duration fetchDelay = Duration.zero;
  int fetchCount = 0;
  final List<String> saveCalls = [];
  final List<Completer<void>> _held = [];

  void releaseSaves() {
    for (final completer in _held) {
      completer.complete();
    }
    _held.clear();
  }

  @override
  Future<Result<List<Notice>>> fetchNotices({
    NoticeReadFilter filter = NoticeReadFilter.all,
  }) async {
    fetchCount++;
    if (fetchDelay > Duration.zero) await Future<void>.delayed(fetchDelay);
    if (failNextFetch) {
      failNextFetch = false;
      return const Err(NetworkFailure());
    }
    return Ok(List.of(notices));
  }

  @override
  Future<Result<void>> markAsRead(String noticeId) =>
      _save('read:$noticeId', () => _setRead({noticeId}, true));

  @override
  Future<Result<void>> markAsUnread(String noticeId) =>
      _save('unread:$noticeId', () => _setRead({noticeId}, false));

  @override
  Future<Result<int>> markAllAsRead() async {
    final unread = notices.where((n) => !n.isRead).map((n) => n.id).toSet();
    final result = await _save('read-all', () => _setRead(unread, true));
    return switch (result) {
      Ok() => Ok(unread.length),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<void>> _save(String call, void Function() apply) async {
    saveCalls.add(call);
    if (holdSaves) {
      final completer = Completer<void>();
      _held.add(completer);
      await completer.future;
    }
    if (failNextSave) {
      failNextSave = false;
      return const Err(ServerFailure(statusCode: 503));
    }
    apply();
    return const Ok(null);
  }

  void _setRead(Set<String> ids, bool isRead) {
    notices = [
      for (final n in notices)
        ids.contains(n.id) ? n.withReadState(isRead: isRead) : n,
    ];
  }
}
