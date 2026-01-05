abstract class NetworkInterceptor {
  void onRequest(String path, Map<String, dynamic> headers) {}

  void onResponse(dynamic response) {}

  void onError(dynamic error) {}
}
