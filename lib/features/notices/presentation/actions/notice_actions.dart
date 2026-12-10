import 'package:easy_localization/easy_localization.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/ui/app_toast.dart';
import '../../../../core/ui/link_opener.dart';
import '../../domain/entities/notice.dart';
import '../controllers/expanded_notice_controller.dart';
import '../controllers/notices_controller.dart';
import '../models/notice_action_outcome.dart';

part 'notice_actions.g.dart';

/// Signature of easy_localization's `tr`, injectable for tests.
typedef Translator = String Function(String key);

/// Turns user gestures into controller calls plus the right feedback.
///
/// Widgets stay dumb (they only call these methods); controllers stay free
/// of UI concerns (they only return a [NoticeActionOutcome]). This class is
/// the glue, and it decides which toast, if any, the user sees.
class NoticeActions {
  NoticeActions({
    required this._notices,
    required this._expanded,
    required this._toaster,
    required this._linkOpener,
    Translator translate = _defaultTranslate,
  }) : _tr = translate;

  final NoticesController _notices;
  final ExpandedNoticeController _expanded;
  final Toaster _toaster;
  final LinkOpener _linkOpener;
  final Translator _tr;

  static String _defaultTranslate(String key) => tr(key);

  /// Tap on a card: open/close it in place; opening marks it read at once.
  Future<void> toggleOpen(Notice notice, {required bool isOpen}) async {
    _expanded.toggle(notice.id);
    if (!isOpen && !notice.isRead) await markRead(notice.id);
  }

  /// Marks one notice read. On failure the controller has already rolled
  /// back; we offer Retry, with a kind message and no raw error.
  Future<void> markRead(String noticeId) async {
    final outcome = await _notices.setReadState(noticeId, isRead: true);
    if (outcome == NoticeActionOutcome.failed) {
      _toaster.show(
        message: _tr(LocaleKeys.toast_markReadFailed),
        tone: ToastTone.failure,
        actionLabel: _tr(LocaleKeys.toast_retry),
        onAction: () => markRead(noticeId),
      );
    }
  }

  /// Swipe: flips read <-> unread and offers Undo (bonus feature).
  Future<void> toggleReadBySwipe(Notice notice) =>
      _setReadWithUndo(notice.id, isRead: !notice.isRead);

  Future<void> _setReadWithUndo(String noticeId, {required bool isRead}) async {
    final outcome = await _notices.setReadState(noticeId, isRead: isRead);
    switch (outcome) {
      case NoticeActionOutcome.succeeded:
        _toaster.show(
          message: _tr(
            isRead
                ? LocaleKeys.toast_markedRead
                : LocaleKeys.toast_markedUnread,
          ),
          tone: ToastTone.success,
          actionLabel: _tr(LocaleKeys.toast_undo),
          onAction: () => _setReadWithUndo(noticeId, isRead: !isRead),
        );
      case NoticeActionOutcome.failed:
        _toaster.show(
          message: _tr(
            isRead
                ? LocaleKeys.toast_markReadFailed
                : LocaleKeys.toast_markUnreadFailed,
          ),
          tone: ToastTone.failure,
          actionLabel: _tr(LocaleKeys.toast_retry),
          onAction: () => _setReadWithUndo(noticeId, isRead: isRead),
        );
      case NoticeActionOutcome.ignored:
        break;
    }
  }

  /// "Mark all read" in the header.
  Future<void> markAllRead() async {
    final outcome = await _notices.markAllAsRead();
    switch (outcome) {
      case NoticeActionOutcome.succeeded:
        _toaster.show(
          message: _tr(LocaleKeys.toast_allMarkedRead),
          tone: ToastTone.success,
        );
      case NoticeActionOutcome.failed:
        _toaster.show(
          message: _tr(LocaleKeys.toast_markAllFailed),
          tone: ToastTone.failure,
          actionLabel: _tr(LocaleKeys.toast_retry),
          onAction: markAllRead,
        );
      case NoticeActionOutcome.ignored:
        break;
    }
  }

  /// Pull to refresh. A failure keeps the list and says so gently.
  Future<void> refresh() async {
    final ok = await _notices.refresh();
    if (!ok) {
      _toaster.show(
        message: _tr(LocaleKeys.toast_refreshFailed),
        tone: ToastTone.failure,
      );
    }
  }

  /// Error state's Retry: reload with skeletons.
  Future<void> retryLoad() => _notices.retry();

  /// Attachment chip (bonus feature).
  Future<void> openAttachment(Uri uri) async {
    if (!await _linkOpener.open(uri)) {
      _toaster.show(
        message: _tr(LocaleKeys.toast_attachmentFailed),
        tone: ToastTone.failure,
      );
    }
  }
}

@Riverpod(keepAlive: true)
NoticeActions noticeActions(Ref ref) => NoticeActions(
  notices: ref.watch(noticesControllerProvider.notifier),
  expanded: ref.watch(expandedNoticeControllerProvider.notifier),
  toaster: ref.watch(toasterProvider),
  linkOpener: ref.watch(linkOpenerProvider),
);
