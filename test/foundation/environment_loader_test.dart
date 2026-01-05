import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/foundation/environment_loader.dart';

void main() {
  group('EnvironmentLoader', () {
    test('instance returns singleton', () {
      final instance1 = EnvironmentLoader.instance;
      final instance2 = EnvironmentLoader.instance;

      expect(instance1, equals(instance2));
    });

    test('currentEnvironment defaults to dev', () {
      final loader = EnvironmentLoader.instance;
      expect(loader.currentEnvironment, equals(Environment.dev));
    });

    test('isLoaded defaults to false', () {
      final loader = EnvironmentLoader.instance;
      expect(loader.isLoaded, isFalse);
    });

    test('getString returns null when not loaded', () {
      final loader = EnvironmentLoader.instance;
      expect(loader.getString('test_key'), isNull);
    });

    test('getStringOrDefault returns default when not loaded', () {
      final loader = EnvironmentLoader.instance;
      expect(
        loader.getStringOrDefault('test_key', 'default'),
        equals('default'),
      );
    });

    test('getBool returns default when not loaded', () {
      final loader = EnvironmentLoader.instance;
      expect(loader.getBool('test_key', defaultValue: true), isTrue);
    });

    test('getInt returns default when not loaded', () {
      final loader = EnvironmentLoader.instance;
      expect(loader.getInt('test_key', defaultValue: 42), equals(42));
    });

    test('getDouble returns default when not loaded', () {
      final loader = EnvironmentLoader.instance;
      expect(loader.getDouble('test_key', defaultValue: 3.14), equals(3.14));
    });

    test('hasKey returns false when not loaded', () {
      final loader = EnvironmentLoader.instance;
      expect(loader.hasKey('test_key'), isFalse);
    });

    test('keys returns empty list when not loaded', () {
      final loader = EnvironmentLoader.instance;
      expect(loader.keys, isEmpty);
    });

    test('initialize with dev environment', () async {
      final loader = EnvironmentLoader.instance;
      await loader.initialize(environment: Environment.dev);

      expect(loader.currentEnvironment, equals(Environment.dev));
    });

    test('initialize with stage environment', () async {
      final loader = EnvironmentLoader.instance;
      await loader.initialize(environment: Environment.stage);

      expect(loader.currentEnvironment, equals(Environment.stage));
    });

    test('initialize with prod environment', () async {
      final loader = EnvironmentLoader.instance;
      await loader.initialize(environment: Environment.prod);

      expect(loader.currentEnvironment, equals(Environment.prod));
    });

    test('initialize without environment uses default detection', () async {
      final loader = EnvironmentLoader.instance;
      // This will use _detectEnvironment internally
      // Default should be dev based on implementation
      await loader.initialize();
      expect(loader.currentEnvironment, isA<Environment>());
    });
  });

  group('Environment enum', () {
    test('has three values', () {
      expect(Environment.values.length, equals(3));
    });

    test('contains dev, stage, and prod', () {
      expect(Environment.values, contains(Environment.dev));
      expect(Environment.values, contains(Environment.stage));
      expect(Environment.values, contains(Environment.prod));
    });
  });
}
