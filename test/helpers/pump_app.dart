import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/app/app.dart';
import 'package:notice_board/core/riverpod/retry_policy.dart';
import 'package:notice_board/core/time/clock.dart';
import 'package:notice_board/core/ui/link_opener.dart';
import 'package:notice_board/features/notices/presentation/providers/notice_dependencies.dart';
import 'package:notice_board/features/settings/domain/app_theme_preference.dart';
import 'package:notice_board/features/settings/domain/theme_preference_repository.dart';
import 'package:notice_board/features/settings/presentation/theme_preference_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_notice_repository.dart';

/// Reads translation files straight from disk, so widget tests do not depend
/// on the asset bundle. (Not a SynchronousFuture: easy_localization combines
/// loaders with Future.wait, which drops synchronous results.)
class _DiskAssetLoader extends AssetLoader {
  const _DiskAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) {
    final file = File('$path/${locale.languageCode}.json');
    return Future.value(
      jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
    );
  }
}

class _MemoryThemeRepository implements ThemePreferenceRepository {
  AppThemePreference value = AppThemePreference.light;

  @override
  AppThemePreference load() => value;

  @override
  Future<void> save(AppThemePreference preference) async => value = preference;
}

class FakeLinkOpener implements LinkOpener {
  final List<Uri> opened = [];

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return true;
  }
}

/// Fixed "now" for widget tests: one hour after the fake notices' time.
final testNow = DateTime.utc(2026, 1, 15, 11);

/// Pumps the whole app with a fake repository, in [locale].
Future<void> pumpNoticeApp(
  WidgetTester tester, {
  required FakeNoticeRepository repository,
  Locale locale = const Locale('en'),
}) async {
  SharedPreferences.setMockInitialValues({});
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();

  await tester.pumpWidget(_app(repository, locale));
  await tester.pump();
}

Widget _app(FakeNoticeRepository repository, Locale locale) => ProviderScope(
  retry: noAutomaticRetry,
  overrides: [
    noticeRepositoryProvider.overrideWithValue(repository),
    themePreferenceRepositoryProvider.overrideWithValue(
      _MemoryThemeRepository(),
    ),
    linkOpenerProvider.overrideWithValue(FakeLinkOpener()),
    clockProvider.overrideWithValue(() => testNow),
  ],
  child: EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('bn')],
    path: 'assets/translations',
    assetLoader: const _DiskAssetLoader(),
    startLocale: locale,
    fallbackLocale: const Locale('en'),
    useOnlyLangCode: true,
    saveLocale: false,
    child: const NoticeBoardApp(),
  ),
);
