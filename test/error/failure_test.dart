import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/error/failure.dart';

void main() {
  group('Failure', () {
    test('NetworkFailure creates correctly', () {
      const failure = NetworkFailure(message: 'Network error');

      expect(failure.message, equals('Network error'));
      expect(failure.code, isNull);
      expect(failure.stackTrace, isNull);
    });

    test('NetworkFailure with all parameters', () {
      const failure = NetworkFailure(
        message: 'Network error',
        code: 'NET001',
        stackTrace: 'stack trace',
      );

      expect(failure.message, equals('Network error'));
      expect(failure.code, equals('NET001'));
      expect(failure.stackTrace, equals('stack trace'));
    });

    test('NetworkFailure equality works', () {
      const failure1 = NetworkFailure(message: 'Error');
      const failure2 = NetworkFailure(message: 'Error');

      expect(failure1, equals(failure2));
    });

    test('NetworkFailure inequality works', () {
      const failure1 = NetworkFailure(message: 'Error 1');
      const failure2 = NetworkFailure(message: 'Error 2');

      expect(failure1, isNot(equals(failure2)));
    });

    test('ServerFailure creates correctly', () {
      const failure = ServerFailure(message: 'Server error');

      expect(failure.message, equals('Server error'));
      expect(failure, isA<Failure>());
    });

    test('ServerFailure equality works', () {
      const failure1 = ServerFailure(message: 'Error', code: 'SRV001');
      const failure2 = ServerFailure(message: 'Error', code: 'SRV001');

      expect(failure1, equals(failure2));
    });

    test('CacheFailure creates correctly', () {
      const failure = CacheFailure(message: 'Cache error');

      expect(failure.message, equals('Cache error'));
      expect(failure, isA<Failure>());
    });

    test('CacheFailure equality works', () {
      const failure1 = CacheFailure(message: 'Error');
      const failure2 = CacheFailure(message: 'Error');

      expect(failure1, equals(failure2));
    });

    test('ValidationFailure creates correctly', () {
      const failure = ValidationFailure(message: 'Validation error');

      expect(failure.message, equals('Validation error'));
      expect(failure, isA<Failure>());
    });

    test('ValidationFailure equality works', () {
      const failure1 = ValidationFailure(message: 'Error');
      const failure2 = ValidationFailure(message: 'Error');

      expect(failure1, equals(failure2));
    });

    test('UnknownFailure creates correctly', () {
      const failure = UnknownFailure(message: 'Unknown error');

      expect(failure.message, equals('Unknown error'));
      expect(failure, isA<Failure>());
    });

    test('UnknownFailure equality works', () {
      const failure1 = UnknownFailure(message: 'Error');
      const failure2 = UnknownFailure(message: 'Error');

      expect(failure1, equals(failure2));
    });

    test('different failure types are not equal', () {
      const networkFailure = NetworkFailure(message: 'Error');
      const serverFailure = ServerFailure(message: 'Error');

      expect(networkFailure, isNot(equals(serverFailure)));
    });

    test('props includes all fields', () {
      const failure = NetworkFailure(
        message: 'Error',
        code: 'NET001',
        stackTrace: 'trace',
      );

      expect(failure.props, equals(['Error', 'NET001', 'trace']));
    });

    test('props includes null values', () {
      const failure = NetworkFailure(message: 'Error');

      expect(failure.props, equals(['Error', null, null]));
    });

    test('equality works with stackTrace', () {
      const failure1 = NetworkFailure(
        message: 'Error',
        code: 'NET001',
        stackTrace: 'trace1',
      );
      const failure2 = NetworkFailure(
        message: 'Error',
        code: 'NET001',
        stackTrace: 'trace1',
      );
      const failure3 = NetworkFailure(
        message: 'Error',
        code: 'NET001',
        stackTrace: 'trace2',
      );

      expect(failure1, equals(failure2));
      expect(failure1, isNot(equals(failure3)));
    });

    test('ServerFailure with stackTrace', () {
      const failure = ServerFailure(
        message: 'Server error',
        code: 'SRV001',
        stackTrace: 'stack trace',
      );

      expect(failure.message, equals('Server error'));
      expect(failure.code, equals('SRV001'));
      expect(failure.stackTrace, equals('stack trace'));
    });

    test('CacheFailure with stackTrace', () {
      const failure = CacheFailure(
        message: 'Cache error',
        code: 'CACHE001',
        stackTrace: 'stack trace',
      );

      expect(failure.message, equals('Cache error'));
      expect(failure.code, equals('CACHE001'));
      expect(failure.stackTrace, equals('stack trace'));
    });

    test('ValidationFailure with stackTrace', () {
      const failure = ValidationFailure(
        message: 'Validation error',
        code: 'VAL001',
        stackTrace: 'stack trace',
      );

      expect(failure.message, equals('Validation error'));
      expect(failure.code, equals('VAL001'));
      expect(failure.stackTrace, equals('stack trace'));
    });

    test('UnknownFailure with stackTrace', () {
      const failure = UnknownFailure(
        message: 'Unknown error',
        code: 'UNK001',
        stackTrace: 'stack trace',
      );

      expect(failure.message, equals('Unknown error'));
      expect(failure.code, equals('UNK001'));
      expect(failure.stackTrace, equals('stack trace'));
    });

    test('equality works with different codes', () {
      const failure1 = NetworkFailure(message: 'Error', code: 'NET001');
      const failure2 = NetworkFailure(message: 'Error', code: 'NET002');

      expect(failure1, isNot(equals(failure2)));
    });

    test('equality works with same message but different types', () {
      const networkFailure = NetworkFailure(message: 'Error', code: 'NET001');
      const serverFailure = ServerFailure(message: 'Error', code: 'NET001');

      expect(networkFailure, isNot(equals(serverFailure)));
    });
  });
}
