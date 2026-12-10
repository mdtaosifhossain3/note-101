/// Riverpod 3 retries failed providers automatically by default. The brief
/// wants the opposite: a visible error state with an explicit Retry button.
/// Passing this to `ProviderScope(retry: ...)` turns automatic retries off.
Duration? noAutomaticRetry(int retryCount, Object error) => null;
