import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:core_shared/src/error/exceptions.dart';
import 'network_engine.dart';
import 'network_config.dart';
import 'network_interceptor.dart';

class HttpHttpEngine implements NetworkEngine {
  final http.Client _client;
  final NetworkConfig _config;
  final List<NetworkInterceptor> interceptors;

  HttpHttpEngine(
    this._client, {
    required NetworkConfig config,
    this.interceptors = const [],
  }) : _config = config;

  Map<String, String> _applyInterceptors(
    String path,
    Map<String, dynamic>? headers,
  ) {
    final mergedHeaders = <String, String>{};
    headers?.forEach((key, value) {
      mergedHeaders[key] = value.toString();
    });
    for (final i in interceptors) {
      i.onRequest(path, mergedHeaders);
    }
    return mergedHeaders;
  }

  void _onResponse(dynamic response) {
    for (final i in interceptors) {
      i.onResponse(response);
    }
  }

  void _onError(dynamic error) {
    for (final i in interceptors) {
      i.onError(error);
    }
  }

  void _checkResponseStatus(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      _onResponse(response);
      return;
    }

    // Try to parse error message from response
    String errorMessage = 'Server error';
    try {
      final errorData = jsonDecode(response.body);
      if (errorData is Map) {
        if (errorData.containsKey('message')) {
          errorMessage = errorData['message'].toString();
        } else if (errorData.containsKey('error')) {
          errorMessage = errorData['error'].toString();
        } else if (errorData.containsKey('msg')) {
          errorMessage = errorData['msg'].toString();
        } else {
          // Log the full error response for debugging
          errorMessage = errorData.toString();
        }
      }
    } catch (_) {
      errorMessage = response.reasonPhrase ?? 'Server error';
    }

    AppException exception;
    if (response.statusCode == 401) {
      exception = UnauthorizedException(
        errorMessage,
        code: response.statusCode.toString(),
        originalError: response,
      );
    } else {
      exception = ServerException(
        errorMessage,
        code: response.statusCode.toString(),
        originalError: response,
      );
    }

    _onError(exception);
    throw exception;
  }

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final uri = Uri.parse(
        '${_config.baseUrl}$path',
      ).replace(queryParameters: query);

      final response = await _client
          .get(uri, headers: _applyInterceptors(uri.toString(), headers))
          .timeout(_config.timeout);

      _checkResponseStatus(response);

      final decoded = jsonDecode(response.body);
      return decoded;
    } catch (e) {
      if (e is! AppException) {
        _onError(e);
      }
      rethrow;
    }
  }

  @override
  Future<dynamic> post(
    String path, {
    body,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final uri = Uri.parse('${_config.baseUrl}$path');
      final requestHeaders = _applyInterceptors(uri.toString(), headers);
      requestHeaders['Content-Type'] = 'application/json';

      final response = await _client
          .post(uri, body: jsonEncode(body), headers: requestHeaders)
          .timeout(_config.timeout);

      _checkResponseStatus(response);

      final decoded = jsonDecode(response.body);
      return decoded;
    } catch (e) {
      if (e is! AppException) {
        _onError(e);
      }
      rethrow;
    }
  }

  @override
  Future<dynamic> put(
    String path, {
    body,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final uri = Uri.parse('${_config.baseUrl}$path');
      final requestHeaders = _applyInterceptors(uri.toString(), headers);
      requestHeaders['Content-Type'] = 'application/json';

      final response = await _client
          .put(uri, body: jsonEncode(body), headers: requestHeaders)
          .timeout(_config.timeout);

      _checkResponseStatus(response);

      final decoded = jsonDecode(response.body);
      return decoded;
    } catch (e) {
      if (e is! AppException) {
        _onError(e);
      }
      rethrow;
    }
  }

  @override
  Future<dynamic> delete(
    String path, {
    body,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final uri = Uri.parse('${_config.baseUrl}$path');

      final response = await _client
          .delete(
            uri,
            body: jsonEncode(body),
            headers: _applyInterceptors(uri.toString(), headers),
          )
          .timeout(_config.timeout);

      _checkResponseStatus(response);

      final decoded = jsonDecode(response.body);
      return decoded;
    } catch (e) {
      if (e is! AppException) {
        _onError(e);
      }
      rethrow;
    }
  }
}
