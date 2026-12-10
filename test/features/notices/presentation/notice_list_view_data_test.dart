import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/domain/entities/notice_category.dart';
import 'package:notice_board/features/notices/domain/entities/notice_read_filter.dart';
import 'package:notice_board/features/notices/presentation/models/notice_filter.dart';
import 'package:notice_board/features/notices/presentation/models/notice_list_view_data.dart';

import '../../../helpers/fake_notice_repository.dart';

void main() {
  final notices = [
    buildNotice('exam-unread', category: NoticeCategory.exams),
    buildNotice('exam-read', category: NoticeCategory.exams, isRead: true),
    buildNotice('class-read', category: NoticeCategory.classes, isRead: true),
  ];

  List<String> ids(NoticeListViewData data) =>
      data.items.map((n) => n.id).toList();

  test('All shows everything', () {
    final data = NoticeListViewData.build(
      notices: notices,
      filter: const NoticeFilter(),
    );
    expect(ids(data), ['exam-unread', 'exam-read', 'class-read']);
    expect(data.emptyReason, isNull);
  });

  test('Unread shows only unread notices', () {
    final data = NoticeListViewData.build(
      notices: notices,
      filter: const NoticeFilter(readFilter: NoticeReadFilter.unread),
    );
    expect(ids(data), ['exam-unread']);
  });

  test('Unread keeps the open notice visible after it was read', () {
    final data = NoticeListViewData.build(
      notices: notices,
      filter: const NoticeFilter(readFilter: NoticeReadFilter.unread),
      keepVisibleId: 'exam-read',
    );
    expect(ids(data), ['exam-unread', 'exam-read']);
  });

  test('category chips combine with the read filter', () {
    final data = NoticeListViewData.build(
      notices: notices,
      filter: const NoticeFilter(category: NoticeCategory.exams),
    );
    expect(ids(data), ['exam-unread', 'exam-read']);
  });

  group('empty reasons', () {
    test('no notices at all -> noNotices', () {
      final data = NoticeListViewData.build(
        notices: const [],
        filter: const NoticeFilter(readFilter: NoticeReadFilter.unread),
      );
      expect(data.emptyReason, NoticeEmptyReason.noNotices);
    });

    test(
      'Unread with nothing unread -> caughtUp ("You\'re all caught up")',
      () {
        final data = NoticeListViewData.build(
          notices: [buildNotice('r', isRead: true)],
          filter: const NoticeFilter(readFilter: NoticeReadFilter.unread),
        );
        expect(data.emptyReason, NoticeEmptyReason.caughtUp);
      },
    );

    test('category with no notices -> emptyCategory', () {
      final data = NoticeListViewData.build(
        notices: notices,
        filter: const NoticeFilter(category: NoticeCategory.general),
      );
      expect(data.emptyReason, NoticeEmptyReason.emptyCategory);
    });
  });
}
