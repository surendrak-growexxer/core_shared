import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/error/exceptions.dart';

void main() {
  group('AppException', () {
    test('creates exception with message', () {
      final exception = AppException('Test error');

      expect(exception.message, equals('Test error'));
      expect(exception.code, isNull);
      expect(exception.originalError, isNull);
    });

    test('creates exception with message and code', () {
      final exception = AppException('Test error', code: 'ERR001');

      expect(exception.message, equals('Test error'));
      expect(exception.code, equals('ERR001'));
    });

    test('creates exception with all parameters', () {
      final originalError = Exception('Original');
      final exception = AppException(
        'Test error',
        code: 'ERR001',
        originalError: originalError,
      );

      expect(exception.message, equals('Test error'));
      expect(exception.code, equals('ERR001'));
      expect(exception.originalError, equals(originalError));
    });

    test('toString returns formatted string', () {
      final exception = AppException('Test error', code: 'ERR001');

      expect(
        exception.toString(),
        equals('AppException: Test error (code: ERR001)'),
      );
    });

    test('toString handles null code', () {
      final exception = AppException('Test error');

      expect(
        exception.toString(),
        equals('AppException: Test error (code: null)'),
      );
    });
  });

  group('NetworkException', () {
    test('extends AppException correctly', () {
      final exception = NetworkException('Network error');

      expect(exception.message, equals('Network error'));
      expect(exception, isA<AppException>());
    });

    test('creates with code and originalError', () {
      final originalError = Exception('Original');
      final exception = NetworkException(
        'Network error',
        code: 'NET001',
        originalError: originalError,
      );

      expect(exception.message, equals('Network error'));
      expect(exception.code, equals('NET001'));
      expect(exception.originalError, equals(originalError));
    });
  });

  group('ServerException', () {
    test('extends AppException correctly', () {
      final exception = ServerException('Server error');

      expect(exception.message, equals('Server error'));
      expect(exception, isA<AppException>());
    });
  });

  group('CacheException', () {
    test('extends AppException correctly', () {
      final exception = CacheException('Cache error');

      expect(exception.message, equals('Cache error'));
      expect(exception, isA<AppException>());
    });
  });

  group('NoInternetException', () {
    test('extends NetworkException correctly', () {
      final exception = NoInternetException('No internet');

      expect(exception.message, equals('No internet'));
      expect(exception, isA<NetworkException>());
      expect(exception, isA<AppException>());
    });
  });

  group('TimeoutException', () {
    test('extends NetworkException correctly', () {
      final exception = TimeoutException('Timeout');

      expect(exception.message, equals('Timeout'));
      expect(exception, isA<NetworkException>());
      expect(exception, isA<AppException>());
    });
  });

  group('UnauthorizedException', () {
    test('extends NetworkException correctly', () {
      final exception = UnauthorizedException('Unauthorized');

      expect(exception.message, equals('Unauthorized'));
      expect(exception, isA<NetworkException>());
      expect(exception, isA<AppException>());
    });
  });

  group('FetchDataException', () {
    test('extends NetworkException correctly', () {
      final exception = FetchDataException('Fetch error');

      expect(exception.message, equals('Fetch error'));
      expect(exception, isA<NetworkException>());
      expect(exception, isA<AppException>());
    });
  });
}




