import '../error/app_failure.dart';

/// A tiny Result type: an operation either succeeds with a [T] or fails with
/// an [AppFailure].
///
/// Repositories return a Result instead of throwing, so callers must handle
/// the failure path explicitly (Dart 3 exhaustive `switch` enforces it).
sealed class Result<T> {
  const Result();

  /// Convenience flag for call sites that only care about success.
  bool get isOk => this is Ok<T>;
}

/// Successful outcome carrying [value].
final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

/// Failed outcome carrying a typed [failure].
final class Err<T> extends Result<T> {
  const Err(this.failure);

  final AppFailure failure;
}
