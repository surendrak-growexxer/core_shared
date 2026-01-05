import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/network/network_interceptor.dart';

class TestInterceptor extends NetworkInterceptor {
  int onRequestCount = 0;
  int onResponseCount = 0;
  int onErrorCount = 0;
  String? lastPath;
  Map<String, dynamic>? lastHeaders;
  dynamic lastResponse;
  dynamic lastError;

  @override
  void onRequest(String path, Map<String, dynamic> headers) {
    onRequestCount++;
    lastPath = path;
    lastHeaders = headers;
  }

  @override
  void onResponse(dynamic response) {
    onResponseCount++;
    lastResponse = response;
  }

  @override
  void onError(dynamic error) {
    onErrorCount++;
    lastError = error;
  }
}

void main() {
  group('NetworkInterceptor', () {
    test('can be extended', () {
      final interceptor = TestInterceptor();
      expect(interceptor, isA<NetworkInterceptor>());
    });

    test('onRequest can be overridden', () {
      final interceptor = TestInterceptor();
      interceptor.onRequest('/test', {'header': 'value'});

      expect(interceptor.onRequestCount, equals(1));
      expect(interceptor.lastPath, equals('/test'));
      expect(interceptor.lastHeaders, equals({'header': 'value'}));
    });

    test('onResponse can be overridden', () {
      final interceptor = TestInterceptor();
      interceptor.onResponse({'data': 'test'});

      expect(interceptor.onResponseCount, equals(1));
      expect(interceptor.lastResponse, equals({'data': 'test'}));
    });

    test('onError can be overridden', () {
      final interceptor = TestInterceptor();
      final error = Exception('Test error');
      interceptor.onError(error);

      expect(interceptor.onErrorCount, equals(1));
      expect(interceptor.lastError, equals(error));
    });

    test('default methods do nothing', () {
      final interceptor = TestInterceptor();
      expect(() => interceptor.onRequest('/test', {}), returnsNormally);
      expect(() => interceptor.onResponse({}), returnsNormally);
      expect(() => interceptor.onError(Exception()), returnsNormally);
    });
  });
}

