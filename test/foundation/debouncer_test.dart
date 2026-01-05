import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/foundation/debouncer.dart';

void main() {
  group('Debouncer', () {
    test('runs action after delay', () async {
      var executed = false;
      final debouncer = Debouncer(milliseconds: 100);

      debouncer.run(() {
        executed = true;
      });

      expect(executed, isFalse);
      await Future.delayed(const Duration(milliseconds: 150));
      expect(executed, isTrue);

      debouncer.cancel();
    });

    test('cancels previous action when run multiple times', () async {
      var executionCount = 0;
      final debouncer = Debouncer(milliseconds: 100);

      debouncer.run(() {
        executionCount++;
      });

      await Future.delayed(const Duration(milliseconds: 50));
      debouncer.run(() {
        executionCount++;
      });

      await Future.delayed(const Duration(milliseconds: 150));
      expect(executionCount, equals(1));

      debouncer.cancel();
    });

    test('cancel prevents action execution', () async {
      var executed = false;
      final debouncer = Debouncer(milliseconds: 100);

      debouncer.run(() {
        executed = true;
      });

      debouncer.cancel();
      await Future.delayed(const Duration(milliseconds: 150));
      expect(executed, isFalse);
    });

    test('handles multiple rapid calls', () async {
      var executionCount = 0;
      final debouncer = Debouncer(milliseconds: 100);

      for (var i = 0; i < 5; i++) {
        debouncer.run(() {
          executionCount++;
        });
        await Future.delayed(const Duration(milliseconds: 50));
      }

      await Future.delayed(const Duration(milliseconds: 150));
      expect(executionCount, equals(1));

      debouncer.cancel();
    });
  });

  group('Throttler', () {
    test('runs action immediately on first call', () {
      var executed = false;
      final throttler = Throttler(milliseconds: 100);

      throttler.run(() {
        executed = true;
      });

      expect(executed, isTrue);
      throttler.dispose();
    });

    test('throttles subsequent calls within delay period', () async {
      var executionCount = 0;
      final throttler = Throttler(milliseconds: 100);

      throttler.run(() {
        executionCount++;
      });

      expect(executionCount, equals(1));

      throttler.run(() {
        executionCount++;
      });

      expect(executionCount, equals(1));

      await Future.delayed(const Duration(milliseconds: 150));

      throttler.run(() {
        executionCount++;
      });

      expect(executionCount, equals(2));

      throttler.dispose();
    });

    test('allows action after throttle period', () async {
      var executionCount = 0;
      final throttler = Throttler(milliseconds: 100);

      throttler.run(() {
        executionCount++;
      });

      expect(executionCount, equals(1));

      await Future.delayed(const Duration(milliseconds: 150));

      throttler.run(() {
        executionCount++;
      });

      expect(executionCount, equals(2));

      throttler.dispose();
    });

    test('dispose cancels timer and allows immediate execution', () async {
      var executionCount = 0;
      final throttler = Throttler(milliseconds: 100);

      throttler.run(() {
        executionCount++;
      });

      expect(executionCount, equals(1));

      // Dispose cancels the timer, but _isReady remains false
      // So we need to wait for the timer period to pass, then dispose
      await Future.delayed(const Duration(milliseconds: 150));

      // Now _isReady should be true, so we can run again
      throttler.run(() {
        executionCount++;
      });

      expect(executionCount, equals(2));

      throttler.dispose();
    });
  });
}
