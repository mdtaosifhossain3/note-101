import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import 'settings_sheet.dart';

/// Header button that opens the settings sheet (language and theme).
class SettingsMenuButton extends StatelessWidget {
  const SettingsMenuButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.tr(LocaleKeys.settings_tooltip),
    icon: const Icon(Icons.tune_rounded),
    onPressed: () => SettingsSheet.show(context),
  );
}
