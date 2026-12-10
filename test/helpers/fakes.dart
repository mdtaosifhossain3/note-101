import 'package:notice_board/core/debug/mock_failure_plan.dart';
import 'package:notice_board/core/network/connectivity_checker.dart';

/// Connectivity that tests can flip on and off.
class FakeConnectivityChecker implements ConnectivityChecker {
  FakeConnectivityChecker({this.online = true});

  bool online;

  @override
  Future<bool> get isOnline async => online;
}

/// A [MockFailurePlan] whose switches tests set directly.
class FakeFailurePlan implements MockFailurePlan {
  bool failNextLoad = false;
  bool failNextSave = false;

  @override
  bool serveEmptyList = false;

  @override
  bool takeLoadFailure() {
    final fail = failNextLoad;
    failNextLoad = false;
    return fail;
  }

  @override
  bool takeSaveFailure() {
    final fail = failNextSave;
    failNextSave = false;
    return fail;
  }
}
