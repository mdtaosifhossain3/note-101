import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity_checker.g.dart';

/// Answers "is the device online?".
///
/// The mock API consults it so that switching the phone to airplane mode
/// really produces the error state, exactly as the brief describes.
abstract interface class ConnectivityChecker {
  Future<bool> get isOnline;
}

/// [ConnectivityChecker] backed by `connectivity_plus`.
class ConnectivityPlusChecker implements ConnectivityChecker {
  ConnectivityPlusChecker([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> get isOnline async {
    final results = await _connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }
}

@Riverpod(keepAlive: true)
ConnectivityChecker connectivityChecker(Ref ref) => ConnectivityPlusChecker();
