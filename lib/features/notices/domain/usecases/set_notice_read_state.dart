import '../../../../core/result/result.dart';
import '../repositories/notice_repository.dart';

/// Marks one notice as read or unread.
///
/// One use case for both directions keeps the controller's optimistic-update
/// code path identical for "open to read" and "swipe to unread".
class SetNoticeReadState {
  const SetNoticeReadState(this._repository);

  final NoticeRepository _repository;

  Future<Result<void>> call(String noticeId, {required bool isRead}) => isRead
      ? _repository.markAsRead(noticeId)
      : _repository.markAsUnread(noticeId);
}
