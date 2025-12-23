import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityUtils {
  static final Connectivity _connectivity = Connectivity();

  static Future<bool> isConnected() async {
    final result = await _connectivity.checkConnectivity();
    if (result == ConnectivityResult.none) {
      return false;
    }
    // You could add a ping to google.com here for robust check
    return true;
  }

  static Stream<ConnectivityResult> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged;
}
