import 'app_theme_preference.dart';

/// Remembers the user's theme choice across restarts.
abstract interface class ThemePreferenceRepository {
  AppThemePreference load();

  Future<void> save(AppThemePreference preference);
}
