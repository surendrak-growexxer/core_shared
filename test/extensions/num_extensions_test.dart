import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/extensions/num_extensions.dart';

void main() {
  group('NumExtensions', () {
    group('milliseconds', () {
      test('converts int to Duration in milliseconds', () {
        expect(1000.milliseconds, equals(const Duration(milliseconds: 1000)));
      });

      test('converts double to Duration in milliseconds', () {
        expect(500.0.milliseconds, equals(const Duration(milliseconds: 500)));
      });

      test('handles zero', () {
        expect(0.milliseconds, equals(Duration.zero));
      });

      test('handles negative numbers', () {
        expect((-100).milliseconds, equals(const Duration(milliseconds: -100)));
      });
    });

    group('seconds', () {
      test('converts int to Duration in seconds', () {
        expect(60.seconds, equals(const Duration(seconds: 60)));
      });

      test('converts double to Duration in seconds', () {
        expect(30.0.seconds, equals(const Duration(seconds: 30)));
      });

      test('handles zero', () {
        expect(0.seconds, equals(Duration.zero));
      });

      test('handles negative numbers', () {
        expect((-10).seconds, equals(const Duration(seconds: -10)));
      });
    });

    group('minutes', () {
      test('converts int to Duration in minutes', () {
        expect(5.minutes, equals(const Duration(minutes: 5)));
      });

      test('converts double to Duration in minutes', () {
        expect(2.0.minutes, equals(const Duration(minutes: 2)));
      });

      test('handles zero', () {
        expect(0.minutes, equals(Duration.zero));
      });

      test('handles negative numbers', () {
        expect((-5).minutes, equals(const Duration(minutes: -5)));
      });
    });

    group('toStringOrEmpty', () {
      test('returns empty string for zero', () {
        expect(0.toStringOrEmpty(), equals(''));
      });

      test('returns string representation for positive number', () {
        expect(42.toStringOrEmpty(), equals('42'));
      });

      test('returns string representation for negative number', () {
        expect((-42).toStringOrEmpty(), equals('-42'));
      });

      test('handles double zero', () {
        expect(0.0.toStringOrEmpty(), equals(''));
      });

      test('handles double number', () {
        expect(3.14.toStringOrEmpty(), equals('3.14'));
      });
    });
  });
}
