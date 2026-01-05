import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/extensions/iterable_extensions.dart';

void main() {
  group('IterableExtensions', () {
    group('firstWhereOrNull', () {
      test('returns first matching element', () {
        final list = [1, 2, 3, 4, 5];
        final result = list.firstWhereOrNull((x) => x > 3);

        expect(result, equals(4));
      });

      test('returns null when no element matches', () {
        final list = [1, 2, 3];
        final result = list.firstWhereOrNull((x) => x > 10);

        expect(result, isNull);
      });

      test('returns null for empty list', () {
        final list = <int>[];
        final result = list.firstWhereOrNull((x) => x > 0);

        expect(result, isNull);
      });

      test('returns first element when all match', () {
        final list = [1, 2, 3];
        final result = list.firstWhereOrNull((x) => x > 0);

        expect(result, equals(1));
      });

      test('works with strings', () {
        final list = ['apple', 'banana', 'cherry'];
        final result = list.firstWhereOrNull((x) => x.startsWith('b'));

        expect(result, equals('banana'));
      });
    });

    group('separateBy', () {
      test('separates elements with separator', () {
        final list = [1, 2, 3];
        final result = list.separateBy(0).toList();

        expect(result, equals([1, 0, 2, 0, 3]));
      });

      test('returns empty list for empty iterable', () {
        final list = <int>[];
        final result = list.separateBy(0).toList();

        expect(result, isEmpty);
      });

      test('returns single element without separator', () {
        final list = [1];
        final result = list.separateBy(0).toList();

        expect(result, equals([1]));
      });

      test('works with strings', () {
        final list = ['a', 'b', 'c'];
        final result = list.separateBy('-').toList();

        expect(result, equals(['a', '-', 'b', '-', 'c']));
      });

      test('works with different separator types', () {
        final list = [1, 2];
        final result = list.separateBy(999).toList();

        expect(result, equals([1, 999, 2]));
      });
    });

    group('ScopeFunctions', () {
      group('let', () {
        test('applies function to value and returns result', () {
          final result = 5.let((x) => x * 2);

          expect(result, equals(10));
        });

        test('works with strings', () {
          final result = 'hello'.let((s) => s.toUpperCase());

          expect(result, equals('HELLO'));
        });

        test('works with non-null values', () {
          const str = 'hello';
          final result = str.let((s) => s.length);

          expect(result, equals(5));
        });

        test('works with complex transformations', () {
          final result = [
            1,
            2,
            3,
          ].let((list) => list.map((x) => x * 2).toList());

          expect(result, equals([2, 4, 6]));
        });
      });
    });
  });
}
