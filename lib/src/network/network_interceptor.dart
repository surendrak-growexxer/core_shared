abstract class NetworkInterceptor {
  Future<void> onRequest(String path, Map<String, dynamic> headers) async {}

  void onResponse(dynamic response) {}

  void onError(dynamic error) {}
}
