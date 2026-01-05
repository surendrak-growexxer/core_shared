abstract class NetworkEngine {
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? headers,
  });

  Future<dynamic> post(
    String path, {
    dynamic body,
    Map<String, dynamic>? headers,
  });

  Future<dynamic> put(
    String path, {
    dynamic body,
    Map<String, dynamic>? headers,
  });

  Future<dynamic> delete(
    String path, {
    dynamic body,
    Map<String, dynamic>? headers,
  });
}
