class NetworkConfig {
  final String baseUrl;
  final Duration timeout;

  const NetworkConfig({
    required this.baseUrl,
    this.timeout = const Duration(seconds: 60),
  });
}
