/// What the mock API should do differently on its next call.
///
/// The brief asks for "no random errors: a small debug switch makes the next
/// load or save fail once". The mock adapter (data layer) depends on this
/// abstraction; the debug sheet (presentation layer) drives the concrete
/// implementation. Neither layer knows about the other.
abstract interface class MockFailurePlan {
  /// Returns `true` once if the next load should fail, then resets itself.
  bool takeLoadFailure();

  /// Returns `true` once if the next save should fail, then resets itself.
  bool takeSaveFailure();

  /// While `true`, the mock API answers `GET /notices` with an empty list.
  bool get serveEmptyList;
}
