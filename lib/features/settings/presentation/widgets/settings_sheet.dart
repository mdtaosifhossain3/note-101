import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/app_theme_preference.dart';
import '../theme_preference_controller.dart';

/// Bottom sheet with the two app settings, each a full-width segmented
/// control: the current choice is a filled segment (no tiny checkmarks),
/// every option is a 48 dp target, and changes apply live, so the sheet
/// itself re-renders in the new language or theme as you tap.
class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  static const _english = Locale('en');
  static const _bangla = Locale('bn');

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    builder: (_) => const SettingsSheet(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final themePreference = ref.watch(themePreferenceControllerProvider);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(spacing.xl, 0, spacing.xl, spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                context.tr(LocaleKeys.settings_title),
                style: context.textStyles.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: spacing.xs),
            Text(
              context.tr(LocaleKeys.settings_subtitle),
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.noticeColors.mutedText,
              ),
            ),
            SizedBox(height: spacing.xl),
            _Section(
              label: context.tr(LocaleKeys.settings_language),
              child: SegmentedButton<Locale>(
                expandedInsets: EdgeInsets.zero,
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _english,
                    label: Text(context.tr(LocaleKeys.settings_english)),
                  ),
                  ButtonSegment(
                    value: _bangla,
                    label: Text(context.tr(LocaleKeys.settings_bangla)),
                  ),
                ],
                selected: {context.locale},
                onSelectionChanged: (selection) =>
                    context.setLocale(selection.single),
              ),
            ),
            SizedBox(height: spacing.xl),
            _Section(
              label: context.tr(LocaleKeys.settings_theme),
              child: SegmentedButton<AppThemePreference>(
                expandedInsets: EdgeInsets.zero,
                showSelectedIcon: false,
                segments: [
                  for (final (value, icon, key) in const [
                    (
                      AppThemePreference.system,
                      Icons.brightness_auto_rounded,
                      LocaleKeys.settings_themeSystem,
                    ),
                    (
                      AppThemePreference.light,
                      Icons.light_mode_rounded,
                      LocaleKeys.settings_themeLight,
                    ),
                    (
                      AppThemePreference.dark,
                      Icons.dark_mode_rounded,
                      LocaleKeys.settings_themeDark,
                    ),
                  ])
                    ButtonSegment(
                      value: value,
                      icon: Icon(icon, size: 18),
                      label: Text(context.tr(key)),
                    ),
                ],
                selected: {themePreference},
                onSelectionChanged: (selection) => ref
                    .read(themePreferenceControllerProvider.notifier)
                    .select(selection.single),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A labelled group: a clear section label above its control.
class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: context.textStyles.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      SizedBox(height: context.spacing.sm),
      child,
    ],
  );
}
