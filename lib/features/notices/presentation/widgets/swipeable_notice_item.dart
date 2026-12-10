import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/time/clock.dart';
import '../../domain/entities/notice.dart';
import '../actions/notice_actions.dart';
import '../controllers/expanded_notice_controller.dart';
import '../formatters/relative_time_formatter.dart';
import 'notice_card.dart';

/// A [NoticeCard] wired to its actions, with swipe to mark read/unread
/// (bonus). The swipe never removes the card: it flips its state and snaps
/// back, and the toast offers Undo.
class SwipeableNoticeItem extends ConsumerWidget {
  const SwipeableNoticeItem({required this.notice, super.key});

  final Notice notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExpanded = ref.watch(expandedNoticeControllerProvider) == notice.id;
    final actions = ref.read(noticeActionsProvider);
    final now = ref.watch(clockProvider)();
    // context.tr registers a dependency on the localization, so labels
    // rebuild when the language changes.
    final formatter = RelativeTimeFormatter(
      (key, {namedArgs}) => context.tr(key, namedArgs: namedArgs),
    );

    return Dismissible(
      key: ValueKey('swipe-${notice.id}'),
      confirmDismiss: (_) async {
        await actions.toggleReadBySwipe(notice);
        return false; // Keep the card in the list.
      },
      background: _SwipeBackground(notice: notice, alignStart: true),
      secondaryBackground: _SwipeBackground(notice: notice, alignStart: false),
      child: NoticeCard(
        notice: notice,
        isExpanded: isExpanded,
        timeLabel: formatter.format(
          notice.publishedAt,
          now: now,
          languageCode: context.locale.languageCode,
        ),
        onTap: () => actions.toggleOpen(notice, isOpen: isExpanded),
        onOpenAttachment: actions.openAttachment,
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.notice, required this.alignStart});

  final Notice notice;
  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final label = notice.isRead
        ? context.tr(LocaleKeys.swipe_markUnread)
        : context.tr(LocaleKeys.swipe_markRead);
    final icon = notice.isRead
        ? Icons.mark_email_unread_rounded
        : Icons.mark_email_read_rounded;

    final children = [
      Icon(icon, color: colors.primary),
      SizedBox(width: spacing.sm),
      Text(
        label,
        style: context.textStyles.labelLarge?.copyWith(color: colors.primary),
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: spacing.xl),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(spacing.radiusLg),
      ),
      alignment: alignStart ? Alignment.centerLeft : Alignment.centerRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: alignStart ? children : children.reversed.toList(),
      ),
    );
  }
}
