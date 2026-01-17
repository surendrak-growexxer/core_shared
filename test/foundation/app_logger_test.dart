import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/foundation/app_logger.dart';

void main() {
  group('AppLogger', () {
    test('v method exists and can be called', () {
      expect(() => AppLogger.v('Test message'), returnsNormally);
    });

    test('d method exists and can be called', () {
      expect(() => AppLogger.d('Test message'), returnsNormally);
    });

    test('i method exists and can be called', () {
      expect(() => AppLogger.i('Test message'), returnsNormally);
    });

    test('w method exists and can be called', () {
      expect(() => AppLogger.w('Test message'), returnsNormally);
    });

    test('e method exists and can be called', () {
      expect(() => AppLogger.e('Test message'), returnsNormally);
    });

    test('f method exists and can be called', () {
      expect(() => AppLogger.f('Test message'), returnsNormally);
    });

    test('methods can be called with error', () {
      expect(
        () => AppLogger.e('Test message', Exception('Error')),
        returnsNormally,
      );
    });

    test('methods can be called with stackTrace', () {
      final stackTrace = StackTrace.current;
      expect(
        () => AppLogger.e('Test message', null, stackTrace),
        returnsNormally,
      );
    });
  });
}
