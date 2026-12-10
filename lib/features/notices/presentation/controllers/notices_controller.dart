import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/result/result.dart';
import '../../domain/entities/notice.dart';
import '../models/notice_action_outcome.dart';
import '../providers/notice_dependencies.dart';

part 'notices_controller.g.dart';

/// Owns the notice list and every change to its read state.
///
/// Optimistic updates: the UI changes first, the save runs second, and a
/// failed save rolls back exactly what it changed.
///
/// Double-tap protection: [_pending] holds every notice with a save in
/// flight; further actions on it are ignored until that save settles.
@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  /// Notice id -> read state we are waiting for the server to confirm.
  final Map<String, bool> _pending = {};

  bool _markingAll = false;

  @override
  Future<List<Notice>> build() async {
    final result = await ref.read(getNoticesProvider)();
    return switch (result) {
      Ok(:final value) => value,
      // Throwing an AppFailure puts the provider in its error state; the UI
      // maps it to a friendly message, never the raw error.
      Err(:final failure) => throw failure,
    };
  }

  /// Reloads from scratch (error state's Retry): shows skeletons again.
  Future<void> retry() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The provider is now in its error state, which the UI renders.
    }
  }

  /// Pull to refresh. Keeps the current list on failure so a flaky network
  /// never wipes the board. Returns `false` when the refresh failed.
  Future<bool> refresh() async {
    final result = await ref.read(getNoticesProvider)();
    if (!ref.mounted) return false;

    switch (result) {
      case Ok(:final value):
        // Re-apply saves still in flight, or a refresh racing a save would
        // briefly flip the notice back.
        state = AsyncData(_withChanges(value, _pending));
        return true;
      case Err(:final failure):
        if (!state.hasValue) state = AsyncError(failure, StackTrace.current);
        return false;
    }
  }

  /// Marks one notice read (on open) or unread (swipe), optimistically.
  Future<NoticeActionOutcome> setReadState(
    String noticeId, {
    required bool isRead,
  }) async {
    final notice = _find(noticeId);
    if (notice == null ||
        notice.isRead == isRead ||
        _pending.containsKey(noticeId)) {
      return NoticeActionOutcome.ignored;
    }

    _pending[noticeId] = isRead;
    _apply({noticeId: isRead});

    final result = await ref.read(setNoticeReadStateProvider)(
      noticeId,
      isRead: isRead,
    );
    _pending.remove(noticeId);
    if (!ref.mounted) return NoticeActionOutcome.ignored;

    if (result is Err) {
      _apply({noticeId: !isRead}); // Roll back.
      return NoticeActionOutcome.failed;
    }
    return NoticeActionOutcome.succeeded;
  }

  /// "Mark all read", optimistically, rolling back only what it changed.
  Future<NoticeActionOutcome> markAllAsRead() async {
    final notices = state.value;
    if (_markingAll || notices == null) return NoticeActionOutcome.ignored;

    final changedIds = [
      for (final n in notices)
        if (!n.isRead && !_pending.containsKey(n.id)) n.id,
    ];
    if (changedIds.isEmpty) return NoticeActionOutcome.ignored;

    _markingAll = true;
    for (final id in changedIds) {
      _pending[id] = true;
    }
    _apply({for (final id in changedIds) id: true});

    final result = await ref.read(markAllNoticesReadProvider)();
    changedIds.forEach(_pending.remove);
    _markingAll = false;
    if (!ref.mounted) return NoticeActionOutcome.ignored;

    if (result is Err) {
      _apply({for (final id in changedIds) id: false}); // Roll back.
      return NoticeActionOutcome.failed;
    }
    return NoticeActionOutcome.succeeded;
  }

  Notice? _find(String id) {
    for (final notice in state.value ?? const <Notice>[]) {
      if (notice.id == id) return notice;
    }
    return null;
  }

  /// Applies read-state [changes] to the *current* list (not a stale
  /// snapshot), so concurrent actions never overwrite each other.
  void _apply(Map<String, bool> changes) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(_withChanges(current, changes));
  }

  static List<Notice> _withChanges(
    List<Notice> notices,
    Map<String, bool> changes,
  ) => [
    for (final notice in notices)
      changes.containsKey(notice.id)
          ? notice.withReadState(isRead: changes[notice.id]!)
          : notice,
  ];
}
