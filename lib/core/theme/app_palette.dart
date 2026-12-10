import 'package:flutter/material.dart';

/// Raw colour values. Only the theme files read these; widgets always go
/// through `Theme.of(context)` so light and dark mode stay in sync.
///
/// Brief palette: #0891B2 (brand cyan), #E6F6FA (mist), #0F2530 (ink),
/// #E5484D (alert red). [cyanDeep] is one step darker than the brand cyan:
/// it is used for text and filled controls so small text passes WCAG AA
/// (4.5:1) on white, which #0891B2 alone does not (about 3.7:1).
abstract final class AppPalette {
  // Brief palette.
  static const cyan = Color(0xFF0891B2);
  static const mist = Color(0xFFE6F6FA);
  static const ink = Color(0xFF0F2530);
  static const alert = Color(0xFFE5484D);

  // Supporting tones derived from the brief palette.
  static const cyanDeep = Color(0xFF0E7490);
  static const cyanBright = Color(0xFF38C6E3);
  static const amber = Color(0xFFF5B83D); // Snackbar action, as in wireframe.

  // Light neutrals.
  static const canvasLight = Color(0xFFF5F8FA);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const outlineLight = Color(0xFFDCE5E9);
  static const mutedLight = Color(0xFF51656F);
  static const skeletonLight = Color(0xFFE1E8EE);
  static const alertTintLight = Color(0xFFFCE8E8);

  // Dark neutrals (ink-based so dark mode keeps the same mood).
  static const canvasDark = Color(0xFF08161C);
  static const surfaceDark = Color(0xFF102731);
  static const surfaceDarkRaised = Color(0xFF17323E);
  static const outlineDark = Color(0xFF24414D);
  static const textDark = Color(0xFFE4F0F4);
  static const mutedDark = Color(0xFF9BB2BC);
  static const mistDark = Color(0xFF0F3A47);
  static const skeletonDark = Color(0xFF1C3844);
  static const alertDark = Color(0xFFF2777A);
  static const alertTintDark = Color(0xFF3A1D22);
}
