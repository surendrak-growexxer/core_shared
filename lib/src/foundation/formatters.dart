import 'package:intl/intl.dart';

class Formatters {
  /// ---------------------------
  /// CURRENCY & NUMBERS
  /// ---------------------------

  static String formatCurrency(
    num? amount, {
    String symbol = '\$',
    int decimalDigits = 2,
    String locale = 'en_US',
    String fallback = '0',
  }) {
    if (amount == null) return fallback;

    return NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimalDigits,
      locale: locale,
    ).format(amount);
  }

  static String formatDecimal(
    num? value, {
    int decimalPlaces = 2,
    String fallback = '0',
  }) {
    if (value == null) return fallback;
    return value.toStringAsFixed(decimalPlaces);
  }

  static String formatPercentage(
    num? value, {
    int decimalPlaces = 0,
    String fallback = '0%',
  }) {
    if (value == null) return fallback;
    return '${value.toStringAsFixed(decimalPlaces)}%';
  }

  /// ---------------------------
  /// STRING FORMATTERS
  /// ---------------------------

  static String capitalize(String? text, {String fallback = ''}) {
    if (text == null || text.trim().isEmpty) return fallback;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  static String capitalizeWords(String? text, {String fallback = ''}) {
    if (text == null || text.trim().isEmpty) return fallback;

    return text
        .split(' ')
        .map((word) =>
            word.isEmpty ? word : word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }

  static String toLowerCaseSafe(String? text, {String fallback = ''}) {
    return text?.toLowerCase() ?? fallback;
  }

  static String toUpperCaseSafe(String? text, {String fallback = ''}) {
    return text?.toUpperCase() ?? fallback;
  }

  static String truncate(
    String? text,
    int maxLength, {
    String suffix = '...',
    String fallback = '',
  }) {
    if (text == null || text.isEmpty) return fallback;
    if (text.length <= maxLength) return text;
    return text.substring(0, maxLength) + suffix;
  }

  /// ---------------------------
  /// BOOLEAN FORMATTERS
  /// ---------------------------

  static String formatBool(
    bool? value, {
    String trueText = 'Yes',
    String falseText = 'No',
    String fallback = '-',
  }) {
    if (value == null) return fallback;
    return value ? trueText : falseText;
  }
}
