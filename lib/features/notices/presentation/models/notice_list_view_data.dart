import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_read_filter.dart';
import 'notice_filter.dart';

/// Why the list is empty. Each reason gets its own friendly message.
enum NoticeEmptyReason {
  /// The school has not published anything ("No notices yet").
  noNotices,

  /// Unread filter and nothing is unread ("You're all caught up").
  caughtUp,

  /// The selected category has no matching notices.
  emptyCategory,
}

/// What the list should render: the visible notices, or why there are none.
///
/// A pure function of (notices, filter, open notice), so it is trivial to
/// unit test and keeps widgets free of filtering logic.
class NoticeListViewData {
  const NoticeListViewData._(this.items, this.emptyReason);

  /// Applies [filter] to [notices].
  ///
  /// [keepVisibleId] is the notice the user has open. Under the Unread
  /// filter it would vanish the instant it is marked read, mid-reading;
  /// keeping it until it is closed is far calmer.
  factory NoticeListViewData.build({
    required List<Notice> notices,
    required NoticeFilter filter,
    String? keepVisibleId,
  }) {
    final unreadOnly = filter.readFilter == NoticeReadFilter.unread;
    final items = notices.where((notice) {
      final categoryMatches =
          filter.category == null || notice.category == filter.category;
      final readMatches =
          !unreadOnly || !notice.isRead || notice.id == keepVisibleId;
      return categoryMatches && readMatches;
    }).toList();

    final NoticeEmptyReason? reason;
    if (items.isNotEmpty) {
      reason = null;
    } else if (notices.isEmpty) {
      reason = NoticeEmptyReason.noNotices;
    } else if (unreadOnly) {
      reason = NoticeEmptyReason.caughtUp;
    } else {
      reason = NoticeEmptyReason.emptyCategory;
    }
    return NoticeListViewData._(items, reason);
  }

  final List<Notice> items;

  /// `null` when [items] is not empty.
  final NoticeEmptyReason? emptyReason;
}
