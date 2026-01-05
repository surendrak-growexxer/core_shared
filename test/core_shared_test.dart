import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/core_shared.dart';

/// Smoke tests to verify package exports and basic functionality
/// Comprehensive tests are in separate test files for each module
void main() {
  group('Package Exports', () {
    test('all main exports are accessible', () {
      // Verify key exports are available
      expect(Validators.isValidEmail, isA<Function>());
      expect(Formatters.formatCurrency, isA<Function>());
      expect(DateTimeUtils.now, isA<DateTime>());
      expect(JsonUtils.safeParse, isA<Function>());
      expect(PlatformUtils.isWeb, isA<bool>());
    });
  });

  group('Smoke Tests', () {
    test('Validators smoke test', () {
      expect(Validators.isValidEmail('test@example.com'), isTrue);
      expect(Validators.isValidEmail('invalid'), isFalse);
    });

    test('StringExtensions smoke test', () {
      expect('hello'.capitalize, equals('Hello'));
      expect(null.isNullOrEmpty, isTrue);
    });

    test('Failure smoke test', () {
      const failure1 = NetworkFailure(message: 'Error');
      const failure2 = NetworkFailure(message: 'Error');
      expect(failure1, equals(failure2));
    });

    test('NumExtensions smoke test', () {
      expect(1000.milliseconds, equals(const Duration(milliseconds: 1000)));
      expect(60.seconds, equals(const Duration(minutes: 1)));
    });
  });
}
