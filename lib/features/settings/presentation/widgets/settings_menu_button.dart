import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../domain/app_theme_preference.dart';
import '../theme_preference_controller.dart';

/// Header menu: language (English / বাংলা) and theme (System / Light / Dark).
class SettingsMenuButton extends ConsumerWidget {
  const SettingsMenuButton({super.key});

  static const _english = Locale('en');
  static const _bangla = Locale('bn');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themePreferenceControllerProvider);
    final locale = context.locale;

    return PopupMenuButton<VoidCallback>(
      tooltip: context.tr(LocaleKeys.settings_tooltip),
      icon: const Icon(Icons.tune_rounded),
      onSelected: (apply) => apply(),
      // Use the button's context, not the menu's: the menu route is gone by
      // the time onSelected runs, and setLocale needs a mounted context.
      itemBuilder: (_) => [
        _header(context, context.tr(LocaleKeys.settings_language)),
        _option(
          label: context.tr(LocaleKeys.settings_english),
          checked: locale == _english,
          onSelected: () => context.setLocale(_english),
        ),
        _option(
          label: context.tr(LocaleKeys.settings_bangla),
          checked: locale == _bangla,
          onSelected: () => context.setLocale(_bangla),
        ),
        const PopupMenuDivider(),
        _header(context, context.tr(LocaleKeys.settings_theme)),
        for (final (preference, key) in const [
          (AppThemePreference.system, LocaleKeys.settings_themeSystem),
          (AppThemePreference.light, LocaleKeys.settings_themeLight),
          (AppThemePreference.dark, LocaleKeys.settings_themeDark),
        ])
          _option(
            label: context.tr(key),
            checked: theme == preference,
            onSelected: () => ref
                .read(themePreferenceControllerProvider.notifier)
                .select(preference),
          ),
      ],
    );
  }

  PopupMenuEntry<VoidCallback> _header(BuildContext context, String text) =>
      PopupMenuItem<VoidCallback>(
        enabled: false,
        height: 36,
        child: Text(text, style: Theme.of(context).textTheme.labelMedium),
      );

  PopupMenuEntry<VoidCallback> _option({
    required String label,
    required bool checked,
    required VoidCallback onSelected,
  }) => CheckedPopupMenuItem<VoidCallback>(
    value: onSelected,
    checked: checked,
    child: Text(label),
  );
}
