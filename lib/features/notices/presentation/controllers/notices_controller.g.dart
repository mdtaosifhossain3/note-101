// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the notice list and every change to its read state.
///
/// Optimistic updates: the UI changes first, the save runs second, and a
/// failed save rolls back exactly what it changed.
///
/// Double-tap protection: [_pending] holds every notice with a save in
/// flight; further actions on it are ignored until that save settles.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Owns the notice list and every change to its read state.
///
/// Optimistic updates: the UI changes first, the save runs second, and a
/// failed save rolls back exactly what it changed.
///
/// Double-tap protection: [_pending] holds every notice with a save in
/// flight; further actions on it are ignored until that save settles.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, List<Notice>> {
  /// Owns the notice list and every change to its read state.
  ///
  /// Optimistic updates: the UI changes first, the save runs second, and a
  /// failed save rolls back exactly what it changed.
  ///
  /// Double-tap protection: [_pending] holds every notice with a save in
  /// flight; further actions on it are ignored until that save settles.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'6d2963b70dbbb1ddaf32deff6f59b446778a3c2a';

/// Owns the notice list and every change to its read state.
///
/// Optimistic updates: the UI changes first, the save runs second, and a
/// failed save rolls back exactly what it changed.
///
/// Double-tap protection: [_pending] holds every notice with a save in
/// flight; further actions on it are ignored until that save settles.

abstract class _$NoticesController extends $AsyncNotifier<List<Notice>> {
  FutureOr<List<Notice>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Notice>>, List<Notice>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Notice>>, List<Notice>>,
              AsyncValue<List<Notice>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
