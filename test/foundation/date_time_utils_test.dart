import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/foundation/date_time_utils.dart';

void main() {
  group('DateTimeUtils', () {
    group('formatDate', () {
      test('formats date with default format', () {
        final date = DateTime(2024, 1, 15);
        final result = DateTimeUtils.formatDate(date);

        expect(result, equals('2024-01-15'));
      });

      test('formats date with custom format', () {
        final date = DateTime(2024, 1, 15);
        final result = DateTimeUtils.formatDate(date, format: 'dd/MM/yyyy');

        expect(result, equals('15/01/2024'));
      });

      test('returns fallback for null date', () {
        final result = DateTimeUtils.formatDate(null, fallback: 'N/A');

        expect(result, equals('N/A'));
      });

      test('formats date with locale', () {
        final date = DateTime(2024, 1, 15);
        final result = DateTimeUtils.formatDate(date, locale: 'en_US');

        expect(result, isNotEmpty);
      });
    });

    group('formatDateTime', () {
      test('formats datetime with default format', () {
        final date = DateTime(2024, 1, 15, 14, 30);
        final result = DateTimeUtils.formatDateTime(date);

        expect(result, contains('2024-01-15'));
        expect(result, contains('14:30'));
      });

      test('formats datetime with custom format', () {
        final date = DateTime(2024, 1, 15, 14, 30);
        final result = DateTimeUtils.formatDateTime(date, format: 'dd/MM/yyyy HH:mm');

        expect(result, equals('15/01/2024 14:30'));
      });

      test('returns fallback for null datetime', () {
        final result = DateTimeUtils.formatDateTime(null, fallback: 'N/A');

        expect(result, equals('N/A'));
      });
    });

    group('convertToTimeZone', () {
      test('converts datetime to UTC', () {
        final date = DateTime(2024, 1, 15, 14, 30);
        final result = DateTimeUtils.convertToTimeZone(date, 'UTC');

        expect(result, isA<DateTime>());
      });
    });

    group('toUtc', () {
      test('converts datetime to UTC', () {
        final date = DateTime(2024, 1, 15, 14, 30);
        final result = DateTimeUtils.toUtc(date);

        expect(result.isUtc, isTrue);
      });
    });

    group('toLocal', () {
      test('converts datetime to local', () {
        final date = DateTime(2024, 1, 15, 14, 30);
        final result = DateTimeUtils.toLocal(date);

        expect(result.isUtc, isFalse);
      });
    });

    group('now', () {
      test('returns current DateTime', () {
        final result = DateTimeUtils.now;
        expect(result, isA<DateTime>());
        expect(result.isBefore(DateTime.now().add(const Duration(seconds: 1))), isTrue);
      });
    });

    group('today', () {
      test('returns today at midnight', () {
        final result = DateTimeUtils.today;
        final now = DateTime.now();

        expect(result.year, equals(now.year));
        expect(result.month, equals(now.month));
        expect(result.day, equals(now.day));
        expect(result.hour, equals(0));
        expect(result.minute, equals(0));
        expect(result.second, equals(0));
      });
    });

    group('tomorrow', () {
      test('returns tomorrow at midnight', () {
        final result = DateTimeUtils.tomorrow;
        final tomorrow = DateTimeUtils.today.add(const Duration(days: 1));

        expect(result.year, equals(tomorrow.year));
        expect(result.month, equals(tomorrow.month));
        expect(result.day, equals(tomorrow.day));
      });
    });

    group('yesterday', () {
      test('returns yesterday at midnight', () {
        final result = DateTimeUtils.yesterday;
        final yesterday = DateTimeUtils.today.subtract(const Duration(days: 1));

        expect(result.year, equals(yesterday.year));
        expect(result.month, equals(yesterday.month));
        expect(result.day, equals(yesterday.day));
      });
    });

    group('diff', () {
      test('calculates difference between dates', () {
        final start = DateTime(2024, 1, 1);
        final end = DateTime(2024, 1, 2);
        final result = DateTimeUtils.diff(start, end);

        expect(result, equals(const Duration(days: 1)));
      });

      test('handles negative difference', () {
        final start = DateTime(2024, 1, 2);
        final end = DateTime(2024, 1, 1);
        final result = DateTimeUtils.diff(start, end);

        expect(result, equals(const Duration(days: -1)));
      });
    });

    group('daysBetween', () {
      test('calculates days between dates', () {
        final start = DateTime(2024, 1, 1);
        final end = DateTime(2024, 1, 5);
        final result = DateTimeUtils.daysBetween(start, end);

        expect(result, equals(4));
      });

      test('handles negative days', () {
        final start = DateTime(2024, 1, 5);
        final end = DateTime(2024, 1, 1);
        final result = DateTimeUtils.daysBetween(start, end);

        expect(result, equals(-4));
      });
    });

    group('isSameDay', () {
      test('returns true for same day', () {
        final date1 = DateTime(2024, 1, 15, 10, 0);
        final date2 = DateTime(2024, 1, 15, 20, 0);
        final result = DateTimeUtils.isSameDay(date1, date2);

        expect(result, isTrue);
      });

      test('returns false for different days', () {
        final date1 = DateTime(2024, 1, 15);
        final date2 = DateTime(2024, 1, 16);
        final result = DateTimeUtils.isSameDay(date1, date2);

        expect(result, isFalse);
      });
    });

    group('isToday', () {
      test('returns true for today', () {
        final today = DateTimeUtils.today;
        final result = DateTimeUtils.isToday(today);

        expect(result, isTrue);
      });

      test('returns false for yesterday', () {
        final yesterday = DateTimeUtils.yesterday;
        final result = DateTimeUtils.isToday(yesterday);

        expect(result, isFalse);
      });
    });

    group('isYesterday', () {
      test('returns true for yesterday', () {
        final yesterday = DateTimeUtils.yesterday;
        final result = DateTimeUtils.isYesterday(yesterday);

        expect(result, isTrue);
      });

      test('returns false for today', () {
        final today = DateTimeUtils.today;
        final result = DateTimeUtils.isYesterday(today);

        expect(result, isFalse);
      });
    });

    group('isTomorrow', () {
      test('returns true for tomorrow', () {
        final tomorrow = DateTimeUtils.tomorrow;
        final result = DateTimeUtils.isTomorrow(tomorrow);

        expect(result, isTrue);
      });

      test('returns false for today', () {
        final today = DateTimeUtils.today;
        final result = DateTimeUtils.isTomorrow(today);

        expect(result, isFalse);
      });
    });

    group('parseDate', () {
      test('parses valid date string', () {
        final result = DateTimeUtils.parseDate('2024-01-15');

        expect(result, isNotNull);
        expect(result!.year, equals(2024));
        expect(result.month, equals(1));
        expect(result.day, equals(15));
      });

      test('parses date with custom format', () {
        final result = DateTimeUtils.parseDate('15/01/2024', format: 'dd/MM/yyyy');

        expect(result, isNotNull);
        expect(result!.year, equals(2024));
        expect(result.month, equals(1));
        expect(result.day, equals(15));
      });

      test('returns null for invalid date string', () {
        final result = DateTimeUtils.parseDate('invalid-date');

        expect(result, isNull);
      });

      test('returns null for null input', () {
        final result = DateTimeUtils.parseDate(null);

        expect(result, isNull);
      });

      test('returns null for empty string', () {
        final result = DateTimeUtils.parseDate('');

        expect(result, isNull);
      });
    });
  });
}




