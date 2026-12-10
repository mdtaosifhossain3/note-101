import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';

/// Centered illustration + message (+ optional action) used by the empty and
/// error states, matching the wireframes' tinted circle with an icon.
class NoticeStateView extends StatelessWidget {
  const NoticeStateView({
    required this.icon,
    required this.title,
    required this.message,
    required this.tint,
    required this.iconColor,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color tint;
  final Color iconColor;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final text = context.textStyles;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
              child: Icon(icon, size: 40, color: iconColor),
            ),
          ),
          SizedBox(height: spacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: spacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(
              color: context.noticeColors.mutedText,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: spacing.lg),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
