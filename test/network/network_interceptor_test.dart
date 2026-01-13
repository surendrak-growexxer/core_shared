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
  Future<void> onRequest(String path, Map<String, dynamic> headers) async {
    onRequestCount++;
    lastPath = path;
    lastHeaders = headers;
    // Modify headers to test interceptor functionality
    headers['X-Test-Header'] = 'intercepted';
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

class MinimalInterceptor extends NetworkInterceptor {
  // Uses default implementations
}

class HeaderModifyingInterceptor extends NetworkInterceptor {
  final String headerKey;
  final String headerValue;

  HeaderModifyingInterceptor(this.headerKey, this.headerValue);

  @override
  Future<void> onRequest(String path, Map<String, dynamic> headers) async {
    headers[headerKey] = headerValue;
  }
}

class LoggingInterceptor extends NetworkInterceptor {
  final List<String> logs = [];

  @override
  Future<void> onRequest(String path, Map<String, dynamic> headers) async {
    logs.add('REQUEST: $path');
  }

  @override
  void onResponse(dynamic response) {
    logs.add('RESPONSE: $response');
  }

  @override
  void onError(dynamic error) {
    logs.add('ERROR: $error');
  }
}

void main() {
  group('NetworkInterceptor', () {
    test('can be extended', () {
      final interceptor = TestInterceptor();
      expect(interceptor, isA<NetworkInterceptor>());
    });

    test('onRequest can be overridden and modifies headers', () {
      final interceptor = TestInterceptor();
      final headers = {'original': 'value'};
      
      interceptor.onRequest('/test', headers);

      expect(interceptor.onRequestCount, equals(1));
      expect(interceptor.lastPath, equals('/test'));
      expect(interceptor.lastHeaders, equals(headers));
      expect(headers['X-Test-Header'], equals('intercepted'));
    });

    test('onRequest handles empty headers map', () {
      final interceptor = TestInterceptor();
      final headers = <String, dynamic>{};
      
      interceptor.onRequest('/test', headers);

      expect(interceptor.onRequestCount, equals(1));
      expect(headers['X-Test-Header'], equals('intercepted'));
    });

    test('onRequest can handle complex paths', () {
      final interceptor = TestInterceptor();
      final complexPath = '/api/v1/users/123/posts?page=1&limit=10';
      
      interceptor.onRequest(complexPath, {});

      expect(interceptor.lastPath, equals(complexPath));
    });

    test('onResponse can be overridden with different response types', () {
      final interceptor = TestInterceptor();
      
      // Test with Map response
      interceptor.onResponse({'data': 'test'});
      expect(interceptor.onResponseCount, equals(1));
      expect(interceptor.lastResponse, equals({'data': 'test'}));
      
      // Test with List response
      interceptor.onResponse([1, 2, 3]);
      expect(interceptor.onResponseCount, equals(2));
      expect(interceptor.lastResponse, equals([1, 2, 3]));
      
      // Test with String response
      interceptor.onResponse('string response');
      expect(interceptor.onResponseCount, equals(3));
      expect(interceptor.lastResponse, equals('string response'));
      
      // Test with null response
      interceptor.onResponse(null);
      expect(interceptor.onResponseCount, equals(4));
      expect(interceptor.lastResponse, isNull);
    });

    test('onError can be overridden with different error types', () {
      final interceptor = TestInterceptor();
      
      // Test with Exception
      final exception = Exception('Test error');
      interceptor.onError(exception);
      expect(interceptor.onErrorCount, equals(1));
      expect(interceptor.lastError, equals(exception));
      
      // Test with String error
      interceptor.onError('String error');
      expect(interceptor.onErrorCount, equals(2));
      expect(interceptor.lastError, equals('String error'));
      
      // Test with custom error object
      final customError = {'code': 500, 'message': 'Server error'};
      interceptor.onError(customError);
      expect(interceptor.onErrorCount, equals(3));
      expect(interceptor.lastError, equals(customError));
    });

    test('default methods do nothing and return normally', () {
      final interceptor = MinimalInterceptor();
      
      expect(() => interceptor.onRequest('/test', {}), returnsNormally);
      expect(() => interceptor.onResponse({}), returnsNormally);
      expect(() => interceptor.onError(Exception()), returnsNormally);
    });

    test('multiple interceptors can be chained', () {
      final interceptor1 = HeaderModifyingInterceptor('X-First', 'first');
      final interceptor2 = HeaderModifyingInterceptor('X-Second', 'second');
      final headers = <String, dynamic>{};
      
      interceptor1.onRequest('/test', headers);
      interceptor2.onRequest('/test', headers);
      
      expect(headers['X-First'], equals('first'));
      expect(headers['X-Second'], equals('second'));
    });

    test('interceptor can log all lifecycle events', () {
      final interceptor = LoggingInterceptor();
      
      interceptor.onRequest('/api/test', {'auth': 'token'});
      interceptor.onResponse({'success': true});
      interceptor.onError(Exception('Network error'));
      
      expect(interceptor.logs.length, equals(3));
      expect(interceptor.logs[0], equals('REQUEST: /api/test'));
      expect(interceptor.logs[1], equals('RESPONSE: {success: true}'));
      expect(interceptor.logs[2], contains('ERROR: Exception: Network error'));
    });

    test('interceptor handles concurrent calls', () {
      final interceptor = TestInterceptor();
      
      // Simulate concurrent requests
      interceptor.onRequest('/test1', {'id': '1'});
      interceptor.onRequest('/test2', {'id': '2'});
      interceptor.onResponse({'result': 'test1'});
      interceptor.onResponse({'result': 'test2'});
      
      expect(interceptor.onRequestCount, equals(2));
      expect(interceptor.onResponseCount, equals(2));
      // Last call should be stored
      expect(interceptor.lastPath, equals('/test2'));
      expect(interceptor.lastResponse, equals({'result': 'test2'}));
    });

    test('interceptor can modify headers with complex values', () {
      final interceptor = TestInterceptor();
      final headers = {
        'Authorization': 'Bearer token123',
        'Content-Type': 'application/json',
        'X-Custom-Id': 12345,
        'X-Debug': true,
      };
      
      interceptor.onRequest('/complex', headers);
      
      expect(headers['X-Test-Header'], equals('intercepted'));
      expect(headers['Authorization'], equals('Bearer token123'));
      expect(headers['X-Custom-Id'], equals(12345));
      expect(headers['X-Debug'], equals(true));
    });

    test('interceptor state is preserved across calls', () {
      final interceptor = TestInterceptor();
      
      // First call
      interceptor.onRequest('/first', {'header1': 'value1'});
      expect(interceptor.onRequestCount, equals(1));
      
      // Second call
      interceptor.onRequest('/second', {'header2': 'value2'});
      expect(interceptor.onRequestCount, equals(2));
      
      // State should reflect the last call
      expect(interceptor.lastPath, equals('/second'));
      expect(interceptor.lastHeaders, equals({'header2': 'value2', 'X-Test-Header': 'intercepted'}));
    });
  });
}

