import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/notice_category.dart';
import '../../domain/entities/notice_read_filter.dart';
import '../controllers/notice_filter_controller.dart';
import 'notice_card.dart';

/// Filter chips: All / Unread (choice), then categories (bonus, toggles).
/// A thin divider separates the two groups because they combine.
class NoticeFilterBar extends ConsumerWidget {
  const NoticeFilterBar({super.key});

  /// Height the app bar reserves for this bar.
  static const height = 56.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(noticeFilterControllerProvider);
    final controller = ref.read(noticeFilterControllerProvider.notifier);
    final spacing = context.spacing;

    Widget readChip(NoticeReadFilter value, String label) => ChoiceChip(
      label: Text(label),
      selected: filter.readFilter == value,
      onSelected: (_) => controller.selectReadFilter(value),
    );

    return Semantics(
      container: true,
      label: context.tr(LocaleKeys.filters_label),
      child: SizedBox(
        height: height,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: spacing.lg),
          children: [
            readChip(NoticeReadFilter.all, context.tr(LocaleKeys.filters_all)),
            SizedBox(width: spacing.sm),
            readChip(
              NoticeReadFilter.unread,
              context.tr(LocaleKeys.filters_unread),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.md,
                vertical: spacing.lg,
              ),
              child: const VerticalDivider(width: 1),
            ),
            for (final category in NoticeCategory.values) ...[
              FilterChip(
                label: Text(NoticeCard.categoryLabel(context, category)),
                selected: filter.category == category,
                onSelected: (_) => controller.toggleCategory(category),
              ),
              SizedBox(width: spacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}
