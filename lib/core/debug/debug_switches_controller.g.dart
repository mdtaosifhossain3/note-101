// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debug_switches_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the debug switches and implements [MockFailurePlan] for the mock API.
///
/// "Fail next ..." switches are one-shot: reading them through
/// [takeLoadFailure] / [takeSaveFailure] flips them back off, which the debug
/// sheet reflects immediately.

@ProviderFor(DebugSwitchesController)
final debugSwitchesControllerProvider = DebugSwitchesControllerProvider._();

/// Holds the debug switches and implements [MockFailurePlan] for the mock API.
///
/// "Fail next ..." switches are one-shot: reading them through
/// [takeLoadFailure] / [takeSaveFailure] flips them back off, which the debug
/// sheet reflects immediately.
final class DebugSwitchesControllerProvider
    extends $NotifierProvider<DebugSwitchesController, DebugSwitches> {
  /// Holds the debug switches and implements [MockFailurePlan] for the mock API.
  ///
  /// "Fail next ..." switches are one-shot: reading them through
  /// [takeLoadFailure] / [takeSaveFailure] flips them back off, which the debug
  /// sheet reflects immediately.
  DebugSwitchesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'debugSwitchesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$debugSwitchesControllerHash();

  @$internal
  @override
  DebugSwitchesController create() => DebugSwitchesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DebugSwitches value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DebugSwitches>(value),
    );
  }
}

String _$debugSwitchesControllerHash() =>
    r'933b29738b77af48abb94e7ecb4e338d77ce7530';

/// Holds the debug switches and implements [MockFailurePlan] for the mock API.
///
/// "Fail next ..." switches are one-shot: reading them through
/// [takeLoadFailure] / [takeSaveFailure] flips them back off, which the debug
/// sheet reflects immediately.

abstract class _$DebugSwitchesController extends $Notifier<DebugSwitches> {
  DebugSwitches build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DebugSwitches, DebugSwitches>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DebugSwitches, DebugSwitches>,
              DebugSwitches,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
