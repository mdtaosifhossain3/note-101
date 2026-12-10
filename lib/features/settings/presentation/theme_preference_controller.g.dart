// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_preference_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Overridden in bootstrap with the data implementation (same pattern as
/// the notices repository: presentation never imports data).

@ProviderFor(themePreferenceRepository)
final themePreferenceRepositoryProvider = ThemePreferenceRepositoryProvider._();

/// Overridden in bootstrap with the data implementation (same pattern as
/// the notices repository: presentation never imports data).

final class ThemePreferenceRepositoryProvider
    extends
        $FunctionalProvider<
          ThemePreferenceRepository,
          ThemePreferenceRepository,
          ThemePreferenceRepository
        >
    with $Provider<ThemePreferenceRepository> {
  /// Overridden in bootstrap with the data implementation (same pattern as
  /// the notices repository: presentation never imports data).
  ThemePreferenceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themePreferenceRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themePreferenceRepositoryHash();

  @$internal
  @override
  $ProviderElement<ThemePreferenceRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ThemePreferenceRepository create(Ref ref) {
    return themePreferenceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemePreferenceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemePreferenceRepository>(value),
    );
  }
}

String _$themePreferenceRepositoryHash() =>
    r'19b43f74c0a100e674e884bc514f97241028e556';

/// The current theme choice; changes apply instantly and are saved.

@ProviderFor(ThemePreferenceController)
final themePreferenceControllerProvider = ThemePreferenceControllerProvider._();

/// The current theme choice; changes apply instantly and are saved.
final class ThemePreferenceControllerProvider
    extends $NotifierProvider<ThemePreferenceController, AppThemePreference> {
  /// The current theme choice; changes apply instantly and are saved.
  ThemePreferenceControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themePreferenceControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themePreferenceControllerHash();

  @$internal
  @override
  ThemePreferenceController create() => ThemePreferenceController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppThemePreference value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppThemePreference>(value),
    );
  }
}

String _$themePreferenceControllerHash() =>
    r'7d4a8a25c0bdcf9ac59c9a4dd497e45ced7bcbeb';

/// The current theme choice; changes apply instantly and are saved.

abstract class _$ThemePreferenceController
    extends $Notifier<AppThemePreference> {
  AppThemePreference build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppThemePreference, AppThemePreference>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppThemePreference, AppThemePreference>,
              AppThemePreference,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
