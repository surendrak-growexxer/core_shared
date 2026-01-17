/// A collection of reusable, null-safe validation helpers.
///
/// This class is part of the `core_shared` foundation layer and provides
/// common validators for user inputs such as email, password, numbers,
/// URLs, dates, collections, and more.
///
/// All methods are static and the class cannot be instantiated.
class Validators {
  /// Private constructor to prevent instantiation.
  Validators._();

  /// ---------------------------
  /// REGEX DEFINITIONS
  /// ---------------------------

  /// Regular expression for validating email addresses.
  static final RegExp _emailRegExp = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Regular expression for validating passwords.
  ///
  /// Rules:
  /// - Minimum 8 characters
  /// - At least one letter
  /// - At least one number
  static final RegExp _passwordRegExp = RegExp(
    r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,}$',
  );

  /// Regular expression for validating HTTP/HTTPS URLs.
  static final RegExp _urlRegExp = RegExp(
    r'^(https?:\/\/)?([\w\-])+\.{1}([a-zA-Z]{2,63})([\/\w\-\.]*)*\/?$',
  );

  /// Regular expression for validating numeric values (int or decimal).
  static final RegExp _numericRegExp = RegExp(r'^-?\d+(\.\d+)?$');

  /// Regular expression for validating 10-digit phone numbers.
  static final RegExp _phoneRegExp = RegExp(r'^[0-9]{10}$');

  /// ---------------------------
  /// STRING VALIDATORS
  /// ---------------------------

  /// Returns `true` if the given string is `null` or empty after trimming.
  static bool isNullOrEmpty(String? value) {
    return value == null || value.trim().isEmpty;
  }

  /// Returns `true` if the string length is greater than or equal to [minLength].
  static bool hasMinLength(String? value, int minLength) {
    if (value == null) return false;
    return value.length >= minLength;
  }

  /// Returns `true` if the string length is less than or equal to [maxLength].
  static bool hasMaxLength(String? value, int maxLength) {
    if (value == null) return false;
    return value.length <= maxLength;
  }

  /// Returns `true` if the string length is exactly equal to [length].
  static bool hasExactLength(String? value, int length) {
    if (value == null) return false;
    return value.length == length;
  }

  /// ---------------------------
  /// EMAIL
  /// ---------------------------

  /// Validates whether the provided email address is in a valid format.
  ///
  /// Returns `false` if the email is `null` or empty.
  static bool isValidEmail(String? email) {
    if (email == null || email.isEmpty) return false;
    return _emailRegExp.hasMatch(email);
  }

  /// ---------------------------
  /// PASSWORD
  /// ---------------------------

  /// Validates whether the password meets the minimum requirements.
  ///
  /// Rules:
  /// - Minimum 8 characters
  /// - At least one letter
  /// - At least one number
  static bool isValidPassword(String? password) {
    if (password == null || password.isEmpty) return false;
    return _passwordRegExp.hasMatch(password);
  }

  /// Checks if the password contains at least one uppercase letter.
  static bool hasUppercase(String? password) {
    if (password == null) return false;
    return password.contains(RegExp(r'[A-Z]'));
  }

  /// Checks if the password contains at least one lowercase letter.
  static bool hasLowercase(String? password) {
    if (password == null) return false;
    return password.contains(RegExp(r'[a-z]'));
  }

  /// Checks if the password contains at least one numeric digit.
  static bool hasNumber(String? password) {
    if (password == null) return false;
    return password.contains(RegExp(r'\d'));
  }

  /// Checks if the password contains at least one special character.
  static bool hasSpecialCharacter(String? password) {
    if (password == null) return false;
    return password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  }

  /// ---------------------------
  /// NUMERIC / NUMBER
  /// ---------------------------

  /// Returns `true` if the string represents a valid numeric value.
  ///
  /// Supports integers and decimal numbers.
  static bool isNumeric(String? value) {
    if (value == null) return false;
    return _numericRegExp.hasMatch(value);
  }

  /// Returns `true` if the number is greater than zero.
  static bool isPositive(num? value) {
    if (value == null) return false;
    return value > 0;
  }

  /// Returns `true` if the number is less than zero.
  static bool isNegative(num? value) {
    if (value == null) return false;
    return value < 0;
  }

  /// Returns `true` if the number is between [min] and [max] (inclusive).
  static bool isBetween(num? value, num min, num max) {
    if (value == null) return false;
    return value >= min && value <= max;
  }

  /// ---------------------------
  /// PHONE
  /// ---------------------------

  /// Validates whether the phone number is a 10-digit numeric value.
  static bool isValidPhone(String? phone) {
    if (phone == null || phone.isEmpty) return false;
    return _phoneRegExp.hasMatch(phone);
  }

  /// ---------------------------
  /// URL
  /// ---------------------------

  /// Validates a URL string.
  ///
  /// If [isSecuredUrl] is `true`, the URL must start with "https://".
  /// If [isSecuredUrl] is `false` or not provided, both "http://" and "https://" URLs are allowed.
  ///
  /// Returns `true` if the URL is valid according to the rules, `false` otherwise.
  static bool isValidUrl(String? url, {bool isSecuredUrl = false}) {
    if (url == null || url.isEmpty) return false;

    // First, check if the URL matches the general pattern
    if (!_urlRegExp.hasMatch(url)) return false;

    // If HTTPS is required, enforce it
    if (isSecuredUrl && !url.toLowerCase().startsWith('https://')) {
      return false;
    }

    return true;
  }

  /// ---------------------------
  /// DATE & TIME
  /// ---------------------------

  /// Returns `true` if the given date is in the past.
  static bool isPastDate(DateTime? date) {
    if (date == null) return false;
    return date.isBefore(DateTime.now());
  }

  /// Returns `true` if the given date is in the future.
  static bool isFutureDate(DateTime? date) {
    if (date == null) return false;
    return date.isAfter(DateTime.now());
  }

  /// Checks if the user is an adult based on [dateOfBirth].
  ///
  /// The default minimum age is 18 years.
  static bool isAdult(DateTime? dateOfBirth, {int minAge = 18}) {
    if (dateOfBirth == null) return false;
    final today = DateTime.now();
    final age = today.year - dateOfBirth.year;
    return age >= minAge;
  }

  /// ---------------------------
  /// BOOLEAN
  /// ---------------------------

  /// Returns `true` if the value is explicitly `true`.
  static bool isTrue(bool? value) => value == true;

  /// Returns `true` if the value is explicitly `false`.
  static bool isFalse(bool? value) => value == false;

  /// ---------------------------
  /// COLLECTION
  /// ---------------------------

  /// Returns `true` if the list is `null` or empty.
  static bool isListNullOrEmpty<T>(List<T>? list) {
    return list == null || list.isEmpty;
  }

  /// Returns `true` if the list contains at least [min] items.
  static bool hasMinItems<T>(List<T>? list, int min) {
    if (list == null) return false;
    return list.length >= min;
  }

  /// Returns `true` if the list contains at most [max] items.
  static bool hasMaxItems<T>(List<T>? list, int max) {
    if (list == null) return false;
    return list.length <= max;
  }
}
