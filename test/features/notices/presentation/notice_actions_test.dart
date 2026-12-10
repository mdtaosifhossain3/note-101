import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/l10n/locale_keys.g.dart';
import 'package:notice_board/core/riverpod/retry_policy.dart';
import 'package:notice_board/core/ui/app_toast.dart';
import 'package:notice_board/features/notices/presentation/actions/notice_actions.dart';
import 'package:notice_board/features/notices/presentation/controllers/expanded_notice_controller.dart';
import 'package:notice_board/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_board/features/notices/presentation/providers/notice_dependencies.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/pump_app.dart';

/// Records toasts instead of drawing them.
class _RecordingToaster implements Toaster {
  final List<({String message, String? action, VoidCallback? onAction})> shown =
      [];

  @override
  void show({
    required String message,
    ToastTone tone = ToastTone.info,
    String? actionLabel,
    VoidCallback? onAction,
  }) => shown.add((message: message, action: actionLabel, onAction: onAction));
}

void main() {
  late FakeNoticeRepository repository;
  late ProviderContainer container;
  late _RecordingToaster toaster;
  late NoticeActions actions;

  setUp(() async {
    repository = FakeNoticeRepository([
      buildNotice('a'),
      buildNotice('b', isRead: true),
    ]);
    toaster = _RecordingToaster();
    container = ProviderContainer.test(
      retry: noAutomaticRetry,
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
    await container.read(noticesControllerProvider.future);
    actions = NoticeActions(
      notices: container.read(noticesControllerProvider.notifier),
      expanded: container.read(expandedNoticeControllerProvider.notifier),
      toaster: toaster,
      linkOpener: FakeLinkOpener(),
      translate: (key) => key, // Keys are easy to assert on.
    );
  });

  bool isRead(String id) => container
      .read(noticesControllerProvider)
      .requireValue
      .firstWhere((n) => n.id == id)
      .isRead;

  test('opening an unread notice expands it and marks it read', () async {
    await actions.toggleOpen(buildNotice('a'), isOpen: false);
    expect(container.read(expandedNoticeControllerProvider), 'a');
    expect(isRead('a'), isTrue);
    expect(toaster.shown, isEmpty, reason: 'success is silent');
  });

  test('closing a notice does not save anything', () async {
    await actions.toggleOpen(buildNotice('a'), isOpen: true);
    expect(repository.saveCalls, isEmpty);
  });

  test('failed mark-read shows a kind toast whose Retry works', () async {
    repository.failNextSave = true;
    await actions.markRead('a');

    expect(isRead('a'), isFalse);
    final toast = toaster.shown.single;
    expect(toast.message, LocaleKeys.toast_markReadFailed);
    expect(toast.action, LocaleKeys.toast_retry);

    toast.onAction!();
    await pumpEventQueue();
    expect(isRead('a'), isTrue);
  });

  test('swipe toggles read state and Undo puts it back', () async {
    await actions.toggleReadBySwipe(buildNotice('b', isRead: true));
    expect(isRead('b'), isFalse);
    final toast = toaster.shown.single;
    expect(toast.message, LocaleKeys.toast_markedUnread);
    expect(toast.action, LocaleKeys.toast_undo);

    toast.onAction!();
    await pumpEventQueue();
    expect(isRead('b'), isTrue);
  });

  test('failed refresh keeps the list and says so', () async {
    repository.failNextFetch = true;
    await actions.refresh();
    expect(toaster.shown.single.message, LocaleKeys.toast_refreshFailed);
    expect(container.read(noticesControllerProvider).value, hasLength(2));
  });
}
