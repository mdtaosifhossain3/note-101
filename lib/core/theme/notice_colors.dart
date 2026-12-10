import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Semantic colours that Material's [ColorScheme] has no slot for: unread
/// emphasis, skeletons, toasts and state illustrations.
@immutable
class NoticeColors extends ThemeExtension<NoticeColors> {
  const NoticeColors({
    required this.unreadAccent,
    required this.unreadBorder,
    required this.iconTileBackground,
    required this.iconTileForeground,
    required this.mutedText,
    required this.skeleton,
    required this.toastBackground,
    required this.toastForeground,
    required this.toastAction,
    required this.emptyTint,
    required this.errorTint,
    required this.errorIcon,
    required this.readOpacity,
  });

  /// Left accent bar and "New" dot on unread cards.
  final Color unreadAccent;
  final Color unreadBorder;
  final Color iconTileBackground;
  final Color iconTileForeground;

  /// Secondary text (time · category). Still >= 4.5:1 on the card surface.
  final Color mutedText;
  final Color skeleton;
  final Color toastBackground;
  final Color toastForeground;
  final Color toastAction;
  final Color emptyTint;
  final Color errorTint;
  final Color errorIcon;

  /// Read cards fade back to this opacity (brief: "read items fade back").
  final double readOpacity;

  static const light = NoticeColors(
    unreadAccent: AppPalette.cyan,
    unreadBorder: Color(0xFFB7E3EE),
    iconTileBackground: AppPalette.mist,
    iconTileForeground: AppPalette.cyanDeep,
    mutedText: AppPalette.mutedLight,
    skeleton: AppPalette.skeletonLight,
    toastBackground: AppPalette.ink,
    toastForeground: Colors.white,
    toastAction: AppPalette.amber,
    emptyTint: AppPalette.mist,
    errorTint: AppPalette.alertTintLight,
    errorIcon: AppPalette.alert,
    readOpacity: 0.62,
  );

  static const dark = NoticeColors(
    unreadAccent: AppPalette.cyanBright,
    unreadBorder: Color(0xFF1F5866),
    iconTileBackground: AppPalette.mistDark,
    iconTileForeground: AppPalette.cyanBright,
    mutedText: AppPalette.mutedDark,
    skeleton: AppPalette.skeletonDark,
    toastBackground: AppPalette.surfaceDarkRaised,
    toastForeground: AppPalette.textDark,
    toastAction: AppPalette.amber,
    emptyTint: AppPalette.mistDark,
    errorTint: AppPalette.alertTintDark,
    errorIcon: AppPalette.alertDark,
    readOpacity: 0.58,
  );

  @override
  NoticeColors copyWith() => this;

  @override
  NoticeColors lerp(NoticeColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return NoticeColors(
      unreadAccent: c(unreadAccent, other.unreadAccent),
      unreadBorder: c(unreadBorder, other.unreadBorder),
      iconTileBackground: c(iconTileBackground, other.iconTileBackground),
      iconTileForeground: c(iconTileForeground, other.iconTileForeground),
      mutedText: c(mutedText, other.mutedText),
      skeleton: c(skeleton, other.skeleton),
      toastBackground: c(toastBackground, other.toastBackground),
      toastForeground: c(toastForeground, other.toastForeground),
      toastAction: c(toastAction, other.toastAction),
      emptyTint: c(emptyTint, other.emptyTint),
      errorTint: c(errorTint, other.errorTint),
      errorIcon: c(errorIcon, other.errorIcon),
      readOpacity: readOpacity + (other.readOpacity - readOpacity) * t,
    );
  }
}
