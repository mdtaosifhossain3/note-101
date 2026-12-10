import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Visual tone of a toast. The icon makes the meaning clear without relying on
/// colour alone.
enum ToastTone { info, success, failure }

/// One place for every toast (floating snackbar) in the app, so they all
/// look and behave the same: dark, rounded, one optional action
/// (e.g. RETRY / UNDO), as in the "Save failed" wireframe.
abstract final class AppToast {
  /// Shows a toast and replaces any toast already on screen, so quick
  /// actions never queue up a backlog of stale messages.
  static void show(
    BuildContext context, {
    required String message,
    ToastTone tone = ToastTone.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final colors = context.noticeColors;
    final spacing = context.spacing;
    final icon = switch (tone) {
      ToastTone.info => Icons.info_outline_rounded,
      ToastTone.success => Icons.check_circle_outline_rounded,
      ToastTone.failure => Icons.error_outline_rounded,
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          // Flutter keeps snackbars with an action on screen forever by
          // default; ours still time out so they never block the list.
          persist: false,
          content: Row(
            children: [
              Icon(icon, color: colors.toastForeground, size: 20),
              SizedBox(width: spacing.md),
              Expanded(child: Text(message)),
            ],
          ),
          action: actionLabel == null || onAction == null
              ? null
              : SnackBarAction(
                  label: actionLabel.toUpperCase(),
                  onPressed: onAction,
                ),
        ),
      );
  }
}
