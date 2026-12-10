import 'package:flutter/foundation.dart';

import '../../../../core/network/dio_failure_mapper.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_read_filter.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/notice_read_state_store.dart';
import '../datasources/notice_remote_data_source.dart';
import '../mappers/notice_mapper.dart';

/// [NoticeRepository] that combines the remote API with the local read-state
/// store.
///
/// Rules:
/// * The server is the source of the notices themselves.
/// * Locally saved read flags win, because they are what the user did on this
///   device (and the mock server forgets everything on restart).
/// * A flag is saved locally only after the server accepted the change, so a
///   failed save never leaves a "read" flag behind.
class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({
    required NoticeRemoteDataSource remote,
    required NoticeReadStateStore readStateStore,
  }) : _remote = remote,
       _store = readStateStore;

  final NoticeRemoteDataSource _remote;
  final NoticeReadStateStore _store;

  /// Ids from the last successful fetch, used to persist "Mark all read"
  /// (the read-all response only carries a count).
  final Set<String> _knownIds = {};

  @override
  Future<Result<List<Notice>>> fetchNotices({
    NoticeReadFilter filter = NoticeReadFilter.all,
  }) => _guard(() async {
    final unreadOnly = filter == NoticeReadFilter.unread;
    final response = await _remote.fetchNotices(unreadOnly: unreadOnly);
    final savedFlags = _store.readFlags();

    final notices =
        response.notices
            .map((dto) => dto.toDomain())
            .map((notice) {
              final saved = savedFlags[notice.id];
              return saved == null
                  ? notice
                  : notice.withReadState(isRead: saved);
            })
            .where((notice) => !unreadOnly || !notice.isRead)
            .toList()
          ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    _knownIds.addAll(notices.map((n) => n.id));
    return notices;
  });

  @override
  Future<Result<void>> markAsRead(String noticeId) =>
      _setReadState(noticeId, isRead: true);

  @override
  Future<Result<void>> markAsUnread(String noticeId) =>
      _setReadState(noticeId, isRead: false);

  @override
  Future<Result<int>> markAllAsRead() => _guard(() async {
    final response = await _remote.markAllRead();
    await _persist({for (final id in _knownIds) id: true});
    return response.updated;
  });

  Future<Result<void>> _setReadState(String id, {required bool isRead}) =>
      _guard(() async {
        final response = await _remote.setReadState(id, isRead: isRead);
        await _persist({response.id: response.isRead});
      });

  /// Saving locally is best effort: the server already accepted the change,
  /// so a storage hiccup must not be reported as a failed save.
  Future<void> _persist(Map<String, bool> flags) async {
    try {
      await _store.saveFlags(flags);
    } on Exception catch (error) {
      debugPrint('Could not persist read flags: $error');
    }
  }

  /// Runs [body] and converts any thrown error into a typed [Err].
  Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Ok(await body());
    } on Object catch (error) {
      return Err(mapErrorToFailure(error));
    }
  }
}
