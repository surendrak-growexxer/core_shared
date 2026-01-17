import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/platform/platform_utils.dart';

void main() {
  group('PlatformUtils', () {
    test('isWeb returns boolean', () {
      expect(PlatformUtils.isWeb, isA<bool>());
    });

    test('isAndroid returns boolean', () {
      expect(PlatformUtils.isAndroid, isA<bool>());
    });

    test('isIOS returns boolean', () {
      expect(PlatformUtils.isIOS, isA<bool>());
    });

    test('isMacOS returns boolean', () {
      expect(PlatformUtils.isMacOS, isA<bool>());
    });

    test('isWindows returns boolean', () {
      expect(PlatformUtils.isWindows, isA<bool>());
    });

    test('isLinux returns boolean', () {
      expect(PlatformUtils.isLinux, isA<bool>());
    });

    test('isFuchsia returns boolean', () {
      expect(PlatformUtils.isFuchsia, isA<bool>());
    });

    test('isDesktop returns boolean', () {
      expect(PlatformUtils.isDesktop, isA<bool>());
    });

    test('isMobile returns boolean', () {
      expect(PlatformUtils.isMobile, isA<bool>());
    });

    test('isDesktop is true when isMacOS, isWindows, or isLinux is true', () {
      // This test verifies the logic, actual value depends on test environment
      final isDesktop =
          PlatformUtils.isMacOS ||
          PlatformUtils.isWindows ||
          PlatformUtils.isLinux;
      expect(PlatformUtils.isDesktop, equals(isDesktop));
    });

    test('isMobile is true when isAndroid or isIOS is true', () {
      // This test verifies the logic, actual value depends on test environment
      final isMobile = PlatformUtils.isAndroid || PlatformUtils.isIOS;
      expect(PlatformUtils.isMobile, equals(isMobile));
    });
  });
}
