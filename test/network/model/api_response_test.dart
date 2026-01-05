import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/network/model/api_response.dart';
import 'package:core_shared/src/error/exceptions.dart';

void main() {
  group('ApiResponse', () {
    test('success creates response with data', () {
      final response = ApiResponse.success('test data');

      expect(response.data, equals('test data'));
      expect(response.error, isNull);
      expect(response.isSuccess, isTrue);
      expect(response.isFailure, isFalse);
    });

    test('success creates response with data and statusCode', () {
      final response = ApiResponse.success('test data', statusCode: 200);

      expect(response.data, equals('test data'));
      expect(response.statusCode, equals(200));
      expect(response.error, isNull);
      expect(response.isSuccess, isTrue);
    });

    test('failure creates response with error', () {
      final exception = NetworkException('Network error');
      final response = ApiResponse.failure(exception);

      expect(response.data, isNull);
      expect(response.error, equals(exception));
      expect(response.isSuccess, isFalse);
      expect(response.isFailure, isTrue);
    });

    test('success with complex data type', () {
      final data = {'name': 'John', 'age': 30};
      final response = ApiResponse.success(data);

      expect(response.data, equals(data));
      expect(response.isSuccess, isTrue);
    });

    test('success with list data', () {
      final data = [1, 2, 3];
      final response = ApiResponse.success(data);

      expect(response.data, equals(data));
      expect(response.isSuccess, isTrue);
    });

    test('failure with different exception types', () {
      final serverException = ServerException('Server error');
      final response = ApiResponse.failure(serverException);

      expect(response.error, equals(serverException));
      expect(response.isFailure, isTrue);
    });
  });
}

