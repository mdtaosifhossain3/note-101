// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_prefs_theme_preference_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sharedPrefsThemePreferenceRepository)
final sharedPrefsThemePreferenceRepositoryProvider =
    SharedPrefsThemePreferenceRepositoryProvider._();

final class SharedPrefsThemePreferenceRepositoryProvider
    extends
        $FunctionalProvider<
          ThemePreferenceRepository,
          ThemePreferenceRepository,
          ThemePreferenceRepository
        >
    with $Provider<ThemePreferenceRepository> {
  SharedPrefsThemePreferenceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPrefsThemePreferenceRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$sharedPrefsThemePreferenceRepositoryHash();

  @$internal
  @override
  $ProviderElement<ThemePreferenceRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ThemePreferenceRepository create(Ref ref) {
    return sharedPrefsThemePreferenceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemePreferenceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemePreferenceRepository>(value),
    );
  }
}

String _$sharedPrefsThemePreferenceRepositoryHash() =>
    r'20078d57529038ef73003d543f3147a87d3dd030';
