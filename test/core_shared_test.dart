import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/core_shared.dart';

void main() {
  group('Validators', () {
    test('isValidEmail returns true for valid email', () {
      expect(Validators.isValidEmail('test@example.com'), true);
    });

    test('isValidEmail returns false for invalid email', () {
      expect(Validators.isValidEmail('invalid-email'), false);
    });
  });

  group('StringExtensions', () {
    test('capitalize works', () {
      expect('hello'.capitalize, 'Hello');
    });

    test('isNullOrEmpty works', () {
      expect(null.isNullOrEmpty, true);
      expect(''.isNullOrEmpty, true);
      expect('a'.isNullOrEmpty, false);
    });
  });

  group('Failure', () {
    test('props equality works', () {
      const failure1 = NetworkFailure(message: 'Error');
      const failure2 = NetworkFailure(message: 'Error');
      expect(failure1, failure2);
    });
  });

  group('NumExtensions', () {
    test('duration getters work', () {
      expect(1000.milliseconds, const Duration(milliseconds: 1000));
      expect(60.seconds, const Duration(minutes: 1));
    });
  });
}
