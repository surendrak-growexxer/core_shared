import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/network/network_config.dart';

void main() {
  group('NetworkConfig', () {
    test('creates with required baseUrl', () {
      const config = NetworkConfig(baseUrl: 'https://api.example.com');

      expect(config.baseUrl, equals('https://api.example.com'));
      expect(config.timeout, equals(const Duration(seconds: 60)));
    });

    test('creates with custom timeout', () {
      const config = NetworkConfig(
        baseUrl: 'https://api.example.com',
        timeout: Duration(seconds: 30),
      );

      expect(config.baseUrl, equals('https://api.example.com'));
      expect(config.timeout, equals(const Duration(seconds: 30)));
    });

    test('creates with different timeout values', () {
      const config1 = NetworkConfig(
        baseUrl: 'https://api.example.com',
        timeout: Duration(seconds: 10),
      );
      const config2 = NetworkConfig(
        baseUrl: 'https://api.example.com',
        timeout: Duration(seconds: 120),
      );

      expect(config1.timeout, equals(const Duration(seconds: 10)));
      expect(config2.timeout, equals(const Duration(seconds: 120)));
    });
  });
}




