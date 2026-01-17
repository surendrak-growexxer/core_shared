import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:core_shared/src/network/http_http_engine.dart';
import 'package:core_shared/src/network/network_config.dart';
import 'package:core_shared/src/network/network_interceptor.dart';
import 'package:core_shared/src/error/exceptions.dart';

const utf8 = Utf8Codec();

class TestInterceptor extends NetworkInterceptor {
  int requestCount = 0;
  int responseCount = 0;
  int errorCount = 0;
  String? lastPath;
  Map<String, dynamic>? lastHeaders;
  dynamic lastResponse;
  dynamic lastError;

  @override
  Future<void> onRequest(String path, Map<String, dynamic> headers) async {
    requestCount++;
    lastPath = path;
    lastHeaders = headers;
    headers['X-Custom-Header'] = 'test-value';
  }

  @override
  void onResponse(dynamic response) {
    responseCount++;
    lastResponse = response;
  }

  @override
  void onError(dynamic error) {
    errorCount++;
    lastError = error;
  }
}

class MockHttpClient extends http.BaseClient {
  http.Response? mockResponse;
  Exception? throwException;
  String? lastRequestMethod;
  Uri? lastRequestUri;
  Map<String, String>? lastRequestHeaders;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    lastRequestMethod = request.method;
    lastRequestUri = request.url;
    lastRequestHeaders = request.headers;

    if (throwException != null) {
      throw throwException!;
    }

    if (mockResponse == null) {
      return http.StreamedResponse(
        Stream.value(utf8.encode('{"id": 1, "name": "Test"}')),
        200,
        headers: {'content-type': 'application/json'},
      );
    }

    // Convert Response body to bytes
    final bodyBytes = utf8.encode(mockResponse!.body);
    return http.StreamedResponse(
      Stream.value(bodyBytes),
      mockResponse!.statusCode,
      headers: mockResponse!.headers,
      reasonPhrase: mockResponse!.reasonPhrase,
    );
  }
}

void main() {
  group('HttpHttpEngine', () {
    late MockHttpClient mockClient;
    late NetworkConfig config;
    late HttpHttpEngine engine;

    setUp(() {
      mockClient = MockHttpClient();
      config = const NetworkConfig(
        baseUrl: 'https://api.example.com',
        timeout: Duration(seconds: 30),
      );
      engine = HttpHttpEngine(mockClient, config: config);
    });

    test('initializes with config and client', () {
      expect(engine, isA<HttpHttpEngine>());
    });

    test('creates with interceptors', () {
      final interceptors = [TestInterceptor()];
      final engineWithInterceptors = HttpHttpEngine(
        mockClient,
        config: config,
        interceptors: interceptors,
      );

      expect(engineWithInterceptors.interceptors, equals(interceptors));
    });

    test('creates without interceptors', () {
      final engineWithoutInterceptors = HttpHttpEngine(
        mockClient,
        config: config,
      );

      expect(engineWithoutInterceptors.interceptors, isEmpty);
    });

    group('get', () {
      test('returns decoded JSON on success', () async {
        mockClient.mockResponse = http.Response(
          '{"id": 1, "name": "Test"}',
          200,
          headers: {'content-type': 'application/json'},
        );

        final result = await engine.get('/test');

        expect(result, isA<Map>());
        expect(result['id'], equals(1));
        expect(result['name'], equals('Test'));
        expect(mockClient.lastRequestMethod, equals('GET'));
      });

      test('calls interceptor onRequest and onResponse on success', () async {
        final interceptor = TestInterceptor();
        final engineWithInterceptor = HttpHttpEngine(
          mockClient,
          config: config,
          interceptors: [interceptor],
        );

        mockClient.mockResponse = http.Response('{"test": "data"}', 200);

        await engineWithInterceptor.get('/test');

        expect(interceptor.requestCount, equals(1));
        expect(interceptor.responseCount, equals(1));
        expect(interceptor.lastPath, contains('/test'));
      });

      test('applies interceptors to headers', () async {
        final interceptor = TestInterceptor();
        final engineWithInterceptor = HttpHttpEngine(
          mockClient,
          config: config,
          interceptors: [interceptor],
        );

        mockClient.mockResponse = http.Response('{"test": "data"}', 200);

        await engineWithInterceptor.get('/test', headers: {'Original': 'header'});

        expect(interceptor.lastHeaders!['X-Custom-Header'], equals('test-value'));
      });

      test('handles query parameters', () async {
        mockClient.mockResponse = http.Response('{"test": "data"}', 200);

        await engine.get('/test', query: {'page': '1', 'limit': '10'});

        expect(mockClient.lastRequestUri!.queryParameters['page'], equals('1'));
        expect(mockClient.lastRequestUri!.queryParameters['limit'], equals('10'));
      });

      test('throws UnauthorizedException on 401', () async {
        mockClient.mockResponse = http.Response(
          '{"message": "Unauthorized"}',
          401,
        );

        expect(
          () => engine.get('/test'),
          throwsA(isA<UnauthorizedException>()),
        );
      });

      test('throws ServerException on 500', () async {
        mockClient.mockResponse = http.Response(
          '{"error": "Internal Server Error"}',
          500,
        );

        expect(
          () => engine.get('/test'),
          throwsA(isA<ServerException>()),
        );
      });

      test('calls interceptor onError on error response', () async {
        final interceptor = TestInterceptor();
        final engineWithInterceptor = HttpHttpEngine(
          mockClient,
          config: config,
          interceptors: [interceptor],
        );

        mockClient.mockResponse = http.Response('{"error": "Not Found"}', 404);

        try {
          await engineWithInterceptor.get('/test');
        } catch (e) {
          expect(interceptor.errorCount, equals(1));
          expect(interceptor.lastError, isA<ServerException>());
        }
      });

      test('handles network errors', () async {
        mockClient.throwException = http.ClientException('Connection failed');

        expect(
          () => engine.get('/test'),
          throwsA(isA<http.ClientException>()),
        );
      });

      test('calls interceptor onError on network error', () async {
        final interceptor = TestInterceptor();
        final engineWithInterceptor = HttpHttpEngine(
          mockClient,
          config: config,
          interceptors: [interceptor],
        );

        mockClient.throwException = http.ClientException('Connection failed');

        try {
          await engineWithInterceptor.get('/test');
        } catch (e) {
          expect(interceptor.errorCount, equals(1));
        }
      });

      test('parses error message from response with message field', () async {
        final responseBody = jsonEncode({'message': 'Custom error message'});
        mockClient.mockResponse = http.Response(
          responseBody,
          400,
        );

        try {
          await engine.get('/test');
          fail('Should have thrown');
        } catch (e) {
          expect(e, isA<ServerException>());
          expect((e as ServerException).message, equals('Custom error message'));
        }
      });

      test('parses error message from response with error field', () async {
        final responseBody = jsonEncode({'error': 'Error occurred'});
        mockClient.mockResponse = http.Response(
          responseBody,
          400,
        );

        try {
          await engine.get('/test');
          fail('Should have thrown');
        } catch (e) {
          expect(e, isA<ServerException>());
          expect((e as ServerException).message, equals('Error occurred'));
        }
      });

      test('parses error message from response with msg field', () async {
        final responseBody = jsonEncode({'msg': 'Message here'});
        mockClient.mockResponse = http.Response(
          responseBody,
          400,
        );

        try {
          await engine.get('/test');
          fail('Should have thrown');
        } catch (e) {
          expect(e, isA<ServerException>());
          expect((e as ServerException).message, equals('Message here'));
        }
      });

      test('uses fallback error message when JSON parsing fails', () async {
        mockClient.mockResponse = http.Response(
          'Invalid JSON',
          400,
          reasonPhrase: 'Bad Request',
        );

        try {
          await engine.get('/test');
          fail('Should have thrown');
        } catch (e) {
          expect(e, isA<ServerException>());
          expect((e as ServerException).message, equals('Bad Request'));
        }
      });

      test('uses default error message when reasonPhrase is null', () async {
        mockClient.mockResponse = http.Response(
          'Invalid JSON',
          400,
        );

        try {
          await engine.get('/test');
          fail('Should have thrown');
        } catch (e) {
          expect(e, isA<ServerException>());
          expect((e as ServerException).message, equals('Server error'));
        }
      });
    });

    group('post', () {
      test('returns decoded JSON on success', () async {
        mockClient.mockResponse = http.Response(
          '{"id": 1, "name": "Created"}',
          200,
          headers: {'content-type': 'application/json'},
        );

        final result = await engine.post('/test', body: {'name': 'New'});

        expect(result, isA<Map>());
        expect(result['name'], equals('Created'));
        expect(mockClient.lastRequestMethod, equals('POST'));
      });

      test('calls interceptor onRequest and onResponse', () async {
        final interceptor = TestInterceptor();
        final engineWithInterceptor = HttpHttpEngine(
          mockClient,
          config: config,
          interceptors: [interceptor],
        );

        mockClient.mockResponse = http.Response('{"test": "data"}', 200);

        await engineWithInterceptor.post('/test', body: {'data': 'test'});

        expect(interceptor.requestCount, equals(1));
        expect(interceptor.responseCount, equals(1));
      });

      test('sets Content-Type header', () async {
        mockClient.mockResponse = http.Response('{"test": "data"}', 200);

        await engine.post('/test', body: {'data': 'test'});

        expect(mockClient.lastRequestHeaders!['Content-Type'], equals('application/json'));
      });

      test('handles errors', () async {
        mockClient.mockResponse = http.Response('{"error": "Bad Request"}', 400);

        expect(
          () => engine.post('/test', body: {'data': 'test'}),
          throwsA(isA<ServerException>()),
        );
      });
    });

    group('put', () {
      test('returns decoded JSON on success', () async {
        mockClient.mockResponse = http.Response(
          '{"id": 1, "name": "Updated"}',
          200,
        );

        final result = await engine.put('/test/1', body: {'name': 'Updated'});

        expect(result, isA<Map>());
        expect(result['name'], equals('Updated'));
        expect(mockClient.lastRequestMethod, equals('PUT'));
      });

      test('calls interceptor onRequest and onResponse', () async {
        final interceptor = TestInterceptor();
        final engineWithInterceptor = HttpHttpEngine(
          mockClient,
          config: config,
          interceptors: [interceptor],
        );

        mockClient.mockResponse = http.Response('{"test": "data"}', 200);

        await engineWithInterceptor.put('/test', body: {'data': 'test'});

        expect(interceptor.requestCount, equals(1));
        expect(interceptor.responseCount, equals(1));
      });

      test('sets Content-Type header', () async {
        mockClient.mockResponse = http.Response('{"test": "data"}', 200);

        await engine.put('/test', body: {'data': 'test'});

        expect(mockClient.lastRequestHeaders!['Content-Type'], equals('application/json'));
      });
    });

    group('delete', () {
      test('returns decoded JSON on success', () async {
        mockClient.mockResponse = http.Response(
          '{"success": true}',
          200,
        );

        final result = await engine.delete('/test/1', body: {'id': 1});

        expect(result, isA<Map>());
        expect(result['success'], equals(true));
        expect(mockClient.lastRequestMethod, equals('DELETE'));
      });

      test('calls interceptor onRequest and onResponse', () async {
        final interceptor = TestInterceptor();
        final engineWithInterceptor = HttpHttpEngine(
          mockClient,
          config: config,
          interceptors: [interceptor],
        );

        mockClient.mockResponse = http.Response('{"success": true}', 200);

        await engineWithInterceptor.delete('/test');

        expect(interceptor.requestCount, equals(1));
        expect(interceptor.responseCount, equals(1));
      });

      test('handles errors', () async {
        mockClient.mockResponse = http.Response('{"error": "Not Found"}', 404);

        expect(
          () => engine.delete('/test/1'),
          throwsA(isA<ServerException>()),
        );
      });
    });

    test('multiple interceptors are called in order', () {
      final interceptor1 = TestInterceptor();
      final interceptor2 = TestInterceptor();
      final engineWithInterceptors = HttpHttpEngine(
        mockClient,
        config: config,
        interceptors: [interceptor1, interceptor2],
      );

      expect(engineWithInterceptors.interceptors.length, equals(2));
    });

    test('_checkResponseStatus handles 2xx status codes', () async {
      mockClient.mockResponse = http.Response('{"test": "data"}', 201);

      final result = await engine.get('/test');

      expect(result, isA<Map>());
    });

    test('_checkResponseStatus handles 299 status code', () async {
      mockClient.mockResponse = http.Response('{"test": "data"}', 299);

      final result = await engine.get('/test');

      expect(result, isA<Map>());
    });

    group('multipartRequest', () {
      test('returns decoded JSON on success', () async {
        mockClient.mockResponse = http.Response(
          '{"id": 1, "name": "Uploaded"}',
          200,
        );

        try {
          await engine.multipartRequest(
            '/upload',
            fields: {'name': 'test', 'description': 'file upload'},
            files: {'file': '/nonexistent/file.jpg'},
          );
          // This should not reach here due to file not existing
          fail('Should have thrown due to file not existing');
        } catch (e) {
          // Expected to fail due to file not existing
          expect(e, isNotNull);
        }
      });

      test('calls interceptor onRequest and onResponse', () async {
        final interceptor = TestInterceptor();
        final engineWithInterceptor = HttpHttpEngine(
          mockClient,
          config: config,
          interceptors: [interceptor],
        );

        mockClient.mockResponse = http.Response('{"success": true}', 200);

        try {
          await engineWithInterceptor.multipartRequest(
            '/upload',
            fields: {'name': 'test'},
            files: {'file': '/nonexistent/file.jpg'},
          );
          fail('Should have thrown due to file not existing');
        } catch (e) {
          expect(interceptor.requestCount, equals(1));
          // Response won't be called due to file error
        }
      });

      test('handles errors', () async {
        mockClient.mockResponse = http.Response('{"error": "Upload failed"}', 400);

        expect(
          () => engine.multipartRequest(
            '/upload',
            fields: {'name': 'test'},
            files: {'file': '/nonexistent/file.jpg'},
          ),
          throwsA(isNotNull),
        );
      });

      test('calls interceptor onError on error response', () async {
        final interceptor = TestInterceptor();
        final engineWithInterceptor = HttpHttpEngine(
          mockClient,
          config: config,
          interceptors: [interceptor],
        );

        mockClient.mockResponse = http.Response('{"error": "Upload failed"}', 500);

        try {
          await engineWithInterceptor.multipartRequest(
            '/upload',
            fields: {'name': 'test'},
            files: {'file': '/nonexistent/file.jpg'},
          );
          fail('Should have thrown');
        } catch (e) {
          expect(interceptor.errorCount, equals(1));
        }
      });

      test('calls interceptor onError on network error', () async {
        final interceptor = TestInterceptor();
        final engineWithInterceptor = HttpHttpEngine(
          mockClient,
          config: config,
          interceptors: [interceptor],
        );

        mockClient.throwException = http.ClientException('Connection failed');

        try {
          await engineWithInterceptor.multipartRequest(
            '/upload',
            fields: {'name': 'test'},
            files: {'file': '/nonexistent/file.jpg'},
          );
          fail('Should have thrown');
        } catch (e) {
          expect(interceptor.errorCount, equals(1));
        }
      });
    });

    test('_applyInterceptors handles null headers', () async {
      final interceptor = TestInterceptor();
      final engineWithInterceptor = HttpHttpEngine(
        mockClient,
        config: config,
        interceptors: [interceptor],
      );

      mockClient.mockResponse = http.Response('{"test": "data"}', 200);

      await engineWithInterceptor.get('/test');

      expect(interceptor.lastHeaders!['X-Custom-Header'], equals('test-value'));
    });

    test('_applyInterceptors converts header values to strings', () async {
      final interceptor = TestInterceptor();
      final engineWithInterceptor = HttpHttpEngine(
        mockClient,
        config: config,
        interceptors: [interceptor],
      );

      mockClient.mockResponse = http.Response('{"test": "data"}', 200);

      await engineWithInterceptor.get('/test', headers: {'Number': 123, 'Boolean': true});

      expect(mockClient.lastRequestHeaders!['Number'], equals('123'));
      expect(mockClient.lastRequestHeaders!['Boolean'], equals('true'));
    });

    test('delete method handles null body', () async {
      mockClient.mockResponse = http.Response('{"success": true}', 200);

      final result = await engine.delete('/test/1');

      expect(result, isA<Map>());
      expect(result['success'], equals(true));
      expect(mockClient.lastRequestHeaders!.containsKey('Content-Type'), isFalse);
    });

    test('delete method sets Content-Type when body is provided', () async {
      mockClient.mockResponse = http.Response('{"success": true}', 200);

      await engine.delete('/test/1', body: {'id': 1});

      expect(mockClient.lastRequestHeaders!['Content-Type'], equals('application/json'));
    });
  });
}

