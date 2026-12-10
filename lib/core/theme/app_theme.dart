import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'app_spacing.dart';
import 'notice_colors.dart';

/// Builds the light and dark [ThemeData]. All component styling lives here so
/// widgets stay free of colour and shape decisions.
abstract final class AppTheme {
  static const _spacing = AppSpacing();

  /// Height of the screen header (title row). Taller than the 56 dp default
  /// so the large heading has room to breathe.
  static const headerHeight = 64.0;

  /// Bundled font family (see pubspec.yaml).
  static const fontFamily = 'HindSiliguri';

  static ThemeData light() => _build(
    brightness: Brightness.light,
    scheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppPalette.cyanDeep,
      onPrimary: Colors.white,
      primaryContainer: AppPalette.mist,
      onPrimaryContainer: AppPalette.ink,
      secondary: AppPalette.cyan,
      onSecondary: Colors.white,
      error: AppPalette.alert,
      onError: Colors.white,
      surface: AppPalette.surfaceLight,
      onSurface: AppPalette.ink,
      onSurfaceVariant: AppPalette.mutedLight,
      surfaceContainerLowest: AppPalette.canvasLight,
      surfaceContainerHighest: Color(0xFFEAF0F3),
      outline: AppPalette.outlineLight,
      outlineVariant: AppPalette.outlineLight,
      inverseSurface: AppPalette.ink,
      onInverseSurface: Colors.white,
    ),
    canvas: AppPalette.canvasLight,
    noticeColors: NoticeColors.light,
  );

  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    scheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppPalette.cyanBright,
      onPrimary: AppPalette.ink,
      primaryContainer: AppPalette.mistDark,
      onPrimaryContainer: AppPalette.textDark,
      secondary: AppPalette.cyanBright,
      onSecondary: AppPalette.ink,
      error: AppPalette.alertDark,
      onError: AppPalette.ink,
      surface: AppPalette.surfaceDark,
      onSurface: AppPalette.textDark,
      onSurfaceVariant: AppPalette.mutedDark,
      surfaceContainerLowest: AppPalette.canvasDark,
      surfaceContainerHighest: AppPalette.surfaceDarkRaised,
      outline: AppPalette.outlineDark,
      outlineVariant: AppPalette.outlineDark,
      inverseSurface: AppPalette.textDark,
      onInverseSurface: AppPalette.ink,
    ),
    canvas: AppPalette.canvasDark,
    noticeColors: NoticeColors.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color canvas,
    required NoticeColors noticeColors,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: scheme,
    );
    final text = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final pill = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_spacing.radiusPill),
    );

    return base.copyWith(
      scaffoldBackgroundColor: canvas,
      extensions: [_spacing, noticeColors],
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: text.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.5),
        bodySmall: text.bodySmall?.copyWith(height: 1.35),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      // Must be AppBarThemeData: since Flutter 3.3x the `AppBarTheme` widget
      // passed here silently loses its values (the title fell back to 14 sp).
      appBarTheme: AppBarThemeData(
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: headerHeight,
        // The screen title is the page heading: large, bold, tight tracking.
        titleTextStyle: text.headlineSmall?.copyWith(
          fontSize: 26,
          height: 1.2,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_spacing.radiusLg),
          side: BorderSide(color: scheme.outline),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: pill,
        side: BorderSide(color: scheme.outline),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        showCheckmark: false,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
        padding: EdgeInsets.symmetric(horizontal: _spacing.xs),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: Size(_spacing.minTouchTarget, _spacing.minTouchTarget),
          textStyle: text.labelLarge,
          shape: pill,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: Size(120, _spacing.minTouchTarget),
          textStyle: text.labelLarge,
          shape: pill,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: noticeColors.toastBackground,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: noticeColors.toastForeground,
        ),
        actionTextColor: noticeColors.toastAction,
        elevation: 6,
        insetPadding: EdgeInsets.all(_spacing.lg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_spacing.radiusMd),
        ),
      ),
      // Settings choices: the selected segment is filled with the brand
      // colour so the current choice reads at a glance.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(
            Size.fromHeight(_spacing.minTouchTarget),
          ),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outline)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        refreshBackgroundColor: scheme.surface,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(_spacing.radiusLg),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outline, space: 1),
    );
  }
}
