import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/app_theme_preference.dart';
import '../domain/theme_preference_repository.dart';

part 'theme_preference_controller.g.dart';

/// Overridden in bootstrap with the data implementation (same pattern as
/// the notices repository: presentation never imports data).
@Riverpod(keepAlive: true)
ThemePreferenceRepository themePreferenceRepository(Ref ref) =>
    throw UnimplementedError(
      'themePreferenceRepositoryProvider must be overridden in bootstrap().',
    );

/// The current theme choice; changes apply instantly and are saved.
@Riverpod(keepAlive: true)
class ThemePreferenceController extends _$ThemePreferenceController {
  @override
  AppThemePreference build() =>
      ref.watch(themePreferenceRepositoryProvider).load();

  Future<void> select(AppThemePreference preference) async {
    state = preference;
    await ref.read(themePreferenceRepositoryProvider).save(preference);
  }
}

/// Maps the domain preference to Flutter's [ThemeMode].
extension AppThemePreferenceX on AppThemePreference {
  ThemeMode get themeMode => switch (this) {
    AppThemePreference.system => ThemeMode.system,
    AppThemePreference.light => ThemeMode.light,
    AppThemePreference.dark => ThemeMode.dark,
  };
}
