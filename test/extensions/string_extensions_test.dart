import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/extensions/string_extensions.dart';

void main() {
  group('StringExtensions', () {
    group('isNullOrEmpty', () {
      test('returns true for null string', () {
        String? str;
        expect(str.isNullOrEmpty, isTrue);
      });

      test('returns true for empty string', () {
        expect(''.isNullOrEmpty, isTrue);
      });

      test('returns false for non-empty string', () {
        expect('hello'.isNullOrEmpty, isFalse);
      });

      test('returns false for string with whitespace', () {
        expect(' '.isNullOrEmpty, isFalse);
      });
    });

    group('isNotNullOrEmpty', () {
      test('returns false for null string', () {
        String? str;
        expect(str.isNotNullOrEmpty, isFalse);
      });

      test('returns false for empty string', () {
        expect(''.isNotNullOrEmpty, isFalse);
      });

      test('returns true for non-empty string', () {
        expect('hello'.isNotNullOrEmpty, isTrue);
      });

      test('returns true for string with whitespace', () {
        expect(' '.isNotNullOrEmpty, isTrue);
      });
    });

    group('capitalize', () {
      test('capitalizes first letter of string', () {
        expect('hello'.capitalize, equals('Hello'));
      });

      test('handles already capitalized string', () {
        expect('Hello'.capitalize, equals('Hello'));
      });

      test('handles single character', () {
        expect('h'.capitalize, equals('H'));
      });

      test('handles empty string', () {
        expect(''.capitalize, equals(''));
      });

      test('handles null string', () {
        String? str;
        expect(str.capitalize, equals(''));
      });

      test('handles string with numbers', () {
        expect('hello123'.capitalize, equals('Hello123'));
      });

      test('handles string starting with number', () {
        expect('123hello'.capitalize, equals('123hello'));
      });
    });

    group('titleCase', () {
      test('converts single word to title case', () {
        expect('hello'.titleCase, equals('Hello'));
      });

      test('converts multiple words to title case', () {
        expect('hello world'.titleCase, equals('Hello World'));
      });

      test('handles already title cased string', () {
        expect('Hello World'.titleCase, equals('Hello World'));
      });

      test('handles mixed case string', () {
        expect('hELLo woRLd'.titleCase, equals('HELLo WoRLd'));
      });

      test('handles empty string', () {
        expect(''.titleCase, equals(''));
      });

      test('handles null string', () {
        String? str;
        expect(str.titleCase, equals(''));
      });

      test('handles string with multiple spaces', () {
        expect('hello   world'.titleCase, equals('Hello   World'));
      });

      test('handles single character words', () {
        expect('a b c'.titleCase, equals('A B C'));
      });
    });
  });
}
