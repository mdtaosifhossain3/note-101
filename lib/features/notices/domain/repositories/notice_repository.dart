import '../../../../core/result/result.dart';
import '../entities/notice.dart';
import '../entities/notice_read_filter.dart';

/// Contract for reading notices and changing their read state.
///
/// The domain owns this interface; the data layer implements it
/// (Dependency Inversion). Presentation code only ever sees this type, never
/// Dio, DTOs or SharedPreferences.
abstract interface class NoticeRepository {
  /// Notices, newest first, with any locally saved read flags applied.
  Future<Result<List<Notice>>> fetchNotices({
    NoticeReadFilter filter = NoticeReadFilter.all,
  });

  /// Marks one notice as read on the server and remembers it locally.
  Future<Result<void>> markAsRead(String noticeId);

  /// Marks one notice as unread again (swipe action).
  Future<Result<void>> markAsUnread(String noticeId);

  /// Marks every notice as read. Returns how many the server updated.
  Future<Result<int>> markAllAsRead();
}
