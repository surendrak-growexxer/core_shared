import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/foundation/formatters.dart';

void main() {
  group('Formatters', () {
    group('formatCurrency', () {
      test('formats positive number as currency', () {
        final result = Formatters.formatCurrency(1234.56);

        expect(result, contains('1,234.56'));
      });

      test('formats with custom symbol', () {
        final result = Formatters.formatCurrency(100, symbol: '€');

        expect(result, contains('€'));
      });

      test('formats with custom decimal digits', () {
        final result = Formatters.formatCurrency(100.5, decimalDigits: 0);

        expect(result, equals('\$101'));
      });

      test('returns fallback for null', () {
        final result = Formatters.formatCurrency(null, fallback: 'N/A');

        expect(result, equals('N/A'));
      });

      test('formats zero correctly', () {
        final result = Formatters.formatCurrency(0);

        expect(result, isNotEmpty);
      });
    });

    group('formatDecimal', () {
      test('formats number with default decimal places', () {
        final result = Formatters.formatDecimal(123.456);

        expect(result, equals('123.46'));
      });

      test('formats number with custom decimal places', () {
        final result = Formatters.formatDecimal(123.456, decimalPlaces: 1);

        expect(result, equals('123.5'));
      });

      test('returns fallback for null', () {
        final result = Formatters.formatDecimal(null, fallback: 'N/A');

        expect(result, equals('N/A'));
      });

      test('formats integer correctly', () {
        final result = Formatters.formatDecimal(100);

        expect(result, equals('100.00'));
      });
    });

    group('formatPercentage', () {
      test('formats number as percentage', () {
        final result = Formatters.formatPercentage(50);

        expect(result, equals('50%'));
      });

      test('formats with decimal places', () {
        final result = Formatters.formatPercentage(50.5, decimalPlaces: 1);

        expect(result, equals('50.5%'));
      });

      test('returns fallback for null', () {
        final result = Formatters.formatPercentage(null, fallback: 'N/A');

        expect(result, equals('N/A'));
      });
    });

    group('capitalize', () {
      test('capitalizes first letter', () {
        final result = Formatters.capitalize('hello');

        expect(result, equals('Hello'));
      });

      test('lowercases rest of string', () {
        final result = Formatters.capitalize('HELLO');

        expect(result, equals('Hello'));
      });

      test('returns fallback for null', () {
        final result = Formatters.capitalize(null, fallback: 'N/A');

        expect(result, equals('N/A'));
      });

      test('returns fallback for empty string', () {
        final result = Formatters.capitalize('', fallback: 'N/A');

        expect(result, equals('N/A'));
      });

      test('handles single character', () {
        final result = Formatters.capitalize('h');

        expect(result, equals('H'));
      });
    });

    group('capitalizeWords', () {
      test('capitalizes each word', () {
        final result = Formatters.capitalizeWords('hello world');

        expect(result, equals('Hello World'));
      });

      test('handles multiple words', () {
        final result = Formatters.capitalizeWords('hello world test');

        expect(result, equals('Hello World Test'));
      });

      test('returns fallback for null', () {
        final result = Formatters.capitalizeWords(null, fallback: 'N/A');

        expect(result, equals('N/A'));
      });

      test('handles empty string', () {
        final result = Formatters.capitalizeWords('', fallback: 'N/A');

        expect(result, equals('N/A'));
      });
    });

    group('toLowerCaseSafe', () {
      test('converts to lowercase', () {
        final result = Formatters.toLowerCaseSafe('HELLO');

        expect(result, equals('hello'));
      });

      test('returns fallback for null', () {
        final result = Formatters.toLowerCaseSafe(null, fallback: 'N/A');

        expect(result, equals('N/A'));
      });
    });

    group('toUpperCaseSafe', () {
      test('converts to uppercase', () {
        final result = Formatters.toUpperCaseSafe('hello');

        expect(result, equals('HELLO'));
      });

      test('returns fallback for null', () {
        final result = Formatters.toUpperCaseSafe(null, fallback: 'N/A');

        expect(result, equals('N/A'));
      });
    });

    group('truncate', () {
      test('truncates long string', () {
        final result = Formatters.truncate('Hello World', 5);

        expect(result, equals('Hello...'));
      });

      test('does not truncate short string', () {
        final result = Formatters.truncate('Hello', 10);

        expect(result, equals('Hello'));
      });

      test('uses custom suffix', () {
        final result = Formatters.truncate('Hello World', 5, suffix: '…');

        expect(result, equals('Hello…'));
      });

      test('returns fallback for null', () {
        final result = Formatters.truncate(null, 5, fallback: 'N/A');

        expect(result, equals('N/A'));
      });

      test('returns fallback for empty string', () {
        final result = Formatters.truncate('', 5, fallback: 'N/A');

        expect(result, equals('N/A'));
      });
    });

    group('formatBool', () {
      test('formats true value', () {
        final result = Formatters.formatBool(true);

        expect(result, equals('Yes'));
      });

      test('formats false value', () {
        final result = Formatters.formatBool(false);

        expect(result, equals('No'));
      });

      test('uses custom true text', () {
        final result = Formatters.formatBool(true, trueText: 'Enabled');

        expect(result, equals('Enabled'));
      });

      test('uses custom false text', () {
        final result = Formatters.formatBool(false, falseText: 'Disabled');

        expect(result, equals('Disabled'));
      });

      test('returns fallback for null', () {
        final result = Formatters.formatBool(null, fallback: 'N/A');

        expect(result, equals('N/A'));
      });
    });
  });
}
