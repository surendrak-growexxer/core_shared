import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/foundation/validators.dart';

void main() {
  group('Validators', () {
    group('isNullOrEmpty', () {
      test('returns true for null', () {
        expect(Validators.isNullOrEmpty(null), isTrue);
      });

      test('returns true for empty string', () {
        expect(Validators.isNullOrEmpty(''), isTrue);
      });

      test('returns true for whitespace only', () {
        expect(Validators.isNullOrEmpty('   '), isTrue);
      });

      test('returns false for non-empty string', () {
        expect(Validators.isNullOrEmpty('hello'), isFalse);
      });
    });

    group('hasMinLength', () {
      test('returns true when length equals minLength', () {
        expect(Validators.hasMinLength('hello', 5), isTrue);
      });

      test('returns true when length exceeds minLength', () {
        expect(Validators.hasMinLength('hello', 3), isTrue);
      });

      test('returns false when length is less than minLength', () {
        expect(Validators.hasMinLength('hi', 5), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.hasMinLength(null, 5), isFalse);
      });
    });

    group('hasMaxLength', () {
      test('returns true when length equals maxLength', () {
        expect(Validators.hasMaxLength('hello', 5), isTrue);
      });

      test('returns true when length is less than maxLength', () {
        expect(Validators.hasMaxLength('hi', 5), isTrue);
      });

      test('returns false when length exceeds maxLength', () {
        expect(Validators.hasMaxLength('hello', 3), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.hasMaxLength(null, 5), isFalse);
      });
    });

    group('hasExactLength', () {
      test('returns true when length matches', () {
        expect(Validators.hasExactLength('hello', 5), isTrue);
      });

      test('returns false when length does not match', () {
        expect(Validators.hasExactLength('hi', 5), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.hasExactLength(null, 5), isFalse);
      });
    });

    group('isValidEmail', () {
      test('returns true for valid email', () {
        expect(Validators.isValidEmail('test@example.com'), isTrue);
      });

      test('returns false for invalid email', () {
        expect(Validators.isValidEmail('invalid-email'), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isValidEmail(null), isFalse);
      });

      test('returns false for empty string', () {
        expect(Validators.isValidEmail(''), isFalse);
      });

      test('returns false for email without @', () {
        expect(Validators.isValidEmail('testexample.com'), isFalse);
      });

      test('returns false for email without domain', () {
        expect(Validators.isValidEmail('test@'), isFalse);
      });
    });

    group('isValidPassword', () {
      test('returns true for valid password', () {
        expect(Validators.isValidPassword('Password123'), isTrue);
      });

      test('returns false for short password', () {
        expect(Validators.isValidPassword('Pass1'), isFalse);
      });

      test('returns false for password without number', () {
        expect(Validators.isValidPassword('Password'), isFalse);
      });

      test('returns false for password without letter', () {
        expect(Validators.isValidPassword('12345678'), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isValidPassword(null), isFalse);
      });
    });

    group('hasUppercase', () {
      test('returns true for string with uppercase', () {
        expect(Validators.hasUppercase('Hello'), isTrue);
      });

      test('returns false for string without uppercase', () {
        expect(Validators.hasUppercase('hello'), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.hasUppercase(null), isFalse);
      });
    });

    group('hasLowercase', () {
      test('returns true for string with lowercase', () {
        expect(Validators.hasLowercase('Hello'), isTrue);
      });

      test('returns false for string without lowercase', () {
        expect(Validators.hasLowercase('HELLO'), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.hasLowercase(null), isFalse);
      });
    });

    group('hasNumber', () {
      test('returns true for string with number', () {
        expect(Validators.hasNumber('Hello123'), isTrue);
      });

      test('returns false for string without number', () {
        expect(Validators.hasNumber('Hello'), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.hasNumber(null), isFalse);
      });
    });

    group('hasSpecialCharacter', () {
      test('returns true for string with special character', () {
        expect(Validators.hasSpecialCharacter('Hello!'), isTrue);
      });

      test('returns false for string without special character', () {
        expect(Validators.hasSpecialCharacter('Hello'), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.hasSpecialCharacter(null), isFalse);
      });
    });

    group('isNumeric', () {
      test('returns true for integer string', () {
        expect(Validators.isNumeric('123'), isTrue);
      });

      test('returns true for decimal string', () {
        expect(Validators.isNumeric('123.45'), isTrue);
      });

      test('returns true for negative number', () {
        expect(Validators.isNumeric('-123'), isTrue);
      });

      test('returns false for non-numeric string', () {
        expect(Validators.isNumeric('abc'), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isNumeric(null), isFalse);
      });
    });

    group('isPositive', () {
      test('returns true for positive number', () {
        expect(Validators.isPositive(5), isTrue);
      });

      test('returns false for zero', () {
        expect(Validators.isPositive(0), isFalse);
      });

      test('returns false for negative number', () {
        expect(Validators.isPositive(-5), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isPositive(null), isFalse);
      });
    });

    group('isNegative', () {
      test('returns true for negative number', () {
        expect(Validators.isNegative(-5), isTrue);
      });

      test('returns false for zero', () {
        expect(Validators.isNegative(0), isFalse);
      });

      test('returns false for positive number', () {
        expect(Validators.isNegative(5), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isNegative(null), isFalse);
      });
    });

    group('isBetween', () {
      test('returns true when value is between min and max', () {
        expect(Validators.isBetween(5, 1, 10), isTrue);
      });

      test('returns true when value equals min', () {
        expect(Validators.isBetween(1, 1, 10), isTrue);
      });

      test('returns true when value equals max', () {
        expect(Validators.isBetween(10, 1, 10), isTrue);
      });

      test('returns false when value is below min', () {
        expect(Validators.isBetween(0, 1, 10), isFalse);
      });

      test('returns false when value is above max', () {
        expect(Validators.isBetween(11, 1, 10), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isBetween(null, 1, 10), isFalse);
      });
    });

    group('isValidPhone', () {
      test('returns true for valid 10-digit phone', () {
        expect(Validators.isValidPhone('1234567890'), isTrue);
      });

      test('returns false for phone with less than 10 digits', () {
        expect(Validators.isValidPhone('123456789'), isFalse);
      });

      test('returns false for phone with more than 10 digits', () {
        expect(Validators.isValidPhone('12345678901'), isFalse);
      });

      test('returns false for phone with non-numeric characters', () {
        expect(Validators.isValidPhone('123-456-7890'), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isValidPhone(null), isFalse);
      });
    });

    group('isValidUrl', () {
      test('returns true for valid http URL', () {
        expect(Validators.isValidUrl('http://example.com'), isTrue);
      });

      test('returns true for valid https URL', () {
        expect(Validators.isValidUrl('https://example.com'), isTrue);
      });

      test('returns false for invalid URL', () {
        expect(Validators.isValidUrl('not-a-url'), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isValidUrl(null), isFalse);
      });

      test('returns false for http when https required', () {
        expect(
          Validators.isValidUrl('http://example.com', isSecuredUrl: true),
          isFalse,
        );
      });

      test('returns true for https when https required', () {
        expect(
          Validators.isValidUrl('https://example.com', isSecuredUrl: true),
          isTrue,
        );
      });
    });

    group('isPastDate', () {
      test('returns true for past date', () {
        final pastDate = DateTime.now().subtract(const Duration(days: 1));
        expect(Validators.isPastDate(pastDate), isTrue);
      });

      test('returns false for future date', () {
        final futureDate = DateTime.now().add(const Duration(days: 1));
        expect(Validators.isPastDate(futureDate), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isPastDate(null), isFalse);
      });
    });

    group('isFutureDate', () {
      test('returns true for future date', () {
        final futureDate = DateTime.now().add(const Duration(days: 1));
        expect(Validators.isFutureDate(futureDate), isTrue);
      });

      test('returns false for past date', () {
        final pastDate = DateTime.now().subtract(const Duration(days: 1));
        expect(Validators.isFutureDate(pastDate), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isFutureDate(null), isFalse);
      });
    });

    group('isAdult', () {
      test('returns true for adult', () {
        final dateOfBirth = DateTime.now().subtract(
          const Duration(days: 365 * 20),
        );
        expect(Validators.isAdult(dateOfBirth), isTrue);
      });

      test('returns false for minor', () {
        final dateOfBirth = DateTime.now().subtract(
          const Duration(days: 365 * 10),
        );
        expect(Validators.isAdult(dateOfBirth), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isAdult(null), isFalse);
      });

      test('uses custom minAge', () {
        final dateOfBirth = DateTime.now().subtract(
          const Duration(days: 365 * 16),
        );
        expect(Validators.isAdult(dateOfBirth, minAge: 21), isFalse);
      });
    });

    group('isTrue', () {
      test('returns true for true value', () {
        expect(Validators.isTrue(true), isTrue);
      });

      test('returns false for false value', () {
        expect(Validators.isTrue(false), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isTrue(null), isFalse);
      });
    });

    group('isFalse', () {
      test('returns true for false value', () {
        expect(Validators.isFalse(false), isTrue);
      });

      test('returns false for true value', () {
        expect(Validators.isFalse(true), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.isFalse(null), isFalse);
      });
    });

    group('isListNullOrEmpty', () {
      test('returns true for null list', () {
        expect(Validators.isListNullOrEmpty(null), isTrue);
      });

      test('returns true for empty list', () {
        expect(Validators.isListNullOrEmpty(<int>[]), isTrue);
      });

      test('returns false for non-empty list', () {
        expect(Validators.isListNullOrEmpty([1, 2, 3]), isFalse);
      });
    });

    group('hasMinItems', () {
      test('returns true when list has min items', () {
        expect(Validators.hasMinItems([1, 2, 3], 3), isTrue);
      });

      test('returns true when list has more than min items', () {
        expect(Validators.hasMinItems([1, 2, 3], 2), isTrue);
      });

      test('returns false when list has less than min items', () {
        expect(Validators.hasMinItems([1, 2], 3), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.hasMinItems(null, 3), isFalse);
      });
    });

    group('hasMaxItems', () {
      test('returns true when list has max items', () {
        expect(Validators.hasMaxItems([1, 2, 3], 3), isTrue);
      });

      test('returns true when list has less than max items', () {
        expect(Validators.hasMaxItems([1, 2], 3), isTrue);
      });

      test('returns false when list has more than max items', () {
        expect(Validators.hasMaxItems([1, 2, 3], 2), isFalse);
      });

      test('returns false for null', () {
        expect(Validators.hasMaxItems(null, 3), isFalse);
      });
    });
  });
}
