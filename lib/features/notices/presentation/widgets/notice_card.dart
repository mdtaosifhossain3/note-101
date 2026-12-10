import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import 'attachment_chip.dart';
import 'new_label.dart';
import 'notice_category_icon.dart';

/// One notice on the board. Tapping it opens it in place (no detail screen).
///
/// Unread vs read is shown four ways, so colour is never the only signal:
/// a cyan edge ribbon, a bold title, the "New" label, and full opacity.
/// Read cards fade back (brief: "read items fade back"), except while open.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.isExpanded,
    required this.timeLabel,
    required this.onTap,
    required this.onOpenAttachment,
    super.key,
  });

  final Notice notice;
  final bool isExpanded;

  /// Already formatted ("2 h ago"), so the card stays a dumb widget.
  final String timeLabel;
  final VoidCallback onTap;
  final ValueChanged<Uri> onOpenAttachment;

  static const _motion = Duration(milliseconds: 220);

  static String categoryLabel(BuildContext context, NoticeCategory category) =>
      context.tr(switch (category) {
        NoticeCategory.exams => LocaleKeys.categories_exams,
        NoticeCategory.classes => LocaleKeys.categories_classes,
        NoticeCategory.general => LocaleKeys.categories_general,
      });

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final noticeColors = context.noticeColors;
    final language = context.locale.languageCode;
    final unread = !notice.isRead;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final motion = reduceMotion ? Duration.zero : _motion;

    final title = notice.title.resolve(language);
    final meta = '$timeLabel · ${categoryLabel(context, notice.category)}';

    return Semantics(
      container: true,
      button: true,
      expanded: isExpanded,
      label:
          '${unread ? context.tr(LocaleKeys.card_unreadLabel) : context.tr(LocaleKeys.card_readLabel)}. $title. $meta',
      onTapHint: isExpanded
          ? context.tr(LocaleKeys.card_collapseHint)
          : context.tr(LocaleKeys.card_expandHint),
      child: AnimatedOpacity(
        duration: motion,
        opacity: unread || isExpanded ? 1 : noticeColors.readOpacity,
        child: Card(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(spacing.radiusLg),
            side: BorderSide(
              color: unread ? noticeColors.unreadBorder : colors.outline,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                // Unread ribbon: the board's one bold accent.
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: AnimatedContainer(
                    duration: motion,
                    width: unread ? 4 : 0,
                    color: noticeColors.unreadAccent,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(spacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Header(
                        notice: notice,
                        title: title,
                        meta: meta,
                        unread: unread,
                      ),
                      AnimatedSize(
                        duration: motion,
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: isExpanded
                            ? _Body(
                                notice: notice,
                                language: language,
                                onOpenAttachment: onOpenAttachment,
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.notice,
    required this.title,
    required this.meta,
    required this.unread,
  });

  final Notice notice;
  final String title;
  final String meta;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final text = context.textStyles;

    return ExcludeSemantics(
      child: Row(
        children: [
          NoticeCategoryIcon(category: notice.category),
          SizedBox(width: spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.titleMedium?.copyWith(
                    fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                SizedBox(height: spacing.xxs),
                Text(
                  meta,
                  style: text.bodySmall?.copyWith(
                    color: context.noticeColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          if (unread) ...[SizedBox(width: spacing.sm), const NewLabel()],
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.notice,
    required this.language,
    required this.onOpenAttachment,
  });

  final Notice notice;
  final String language;
  final ValueChanged<Uri> onOpenAttachment;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final attachment = notice.attachmentUrl;

    return Padding(
      padding: EdgeInsets.only(top: spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          SizedBox(height: spacing.md),
          Text(
            notice.body.resolve(language),
            style: context.textStyles.bodyMedium,
          ),
          if (attachment != null) ...[
            SizedBox(height: spacing.md),
            AttachmentChip(
              url: attachment,
              onOpen: () => onOpenAttachment(attachment),
            ),
          ],
        ],
      ),
    );
  }
}
