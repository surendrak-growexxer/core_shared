import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/security/secure_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Mock FlutterSecureStorage for testing
class MockFlutterSecureStorage extends FlutterSecureStorage {
  final Map<String, String> _storage = {};

  MockFlutterSecureStorage() : super();

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _storage.remove(key);
    } else {
      _storage[key] = value;
    }
  }

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    return _storage[key];
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _storage.remove(key);
  }

  @override
  Future<void> deleteAll({
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _storage.clear();
  }
}

// Simple mock for testing abstract interface
class TestSecureStorage implements SecureStorage {
  final Map<String, String> _storage = {};

  @override
  Future<void> write({required String key, required String value}) async {
    _storage[key] = value;
  }

  @override
  Future<String?> read({required String key}) async {
    return _storage[key];
  }

  @override
  Future<void> delete({required String key}) async {
    _storage.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    _storage.clear();
  }
}

void main() {
  group('SecureStorage', () {
    late TestSecureStorage secureStorage;

    setUp(() {
      secureStorage = TestSecureStorage();
    });

    test('writes and reads value', () async {
      await secureStorage.write(key: 'test_key', value: 'test_value');
      final value = await secureStorage.read(key: 'test_key');
      expect(value, equals('test_value'));
    });

    test('returns null for non-existent key', () async {
      final value = await secureStorage.read(key: 'non_existent_key');
      expect(value, isNull);
    });

    test('deletes existing key', () async {
      await secureStorage.write(key: 'test_key', value: 'test_value');
      await secureStorage.delete(key: 'test_key');
      final value = await secureStorage.read(key: 'test_key');
      expect(value, isNull);
    });

    test('deletes all keys', () async {
      await secureStorage.write(key: 'key1', value: 'value1');
      await secureStorage.write(key: 'key2', value: 'value2');
      await secureStorage.deleteAll();

      final value1 = await secureStorage.read(key: 'key1');
      final value2 = await secureStorage.read(key: 'key2');

      expect(value1, isNull);
      expect(value2, isNull);
    });
  });

  group('SecureStorageImpl', () {
    late MockFlutterSecureStorage mockFlutterStorage;
    late SecureStorageImpl storage;

    setUp(() {
      mockFlutterStorage = MockFlutterSecureStorage();
      storage = SecureStorageImpl(storage: mockFlutterStorage);
    });

    test('creates with default FlutterSecureStorage', () {
      const storage = SecureStorageImpl();
      expect(storage, isA<SecureStorageImpl>());
    });

    test('creates with custom FlutterSecureStorage', () {
      final customStorage = MockFlutterSecureStorage();
      final storage = SecureStorageImpl(storage: customStorage);
      expect(storage, isA<SecureStorageImpl>());
    });

    test('implements SecureStorage interface', () {
      expect(storage, isA<SecureStorage>());
    });

    test('write stores value correctly', () async {
      await storage.write(key: 'test_key', value: 'test_value');
      final value = await mockFlutterStorage.read(key: 'test_key');
      expect(value, equals('test_value'));
    });

    test('read retrieves stored value', () async {
      await mockFlutterStorage.write(key: 'test_key', value: 'test_value');
      final value = await storage.read(key: 'test_key');
      expect(value, equals('test_value'));
    });

    test('read returns null for non-existent key', () async {
      final value = await storage.read(key: 'non_existent_key');
      expect(value, isNull);
    });

    test('delete removes key', () async {
      await storage.write(key: 'test_key', value: 'test_value');
      await storage.delete(key: 'test_key');
      final value = await storage.read(key: 'test_key');
      expect(value, isNull);
    });

    test('deleteAll removes all keys', () async {
      await storage.write(key: 'key1', value: 'value1');
      await storage.write(key: 'key2', value: 'value2');
      await storage.deleteAll();

      final value1 = await storage.read(key: 'key1');
      final value2 = await storage.read(key: 'key2');

      expect(value1, isNull);
      expect(value2, isNull);
    });

    test('write overwrites existing value', () async {
      await storage.write(key: 'test_key', value: 'value1');
      await storage.write(key: 'test_key', value: 'value2');
      final value = await storage.read(key: 'test_key');
      expect(value, equals('value2'));
    });

    test('multiple write operations work correctly', () async {
      await storage.write(key: 'key1', value: 'value1');
      await storage.write(key: 'key2', value: 'value2');
      await storage.write(key: 'key3', value: 'value3');

      expect(await storage.read(key: 'key1'), equals('value1'));
      expect(await storage.read(key: 'key2'), equals('value2'));
      expect(await storage.read(key: 'key3'), equals('value3'));
    });

    test('read after write returns correct value', () async {
      await storage.write(key: 'test_key', value: 'test_value');
      final value = await storage.read(key: 'test_key');
      expect(value, equals('test_value'));
    });

    test('delete after write removes the key', () async {
      await storage.write(key: 'test_key', value: 'test_value');
      await storage.delete(key: 'test_key');
      final value = await storage.read(key: 'test_key');
      expect(value, isNull);
    });

    test('deleteAll after multiple writes clears everything', () async {
      await storage.write(key: 'key1', value: 'value1');
      await storage.write(key: 'key2', value: 'value2');
      await storage.write(key: 'key3', value: 'value3');
      await storage.deleteAll();

      expect(await storage.read(key: 'key1'), isNull);
      expect(await storage.read(key: 'key2'), isNull);
      expect(await storage.read(key: 'key3'), isNull);
    });

    test('write with empty string', () async {
      await storage.write(key: 'empty_key', value: '');
      final value = await storage.read(key: 'empty_key');
      expect(value, equals(''));
    });

    test('write with special characters', () async {
      const specialValue = '!@#\$%^&*()_+-=[]{}|;:,.<>?';
      await storage.write(key: 'special_key', value: specialValue);
      final value = await storage.read(key: 'special_key');
      expect(value, equals(specialValue));
    });

    test('delete non-existent key does not throw', () async {
      await storage.delete(key: 'non_existent_key');
      // Should not throw
      expect(await storage.read(key: 'non_existent_key'), isNull);
    });

    test('deleteAll on empty storage does not throw', () async {
      await storage.deleteAll();
      // Should not throw
      expect(await storage.read(key: 'any_key'), isNull);
    });

    test('uses provided FlutterSecureStorage instance', () async {
      final customStorage = MockFlutterSecureStorage();
      final storageImpl = SecureStorageImpl(storage: customStorage);

      await storageImpl.write(key: 'test_key', value: 'test_value');
      final value = await customStorage.read(key: 'test_key');
      expect(value, equals('test_value'));
    });

    test('constructor with null storage uses default', () {
      const storage = SecureStorageImpl(storage: null);
      expect(storage, isA<SecureStorageImpl>());
    });

    test('default constructor creates instance with FlutterSecureStorage', () {
      const storage = SecureStorageImpl();
      expect(storage, isA<SecureStorageImpl>());
      expect(storage, isA<SecureStorage>());
    });

    test('all methods are callable on default instance', () async {
      const storage = SecureStorageImpl();
      // Methods should exist and be callable
      expect(storage.write, isA<Function>());
      expect(storage.read, isA<Function>());
      expect(storage.delete, isA<Function>());
      expect(storage.deleteAll, isA<Function>());
    });

    test('write method calls underlying storage', () async {
      await storage.write(key: 'test', value: 'value');
      // Verify it was called by checking mock
      final value = await mockFlutterStorage.read(key: 'test');
      expect(value, equals('value'));
    });

    test('read method calls underlying storage', () async {
      await mockFlutterStorage.write(key: 'test', value: 'value');
      final value = await storage.read(key: 'test');
      expect(value, equals('value'));
    });

    test('delete method calls underlying storage', () async {
      await mockFlutterStorage.write(key: 'test', value: 'value');
      await storage.delete(key: 'test');
      final value = await mockFlutterStorage.read(key: 'test');
      expect(value, isNull);
    });

    test('deleteAll method calls underlying storage', () async {
      await mockFlutterStorage.write(key: 'test1', value: 'value1');
      await mockFlutterStorage.write(key: 'test2', value: 'value2');
      await storage.deleteAll();
      expect(await mockFlutterStorage.read(key: 'test1'), isNull);
      expect(await mockFlutterStorage.read(key: 'test2'), isNull);
    });
  });
}
