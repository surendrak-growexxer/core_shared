import 'package:intl/intl.dart';

class DateTimeUtils {
  /// ---------------------------
  /// FORMATTING
  /// ---------------------------

  static String formatDate(
    DateTime? date, {
    String format = 'yyyy-MM-dd',
    String locale = 'en_US',
    String fallback = '',
  }) {
    if (date == null) return fallback;
    return DateFormat(format, locale).format(date);
  }

  static String formatDateTime(
    DateTime? date, {
    String format = 'yyyy-MM-dd HH:mm',
    String locale = 'en_US',
    String fallback = '',
  }) {
    if (date == null) return fallback;
    return DateFormat(format, locale).format(date);
  }

  /// ---------------------------
  /// TIMEZONE CONVERSION
  /// ---------------------------

  static DateTime convertToTimeZone(DateTime dateTime, String timeZone) {
    // Convert to UTC first, then to target timezone
    final utc = dateTime.toUtc();
    // Note: For full timezone support, consider using timezone package
    return utc.toLocal();
  }

  static DateTime toUtc(DateTime dateTime) {
    return dateTime.toUtc();
  }

  static DateTime toLocal(DateTime dateTime) {
    return dateTime.toLocal();
  }

  /// ---------------------------
  /// COMMON HELPERS
  /// ---------------------------

  static DateTime get now => DateTime.now();

  static DateTime get today => DateTime(now.year, now.month, now.day);

  static DateTime get tomorrow => today.add(const Duration(days: 1));

  static DateTime get yesterday => today.subtract(const Duration(days: 1));

  static Duration diff(DateTime start, DateTime end) {
    return end.difference(start);
  }

  static int daysBetween(DateTime start, DateTime end) {
    return end.difference(start).inDays;
  }

  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  static bool isToday(DateTime date) {
    return isSameDay(date, today);
  }

  static bool isYesterday(DateTime date) {
    return isSameDay(date, yesterday);
  }

  static bool isTomorrow(DateTime date) {
    return isSameDay(date, tomorrow);
  }

  /// ---------------------------
  /// PARSING
  /// ---------------------------

  static DateTime? parseDate(
    String? dateString, {
    String format = 'yyyy-MM-dd',
    String locale = 'en_US',
  }) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      return DateFormat(format, locale).parse(dateString);
    } catch (e) {
      return null;
    }
  }
}