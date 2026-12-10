/// Timing knobs for the mock API.
///
/// The brief asks for a 5-second answer on loads so the skeleton is clearly
/// visible ("Keep the Mock API call enabled with a 5-second delay"). Saves
/// answer faster: they are optimistic, so the UI is already updated and only
/// a failure (rollback) is visible to the user.
class MockApiConfig {
  const MockApiConfig({
    this.loadLatency = const Duration(seconds: 5),
    this.saveLatency = const Duration(milliseconds: 600),
  });

  /// No waiting at all: used by tests.
  static const instant = MockApiConfig(
    loadLatency: Duration.zero,
    saveLatency: Duration.zero,
  );

  /// Bundled JSON the mock server is seeded from.
  static const seedAsset = 'assets/mock/notices.json';

  final Duration loadLatency;
  final Duration saveLatency;
}
