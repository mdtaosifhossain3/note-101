import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Spacing and radius scale, exposed as a [ThemeExtension] so widgets never
/// hard-code layout numbers. 4 pt base grid.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xxs = 2,
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.xxl = 32,
    this.radiusSm = 8,
    this.radiusMd = 12,
    this.radiusLg = 16,
    this.radiusPill = 999,
    this.iconTile = 44,
    this.minTouchTarget = 48,
  });

  final double xxs;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusPill;

  /// Size of the square category icon on a notice card.
  final double iconTile;

  /// Android minimum touch target (48 dp).
  final double minTouchTarget;

  @override
  AppSpacing copyWith() => this;

  @override
  AppSpacing lerp(AppSpacing? other, double t) {
    if (other == null) return this;
    double l(double a, double b) => lerpDouble(a, b, t)!;
    return AppSpacing(
      xxs: l(xxs, other.xxs),
      xs: l(xs, other.xs),
      sm: l(sm, other.sm),
      md: l(md, other.md),
      lg: l(lg, other.lg),
      xl: l(xl, other.xl),
      xxl: l(xxl, other.xxl),
      radiusSm: l(radiusSm, other.radiusSm),
      radiusMd: l(radiusMd, other.radiusMd),
      radiusLg: l(radiusLg, other.radiusLg),
      radiusPill: l(radiusPill, other.radiusPill),
      iconTile: l(iconTile, other.iconTile),
      minTouchTarget: l(minTouchTarget, other.minTouchTarget),
    );
  }
}
