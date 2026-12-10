import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../controllers/expanded_notice_controller.dart';
import '../controllers/notice_filter_controller.dart';
import '../controllers/notices_controller.dart';
import '../models/notice_list_view_data.dart';

part 'notice_list_providers.g.dart';

/// Unread notices across the whole board (the badge). Recomputed instantly
/// on every optimistic change, so the badge counts down at once.
@riverpod
int unreadCount(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value ?? const [];
  return notices.where((notice) => !notice.isRead).length;
}

/// The list as it should be rendered right now (filters applied).
@riverpod
AsyncValue<NoticeListViewData> noticeListView(Ref ref) {
  final filter = ref.watch(noticeFilterControllerProvider);
  final openId = ref.watch(expandedNoticeControllerProvider);
  return ref
      .watch(noticesControllerProvider)
      .whenData(
        (notices) => NoticeListViewData.build(
          notices: notices,
          filter: filter,
          keepVisibleId: openId,
        ),
      );
}
