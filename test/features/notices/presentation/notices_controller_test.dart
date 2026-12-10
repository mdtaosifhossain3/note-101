import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/error/app_failure.dart';
import 'package:notice_board/core/riverpod/retry_policy.dart';
import 'package:notice_board/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_board/features/notices/presentation/models/notice_action_outcome.dart';
import 'package:notice_board/features/notices/presentation/providers/notice_dependencies.dart';
import 'package:notice_board/features/notices/presentation/providers/notice_list_providers.dart';

import '../../../helpers/fake_notice_repository.dart';

void main() {
  late FakeNoticeRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeNoticeRepository([
      buildNotice('a'),
      buildNotice('b'),
      buildNotice('c', isRead: true),
    ]);
    container = ProviderContainer.test(
      retry: noAutomaticRetry,
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
  });

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  bool? isRead(String id) => container
      .read(noticesControllerProvider)
      .value
      ?.firstWhere((n) => n.id == id)
      .isRead;
  int unreadCount() => container.read(unreadCountProvider);

  Future<void> load() => container.read(noticesControllerProvider.future);

  group('loading', () {
    test('exposes notices from the repository', () async {
      await load();
      expect(container.read(noticesControllerProvider).value, hasLength(3));
      expect(unreadCount(), 2);
    });

    test('a failed load becomes an AppFailure error state', () async {
      repository.failNextFetch = true;
      await expectLater(load(), throwsA(isA<NetworkFailure>()));
      expect(
        container.read(noticesControllerProvider).error,
        isA<AppFailure>(),
      );
    });

    test('retry recovers from the error state', () async {
      repository.failNextFetch = true;
      await expectLater(load(), throwsA(isA<NetworkFailure>()));
      await controller().retry();
      expect(container.read(noticesControllerProvider).value, hasLength(3));
    });

    test('a failed refresh keeps the notices already on screen', () async {
      await load();
      repository.failNextFetch = true;
      expect(await controller().refresh(), isFalse);
      expect(container.read(noticesControllerProvider).value, hasLength(3));
    });
  });

  group('optimistic mark as read', () {
    test('flips the notice and the badge before the server answers', () async {
      await load();
      repository.holdSaves = true;

      final pending = controller().setReadState('a', isRead: true);
      expect(isRead('a'), isTrue, reason: 'optimistic');
      expect(unreadCount(), 1, reason: 'badge counts down at once');

      repository.releaseSaves();
      expect(await pending, NoticeActionOutcome.succeeded);
      expect(isRead('a'), isTrue);
    });

    test('rolls back when the save fails', () async {
      await load();
      repository.failNextSave = true;

      expect(
        await controller().setReadState('a', isRead: true),
        NoticeActionOutcome.failed,
      );
      expect(isRead('a'), isFalse, reason: 'item becomes unread again');
      expect(unreadCount(), 2);
    });

    test('ignores a double tap while the first save is in flight', () async {
      await load();
      repository.holdSaves = true;

      final first = controller().setReadState('a', isRead: true);
      final second = controller().setReadState('a', isRead: true);
      expect(await second, NoticeActionOutcome.ignored);

      repository.releaseSaves();
      await first;
      expect(repository.saveCalls, ['read:a']);
    });

    test('opening an already read notice does not call the API', () async {
      await load();
      expect(
        await controller().setReadState('c', isRead: true),
        NoticeActionOutcome.ignored,
      );
      expect(repository.saveCalls, isEmpty);
    });

    test('can mark a notice unread again (swipe)', () async {
      await load();
      await controller().setReadState('c', isRead: false);
      expect(isRead('c'), isFalse);
      expect(repository.saveCalls, ['unread:c']);
    });

    test('a refresh mid-save does not undo the optimistic change', () async {
      await load();
      repository.holdSaves = true;
      final pending = controller().setReadState('a', isRead: true);

      // The server has not applied the save yet, so it still says unread.
      await controller().refresh();
      expect(isRead('a'), isTrue);

      repository.releaseSaves();
      await pending;
    });
  });

  group('mark all read', () {
    test('marks everything read at once', () async {
      await load();
      repository.holdSaves = true;
      final pending = controller().markAllAsRead();
      expect(unreadCount(), 0);
      repository.releaseSaves();
      expect(await pending, NoticeActionOutcome.succeeded);
    });

    test('rolls back only the notices it changed', () async {
      await load();
      repository.failNextSave = true;
      expect(await controller().markAllAsRead(), NoticeActionOutcome.failed);
      expect(isRead('a'), isFalse);
      expect(isRead('b'), isFalse);
      expect(isRead('c'), isTrue, reason: 'was already read before');
    });

    test('is protected against double taps', () async {
      await load();
      repository.holdSaves = true;
      final first = controller().markAllAsRead();
      expect(await controller().markAllAsRead(), NoticeActionOutcome.ignored);
      repository.releaseSaves();
      await first;
      expect(repository.saveCalls, ['read-all']);
    });

    test('does nothing when everything is already read', () async {
      repository.notices = [buildNotice('x', isRead: true)];
      await load();
      expect(await controller().markAllAsRead(), NoticeActionOutcome.ignored);
      expect(repository.saveCalls, isEmpty);
    });
  });
}
