import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'mock_failure_plan.dart';

part 'debug_switches_controller.freezed.dart';
part 'debug_switches_controller.g.dart';

/// Immutable snapshot of the debug switches, rendered by the debug sheet.
@freezed
abstract class DebugSwitches with _$DebugSwitches {
  const factory DebugSwitches({
    @Default(false) bool failNextLoad,
    @Default(false) bool failNextSave,
    @Default(false) bool serveEmptyList,
  }) = _DebugSwitches;
}

/// Holds the debug switches and implements [MockFailurePlan] for the mock API.
///
/// "Fail next ..." switches are one-shot: reading them through
/// [takeLoadFailure] / [takeSaveFailure] flips them back off, which the debug
/// sheet reflects immediately.
@Riverpod(keepAlive: true)
class DebugSwitchesController extends _$DebugSwitchesController
    implements MockFailurePlan {
  @override
  DebugSwitches build() => const DebugSwitches();

  void setFailNextLoad(bool value) =>
      state = state.copyWith(failNextLoad: value);

  void setFailNextSave(bool value) =>
      state = state.copyWith(failNextSave: value);

  void setServeEmptyList(bool value) =>
      state = state.copyWith(serveEmptyList: value);

  @override
  bool takeLoadFailure() {
    if (!state.failNextLoad) return false;
    state = state.copyWith(failNextLoad: false);
    return true;
  }

  @override
  bool takeSaveFailure() {
    if (!state.failNextSave) return false;
    state = state.copyWith(failNextSave: false);
    return true;
  }

  @override
  bool get serveEmptyList => state.serveEmptyList;
}
