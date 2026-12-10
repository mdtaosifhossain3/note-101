import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/debug_switches_controller.dart';
import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../actions/notice_actions.dart';

/// Debug-only sheet with the brief's "small debug switch": make the next
/// load or save fail once, or serve an empty list. Opened from the header's
/// bug icon (only in debug builds).
class DebugSwitchesSheet extends ConsumerWidget {
  const DebugSwitchesSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    builder: (_) => const DebugSwitchesSheet(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final switches = ref.watch(debugSwitchesControllerProvider);
    final controller = ref.read(debugSwitchesControllerProvider.notifier);
    final spacing = context.spacing;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(0, 0, 0, spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(LocaleKeys.debug_title),
                    style: context.textStyles.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: spacing.xs),
                  Text(
                    context.tr(LocaleKeys.debug_subtitle),
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.noticeColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: spacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: spacing.xl),
              title: Text(context.tr(LocaleKeys.debug_failNextLoad)),
              subtitle: Text(context.tr(LocaleKeys.debug_failNextLoadHint)),
              value: switches.failNextLoad,
              onChanged: controller.setFailNextLoad,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: spacing.xl),
              title: Text(context.tr(LocaleKeys.debug_failNextSave)),
              subtitle: Text(context.tr(LocaleKeys.debug_failNextSaveHint)),
              value: switches.failNextSave,
              onChanged: controller.setFailNextSave,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: spacing.xl),
              title: Text(context.tr(LocaleKeys.debug_serveEmpty)),
              subtitle: Text(context.tr(LocaleKeys.debug_serveEmptyHint)),
              value: switches.serveEmptyList,
              onChanged: controller.setServeEmptyList,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.xl,
                spacing.sm,
                spacing.xl,
                0,
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(context.tr(LocaleKeys.debug_reload)),
                  onPressed: () {
                    Navigator.of(context).pop();
                    ref.read(noticeActionsProvider).retryLoad();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
