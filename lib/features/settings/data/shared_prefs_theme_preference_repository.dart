import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/app_theme_preference.dart';
import '../domain/theme_preference_repository.dart';

part 'shared_prefs_theme_preference_repository.g.dart';

/// [ThemePreferenceRepository] backed by SharedPreferences.
class SharedPrefsThemePreferenceRepository
    implements ThemePreferenceRepository {
  const SharedPrefsThemePreferenceRepository(this._prefs);

  static const _key = 'settings.theme_preference';

  final SharedPreferences _prefs;

  @override
  AppThemePreference load() =>
      AppThemePreference.fromName(_prefs.getString(_key));

  @override
  Future<void> save(AppThemePreference preference) =>
      _prefs.setString(_key, preference.name);
}

@Riverpod(keepAlive: true)
ThemePreferenceRepository sharedPrefsThemePreferenceRepository(Ref ref) =>
    SharedPrefsThemePreferenceRepository(ref.watch(sharedPreferencesProvider));
