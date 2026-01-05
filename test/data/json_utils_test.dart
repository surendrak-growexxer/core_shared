import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/data/json_utils.dart';

void main() {
  group('JsonUtils', () {
    group('safeParse', () {
      test('parses valid JSON string correctly', () {
        const jsonString = '{"name": "John", "age": 30}';
        final result = JsonUtils.safeParse(jsonString);

        expect(result, isNotNull);
        expect(result!['name'], equals('John'));
        expect(result['age'], equals(30));
      });

      test('parses complex JSON correctly', () {
        const jsonString = '''
        {
          "users": [
            {"id": 1, "name": "Alice"},
            {"id": 2, "name": "Bob"}
          ],
          "count": 2
        }
        ''';
        final result = JsonUtils.safeParse(jsonString);

        expect(result, isNotNull);
        expect(result!['count'], equals(2));
        expect(result['users'], isA<List>());
      });

      test('returns null for invalid JSON string', () {
        const invalidJson = '{name: "John"}';
        final result = JsonUtils.safeParse(invalidJson);

        expect(result, isNull);
      });

      test('returns null for empty string', () {
        final result = JsonUtils.safeParse('');

        expect(result, isNull);
      });

      test('returns null for malformed JSON', () {
        const malformedJson = '{"name": "John"';
        final result = JsonUtils.safeParse(malformedJson);

        expect(result, isNull);
      });

      test('handles null values in JSON', () {
        const jsonString = '{"name": "John", "value": null}';
        final result = JsonUtils.safeParse(jsonString);

        expect(result, isNotNull);
        expect(result!['name'], equals('John'));
        expect(result['value'], isNull);
      });
    });

    group('safeEncode', () {
      test('encodes valid JSON map correctly', () {
        final json = {'name': 'John', 'age': 30};
        final result = JsonUtils.safeEncode(json);

        expect(result, isNotNull);
        expect(result, contains('"name":"John"'));
        expect(result, contains('"age":30'));
      });

      test('encodes complex JSON correctly', () {
        final json = {
          'users': [
            {'id': 1, 'name': 'Alice'},
            {'id': 2, 'name': 'Bob'},
          ],
          'count': 2,
        };
        final result = JsonUtils.safeEncode(json);

        expect(result, isNotNull);
        expect(result, contains('"count":2'));
      });

      test('returns null for null input', () {
        final result = JsonUtils.safeEncode(null);

        expect(result, isNull);
      });

      test('handles nested maps correctly', () {
        final json = {
          'user': {
            'profile': {'name': 'John', 'email': 'john@example.com'},
          },
        };
        final result = JsonUtils.safeEncode(json);

        expect(result, isNotNull);
        expect(result, contains('"name":"John"'));
        expect(result, contains('"email":"john@example.com"'));
      });

      test('handles lists correctly', () {
        final json = {
          'items': [1, 2, 3, 4, 5],
        };
        final result = JsonUtils.safeEncode(json);

        expect(result, isNotNull);
        expect(result, contains('[1,2,3,4,5]'));
      });
    });
  });
}
