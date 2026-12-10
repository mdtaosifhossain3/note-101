import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// Source of "now". Injected so time-based logic (relative timestamps, mock
/// data rebasing) is deterministic in tests.
typedef Clock = DateTime Function();

/// App-wide clock. Tests override it with a fixed time.
@Riverpod(keepAlive: true)
Clock clock(Ref ref) => DateTime.now;
