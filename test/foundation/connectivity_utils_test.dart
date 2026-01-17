import 'package:flutter_test/flutter_test.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:core_shared/src/foundation/connectivity_utils.dart';

void main() {
  group('ConnectivityUtils', () {
    test('onConnectivityChanged returns Stream', () {
      final stream = ConnectivityUtils.onConnectivityChanged;
      expect(stream, isA<Stream<ConnectivityResult>>());
    });

    // Note: isConnected requires platform channels which aren't available in unit tests
    // The method exists and is part of the public API, but cannot be tested without
    // platform channel mocks. Integration tests would be needed for full coverage.
  });
}
