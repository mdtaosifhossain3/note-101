import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/l10n/localized_digits.dart';
import '../../../../core/theme/theme_context.dart';

/// Unread count pill next to the title. Animates on every change so the
/// "counts down at once" moment is visible; hidden when nothing is unread.
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final language = context.locale.languageCode;
    final digits = localizeDigits('$count', language);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      liveRegion: true,
      label: context.tr(
        LocaleKeys.notices_unreadCount,
        namedArgs: {'count': digits},
      ),
      excludeSemantics: true,
      child: AnimatedSwitcher(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: animation,
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: count == 0
            ? const SizedBox.shrink(key: ValueKey('empty'))
            : Container(
                key: ValueKey(count),
                constraints: const BoxConstraints(minWidth: 26),
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.sm,
                  vertical: spacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(spacing.radiusPill),
                ),
                child: Text(
                  digits,
                  textAlign: TextAlign.center,
                  style: context.textStyles.labelLarge?.copyWith(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
      ),
    );
  }
}
