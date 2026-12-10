import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/riverpod/retry_policy.dart';
import '../core/storage/shared_preferences_provider.dart';
import '../features/notices/data/notice_data_providers.dart';
import '../features/notices/presentation/providers/notice_dependencies.dart';
import '../features/settings/data/shared_prefs_theme_preference_repository.dart';
import '../features/settings/presentation/theme_preference_controller.dart';
import 'app.dart';

/// Supported languages. English is the fallback.
const supportedLocales = [Locale('en'), Locale('bn')];

/// Composition root: the only place that knows about every layer.
///
/// It loads async singletons (SharedPreferences, translations, date
/// symbols), then binds the abstract repositories presentation depends on to
/// their data-layer implementations.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
  final preferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      retry: noAutomaticRetry,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        noticeRepositoryProvider.overrideWith(
          (ref) => ref.watch(noticeRepositoryImplProvider),
        ),
        themePreferenceRepositoryProvider.overrideWith(
          (ref) => ref.watch(sharedPrefsThemePreferenceRepositoryProvider),
        ),
      ],
      child: EasyLocalization(
        supportedLocales: supportedLocales,
        path: 'assets/translations',
        fallbackLocale: supportedLocales.first,
        useOnlyLangCode: true,
        child: const NoticeBoardApp(),
      ),
    ),
  );
}
