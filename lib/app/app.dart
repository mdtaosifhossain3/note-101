import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/locale_keys.g.dart';
import '../core/theme/app_theme.dart';
import '../core/ui/app_toast.dart';
import '../features/settings/presentation/theme_preference_controller.dart';
import 'app_router.dart';

/// Root widget: theme (light/dark), localization and routing.
class NoticeBoardApp extends ConsumerWidget {
  const NoticeBoardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themePreference = ref.watch(themePreferenceControllerProvider);

    return MaterialApp.router(
      onGenerateTitle: (_) => LocaleKeys.app_title.tr(),
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(appRouterProvider),
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themePreference.themeMode,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
    );
  }
}
