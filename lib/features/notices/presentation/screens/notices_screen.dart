import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/debug_tools.dart';
import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../settings/presentation/widgets/settings_menu_button.dart';
import '../actions/notice_actions.dart';
import '../controllers/notices_controller.dart';
import '../providers/notice_list_providers.dart';
import '../widgets/debug_switches_sheet.dart';
import '../widgets/notice_filter_bar.dart';
import '../widgets/notice_list_body.dart';
import '../widgets/unread_badge.dart';

/// The one and only screen: the notice board.
///
/// Header (title, unread badge, Mark all read, settings), filter chips, and
/// the list body. As in the loading/empty/error wireframes, chips and
/// "Mark all read" only appear once there are notices to act on.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final unread = ref.watch(unreadCountProvider);
    final hasNotices = ref.watch(
      noticesControllerProvider.select((s) => s.value?.isNotEmpty ?? false),
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: spacing.lg,
        title: Row(
          children: [
            Flexible(
              // A real heading for screen readers, not just big text.
              child: Semantics(
                header: true,
                child: Text(
                  context.tr(LocaleKeys.notices_title),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            SizedBox(width: spacing.sm),
            UnreadBadge(count: unread),
          ],
        ),
        actions: [
          if (hasNotices)
            TextButton(
              // Disabled when there is nothing to mark; also covers double
              // taps, since the optimistic update zeroes the count at once.
              onPressed: unread == 0
                  ? null
                  : ref.read(noticeActionsProvider).markAllRead,
              child: Text(context.tr(LocaleKeys.notices_markAllRead)),
            ),
          if (showDebugTools)
            IconButton(
              tooltip: context.tr(LocaleKeys.debug_tooltip),
              icon: const Icon(Icons.bug_report_outlined),
              onPressed: () => DebugSwitchesSheet.show(context),
            ),
          const SettingsMenuButton(),
          SizedBox(width: spacing.xs),
        ],
        bottom: hasNotices
            ? const PreferredSize(
                preferredSize: Size.fromHeight(NoticeFilterBar.height),
                child: NoticeFilterBar(),
              )
            : null,
      ),
      body: const SafeArea(top: false, child: NoticeListBody()),
    );
  }
}
