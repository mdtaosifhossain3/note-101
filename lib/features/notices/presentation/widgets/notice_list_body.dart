import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../actions/notice_actions.dart';
import '../models/notice_list_view_data.dart';
import '../providers/notice_list_providers.dart';
import 'notice_skeleton_list.dart';
import 'notice_state_view.dart';
import 'swipeable_notice_item.dart';

/// Body of the board: picks loading / error / empty / list.
class NoticeListBody extends ConsumerWidget {
  const NoticeListBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(noticeListViewProvider);
    final actions = ref.read(noticeActionsProvider);

    // Data wins (pull to refresh keeps the list), then a settled error,
    // otherwise we are loading (first load or Retry) -> skeletons.
    final Widget child;
    if (view.hasValue && !(view.isLoading && view.hasError)) {
      child = _Refreshable(
        onRefresh: actions.refresh,
        child: _NoticeList(data: view.requireValue),
      );
    } else if (view.hasError && !view.isLoading) {
      child = _Refreshable(
        onRefresh: actions.retryLoad,
        child: _ErrorState(error: view.error, onRetry: actions.retryLoad),
      );
    } else {
      child = const NoticeSkeletonList();
    }

    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      child: KeyedSubtree(key: ValueKey(child.runtimeType), child: child),
    );
  }
}

/// Pull to refresh around any child (list or full-height state view).
class _Refreshable extends StatelessWidget {
  const _Refreshable({required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      RefreshIndicator(onRefresh: onRefresh, child: child);
}

class _NoticeList extends StatelessWidget {
  const _NoticeList({required this.data});

  final NoticeListViewData data;

  @override
  Widget build(BuildContext context) {
    final reason = data.emptyReason;
    if (reason != null) return _FullHeight(child: _EmptyState(reason: reason));

    final spacing = context.spacing;
    return Semantics(
      label: context.tr(LocaleKeys.notices_listLabel),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          spacing.lg,
          spacing.sm,
          spacing.lg,
          spacing.xxl * 2, // Room so the last card clears the toast.
        ),
        itemCount: data.items.length,
        separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
        itemBuilder: (_, index) {
          final notice = data.items[index];
          return SwipeableNoticeItem(key: ValueKey(notice.id), notice: notice);
        },
      ),
    );
  }
}

/// Lets a centered state view be pulled to refresh.
class _FullHeight extends StatelessWidget {
  const _FullHeight({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ],
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.reason});

  final NoticeEmptyReason reason;

  @override
  Widget build(BuildContext context) {
    final colors = context.noticeColors;
    final (icon, title, message) = switch (reason) {
      NoticeEmptyReason.noNotices => (
        Icons.campaign_rounded,
        LocaleKeys.states_emptyTitle,
        LocaleKeys.states_emptyMessage,
      ),
      NoticeEmptyReason.caughtUp => (
        Icons.done_all_rounded,
        LocaleKeys.states_caughtUpTitle,
        LocaleKeys.states_caughtUpMessage,
      ),
      NoticeEmptyReason.emptyCategory => (
        Icons.filter_list_off_rounded,
        LocaleKeys.states_categoryEmptyTitle,
        LocaleKeys.states_categoryEmptyMessage,
      ),
    };

    return NoticeStateView(
      icon: icon,
      title: context.tr(title),
      message: context.tr(message),
      tint: colors.emptyTint,
      iconColor: colors.iconTileForeground,
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.noticeColors;
    // Friendly, specific copy per failure type. Never the raw error.
    final message = error is ServerFailure
        ? LocaleKeys.states_errorServerMessage
        : LocaleKeys.states_errorMessage;

    return _FullHeight(
      child: NoticeStateView(
        icon: Icons.warning_amber_rounded,
        title: context.tr(LocaleKeys.states_errorTitle),
        message: context.tr(message),
        tint: colors.errorTint,
        iconColor: colors.errorIcon,
        actionLabel: context.tr(LocaleKeys.states_retry),
        onAction: onRetry,
      ),
    );
  }
}
