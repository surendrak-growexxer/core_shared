import 'network_client.dart';
import 'network_engine.dart';

class NetworkService {
  NetworkService._();

  static final NetworkService instance = NetworkService._();

  late final NetworkClient _client;
  bool _initialized = false;

  void initialize({required NetworkEngine engine}) {
    if (_initialized) return;
    _client = NetworkClient(engine);
    _initialized = true;
  }

  NetworkClient get client {
    if (!_initialized) {
      throw StateError('NetworkService is not initialized');
    }
    return _client;
  }
}
