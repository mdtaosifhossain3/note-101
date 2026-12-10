/// Failures the app knows how to talk about.
///
/// Raw exceptions (Dio, platform, parsing) never leave the data layer: they are
/// translated into one of these, and the presentation layer turns them into a
/// friendly, localized message. This is what keeps "no raw error" true.
sealed class AppFailure implements Exception {
  const AppFailure();
}

/// The device is offline or the request timed out.
final class NetworkFailure extends AppFailure {
  const NetworkFailure();

  @override
  String toString() => 'NetworkFailure()';
}

/// The server answered, but not with success (4xx / 5xx).
final class ServerFailure extends AppFailure {
  const ServerFailure({this.statusCode});

  /// HTTP status code, when the server sent one.
  final int? statusCode;

  @override
  String toString() => 'ServerFailure(statusCode: $statusCode)';
}

/// Anything we did not expect (bad payload, programming error, ...).
final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure([this.cause]);

  /// Original error, kept for logging only. Never shown to the user.
  final Object? cause;

  @override
  String toString() => 'UnexpectedFailure($cause)';
}
