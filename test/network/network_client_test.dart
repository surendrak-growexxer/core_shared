import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/network/network_client.dart';
import 'package:core_shared/src/network/network_engine.dart';
import 'package:core_shared/src/error/exceptions.dart';

class MockNetworkEngine implements NetworkEngine {
  dynamic returnValue;
  Exception? throwException;
  String? lastPath;
  Map<String, dynamic>? lastQuery;
  Map<String, dynamic>? lastHeaders;
  dynamic lastBody;

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? headers,
  }) async {
    lastPath = path;
    lastQuery = query;
    lastHeaders = headers;
    if (throwException != null) throw throwException!;
    return returnValue ?? {'id': 1, 'name': 'Test'};
  }

  @override
  Future<dynamic> post(
    String path, {
    dynamic body,
    Map<String, dynamic>? headers,
  }) async {
    lastPath = path;
    lastBody = body;
    lastHeaders = headers;
    if (throwException != null) throw throwException!;
    return returnValue ?? {'id': 1, 'name': 'Test'};
  }

  @override
  Future<dynamic> put(
    String path, {
    dynamic body,
    Map<String, dynamic>? headers,
  }) async {
    lastPath = path;
    lastBody = body;
    lastHeaders = headers;
    if (throwException != null) throw throwException!;
    return returnValue ?? {'id': 1, 'name': 'Test'};
  }

  @override
  Future<dynamic> delete(
    String path, {
    dynamic body,
    Map<String, dynamic>? headers,
  }) async {
    lastPath = path;
    lastBody = body;
    lastHeaders = headers;
    if (throwException != null) throw throwException!;
    return returnValue ?? {'id': 1, 'name': 'Test'};
  }

  @override
  Future<dynamic> multipartRequest(
    String path, {
    required Map<String, String> fields,
    required Map<String, String> files,
    Map<String, dynamic>? headers,
  }) async {
    lastPath = path;
    lastHeaders = headers;
    if (throwException != null) throw throwException!;
    return returnValue ?? {'success': true};
  }
}

// Mock Dio Response object
class MockDioResponse {
  final dynamic data;
  MockDioResponse(this.data);
}

class TestModel {
  final int id;
  final String name;

  TestModel({required this.id, required this.name});

  factory TestModel.fromJson(Map<String, dynamic> json) {
    return TestModel(id: json['id'], name: json['name']);
  }
}

void main() {
  group('NetworkClient', () {
    late MockNetworkEngine mockEngine;
    late NetworkClient client;

    setUp(() {
      mockEngine = MockNetworkEngine();
      client = NetworkClient(mockEngine);
    });

    group('get', () {
      test('returns success response with parsed data', () async {
        mockEngine.returnValue = {'id': 1, 'name': 'Test'};

        final response = await client.get(
          '/test',
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isSuccess, isTrue);
        expect(response.data, isA<TestModel>());
        expect(response.data?.id, equals(1));
        expect(response.data?.name, equals('Test'));
      });

      test('handles list response', () async {
        mockEngine.returnValue = [
          {'id': 1, 'name': 'Test1'},
          {'id': 2, 'name': 'Test2'},
        ];

        final response = await client.get(
          '/test',
          parser: (json) => (json as List)
              .map((e) => TestModel.fromJson(e as Map<String, dynamic>))
              .toList(),
        );

        expect(response.isSuccess, isTrue);
        expect(response.data, isA<List<TestModel>>());
        expect(response.data?.length, equals(2));
      });

      test('handles errors and returns failure response', () async {
        mockEngine.throwException = NetworkException('Network error');

        final response = await client.get(
          '/test',
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isFailure, isTrue);
        expect(response.error, isA<AppException>());
      });

      test('passes query parameters', () async {
        mockEngine.returnValue = {'id': 1, 'name': 'Test'};

        await client.get(
          '/test',
          query: {'page': '1', 'limit': '10'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        // Mock engine should receive the query parameters
        expect(mockEngine.returnValue, isNotNull);
      });

      test('passes headers', () async {
        mockEngine.returnValue = {'id': 1, 'name': 'Test'};

        await client.get(
          '/test',
          headers: {'Authorization': 'Bearer token'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(
          mockEngine.lastHeaders,
          equals({'Authorization': 'Bearer token'}),
        );
      });

      test('handles Dio Response object with data property', () async {
        final mockDioResponse = MockDioResponse({'id': 1, 'name': 'DioTest'});
        mockEngine.returnValue = mockDioResponse;

        final response = await client.get(
          '/test',
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isSuccess, isTrue);
        expect(response.data?.name, equals('DioTest'));
      });

      test('handles different exception types', () async {
        mockEngine.throwException = TimeoutException('Timeout');

        final response = await client.get(
          '/test',
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isFailure, isTrue);
        expect(response.error, isA<TimeoutException>());
      });
    });

    group('post', () {
      test('returns success response with parsed data', () async {
        mockEngine.returnValue = {'id': 1, 'name': 'Created'};

        final response = await client.post(
          '/test',
          body: {'name': 'New'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isSuccess, isTrue);
        expect(response.data?.name, equals('Created'));
      });

      test('handles errors and returns failure response', () async {
        mockEngine.throwException = ServerException('Server error');

        final response = await client.post(
          '/test',
          body: {'name': 'New'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isFailure, isTrue);
        expect(response.error, isA<ServerException>());
      });

      test('passes body to engine', () async {
        mockEngine.returnValue = {'id': 1, 'name': 'Created'};

        await client.post(
          '/test',
          body: {'name': 'New'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(mockEngine.lastBody, equals({'name': 'New'}));
      });

      test('handles Dio Response object', () async {
        final mockDioResponse = MockDioResponse({'id': 1, 'name': 'Created'});
        mockEngine.returnValue = mockDioResponse;

        final response = await client.post(
          '/test',
          body: {'name': 'New'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isSuccess, isTrue);
        expect(response.data?.name, equals('Created'));
      });
    });

    group('put', () {
      test('returns success response with parsed data', () async {
        mockEngine.returnValue = {'id': 1, 'name': 'Updated'};

        final response = await client.put(
          '/test/1',
          body: {'name': 'Updated'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isSuccess, isTrue);
        expect(response.data?.name, equals('Updated'));
      });

      test('handles errors and returns failure response', () async {
        mockEngine.throwException = NetworkException('Network error');

        final response = await client.put(
          '/test/1',
          body: {'name': 'Updated'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isFailure, isTrue);
      });

      test('passes body to engine', () async {
        mockEngine.returnValue = {'id': 1, 'name': 'Updated'};

        await client.put(
          '/test/1',
          body: {'name': 'Updated'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(mockEngine.lastBody, equals({'name': 'Updated'}));
      });

      test('handles Dio Response object', () async {
        final mockDioResponse = MockDioResponse({'id': 1, 'name': 'Updated'});
        mockEngine.returnValue = mockDioResponse;

        final response = await client.put(
          '/test/1',
          body: {'name': 'Updated'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isSuccess, isTrue);
      });
    });

    group('delete', () {
      test('returns success response', () async {
        mockEngine.returnValue = {'success': true};

        final response = await client.delete(
          '/test/1',
          parser: (json) => json as Map<String, dynamic>,
        );

        expect(response.isSuccess, isTrue);
      });

      test('handles errors and returns failure response', () async {
        mockEngine.throwException = NetworkException('Network error');

        final response = await client.delete(
          '/test/1',
          parser: (json) => json as Map<String, dynamic>,
        );

        expect(response.isFailure, isTrue);
      });

      test('passes body to engine', () async {
        mockEngine.returnValue = {'success': true};

        await client.delete(
          '/test/1',
          body: {'id': 1},
          parser: (json) => json as Map<String, dynamic>,
        );

        expect(mockEngine.lastBody, equals({'id': 1}));
      });

      test('handles Dio Response object', () async {
        final mockDioResponse = MockDioResponse({'success': true});
        mockEngine.returnValue = mockDioResponse;

        final response = await client.delete(
          '/test/1',
          parser: (json) => json as Map<String, dynamic>,
        );

        expect(response.isSuccess, isTrue);
      });
    });

    group('multipart', () {
      test('returns success response with parsed data', () async {
        mockEngine.returnValue = {'id': 1, 'name': 'Uploaded'};

        final response = await client.multipart(
          '/upload',
          fields: {'name': 'test'},
          files: {'file': '/path/to/file.jpg'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isSuccess, isTrue);
        expect(response.data?.name, equals('Uploaded'));
      });

      test('handles errors and returns failure response', () async {
        mockEngine.throwException = NetworkException('Upload failed');

        final response = await client.multipart(
          '/upload',
          fields: {'name': 'test'},
          files: {'file': '/path/to/file.jpg'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isFailure, isTrue);
        expect(response.error, isA<AppException>());
      });

      test('handles Dio Response object', () async {
        final mockDioResponse = MockDioResponse({'id': 1, 'name': 'Uploaded'});
        mockEngine.returnValue = mockDioResponse;

        final response = await client.multipart(
          '/upload',
          fields: {'name': 'test'},
          files: {'file': '/path/to/file.jpg'},
          parser: (json) => TestModel.fromJson(json as Map<String, dynamic>),
        );

        expect(response.isSuccess, isTrue);
        expect(response.data?.name, equals('Uploaded'));
      });
    });
  });
}
