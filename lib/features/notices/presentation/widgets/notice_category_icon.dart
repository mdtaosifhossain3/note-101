import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/notice_category.dart';

/// Square tile with the category's icon (megaphone, camera, document), as in
/// the wireframe. Decorative: the category is also written in the meta line.
class NoticeCategoryIcon extends StatelessWidget {
  const NoticeCategoryIcon({required this.category, super.key});

  final NoticeCategory category;

  static IconData iconFor(NoticeCategory category) => switch (category) {
    NoticeCategory.exams => Icons.campaign_rounded,
    NoticeCategory.classes => Icons.videocam_rounded,
    NoticeCategory.general => Icons.description_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.noticeColors;

    return ExcludeSemantics(
      child: Container(
        width: spacing.iconTile,
        height: spacing.iconTile,
        decoration: BoxDecoration(
          color: colors.iconTileBackground,
          borderRadius: BorderRadius.circular(spacing.radiusMd),
        ),
        child: Icon(iconFor(category), color: colors.iconTileForeground),
      ),
    );
  }
}
