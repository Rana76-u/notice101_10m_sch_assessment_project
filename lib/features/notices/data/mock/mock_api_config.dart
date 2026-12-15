class MockApiConfig {
  const MockApiConfig({
    this.getDelay = const Duration(seconds: 5),
    this.postDelay = const Duration(milliseconds: 500),
  });

  final Duration getDelay;
  final Duration postDelay;
}
