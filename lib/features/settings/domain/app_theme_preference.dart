/// The user's theme choice. A domain type, so the domain does not depend on
/// Flutter's `ThemeMode`.
enum AppThemePreference {
  system,
  light,
  dark;

  static AppThemePreference fromName(String? name) => AppThemePreference.values
      .firstWhere((p) => p.name == name, orElse: () => system);
}
