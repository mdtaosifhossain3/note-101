import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../theme/notice_colors.dart';

part 'app_toast.g.dart';

/// Visual tone of a toast. The icon makes the meaning clear without relying
/// on colour alone.
enum ToastTone { info, success, failure }

/// Shows short messages (toasts) to the user.
///
/// An interface so actions can be unit tested with a fake, and so no
/// business code needs a `BuildContext` to talk to the user.
abstract interface class Toaster {
  void show({
    required String message,
    ToastTone tone = ToastTone.info,
    String? actionLabel,
    VoidCallback? onAction,
  });
}

/// Root messenger handed to `MaterialApp.scaffoldMessengerKey`.
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// [Toaster] that renders floating snackbars styled after the "Save failed"
/// wireframe: dark, rounded, one optional action such as RETRY or UNDO.
class SnackBarToaster implements Toaster {
  const SnackBarToaster(this._messengerKey);

  final GlobalKey<ScaffoldMessengerState> _messengerKey;

  @override
  void show({
    required String message,
    ToastTone tone = ToastTone.info,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = _messengerKey.currentState;
    if (messenger == null) return;

    final colors =
        Theme.of(messenger.context).extension<NoticeColors>() ??
        NoticeColors.light;
    final icon = switch (tone) {
      ToastTone.info => Icons.info_outline_rounded,
      ToastTone.success => Icons.check_circle_outline_rounded,
      ToastTone.failure => Icons.error_outline_rounded,
    };
    final hasAction = actionLabel != null && onAction != null;

    messenger
      // Replace, never queue: quick actions must not build a backlog.
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          // Longer when the toast offers a way to recover.
          duration: Duration(seconds: hasAction ? 6 : 3),
          // Flutter keeps snackbars with an action on screen forever by
          // default; ours still time out so they never block the list.
          persist: false,
          content: Row(
            children: [
              ExcludeSemantics(
                child: Icon(icon, color: colors.toastForeground, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          action: hasAction
              ? SnackBarAction(
                  label: actionLabel.toUpperCase(),
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }
}

@Riverpod(keepAlive: true)
Toaster toaster(Ref ref) => SnackBarToaster(rootScaffoldMessengerKey);
