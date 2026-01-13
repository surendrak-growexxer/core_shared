import 'dart:convert';
import 'dart:io';
import 'package:core_shared/core_shared.dart';
import 'package:http/http.dart' as http;

class HttpHttpEngine implements NetworkEngine {
  final http.Client _client;
  final NetworkConfig _config;
  final List<NetworkInterceptor> interceptors;

  HttpHttpEngine(
    this._client, {
    required NetworkConfig config,
    this.interceptors = const [],
  }) : _config = config;

  Future<Map<String, String>> _applyInterceptors(
    String path,
    Map<String, dynamic>? headers,
  ) async {
    final mergedHeaders = <String, String>{};

    // Add original headers first
    headers?.forEach((key, value) {
      if (value != null) {
        mergedHeaders[key] = value.toString();
      }
    });

    // Apply interceptors
    for (final interceptor in interceptors) {
      try {
        await interceptor.onRequest(path, mergedHeaders);
      } catch (e) {
        AppLogger.e('Error in interceptor: $e');
        // Continue with other interceptors even if one fails
      }
    }

    AppLogger.i('Merged headers: $mergedHeaders');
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

      final requestHeaders = await _applyInterceptors(uri.toString(), headers);
      AppLogger.i('consopleeeeeee $requestHeaders');
      final response = await _client
          .get(uri, headers: requestHeaders)
          .timeout(_config.timeout);
      AppLogger.i('responseee ${response.body}');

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
      final requestHeaders = await _applyInterceptors(uri.toString(), headers);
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
      final requestHeaders = await _applyInterceptors(uri.toString(), headers);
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

      final requestHeaders = await _applyInterceptors(uri.toString(), headers);
      if (body != null) {
        requestHeaders['Content-Type'] = 'application/json';
      }

      final response = await _client
          .delete(
            uri,
            body: body != null ? jsonEncode(body) : null,
            headers: requestHeaders,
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

  @override
  Future<dynamic> multipartRequest(
    String path, {
    required Map<String, String> fields,
    required Map<String, String> files,
    Map<String, dynamic>? headers,
  }) async {
    try {
      // Create a multipart request
      var uri = Uri.parse(path);
      var request = http.MultipartRequest('POST', uri);

      // Add headers, converting values to String
      if (headers != null) {
        request.headers.addAll(
          headers.map((key, value) => MapEntry(key, value.toString())),
        );
      }

      // Add fields to the request
      fields.forEach((key, value) {
        request.fields[key] = value;
      });

      // Add files to the request
      for (final entry in files.entries) {
        var file = File(entry.value);
        var fileStream = http.ByteStream(file.openRead());
        var length = await file.length();
        var multipartFile = http.MultipartFile(
          entry.key,
          fileStream,
          length,
          filename: file.uri.pathSegments.last,
          contentType: http.MediaType(
            'application',
            'octet-stream',
          ), // You can adjust the MIME type as needed
        );
        request.files.add(multipartFile);
      }

      // Add custom headers if any
      if (headers != null) {
        request.headers.addAll(
          headers.map((key, value) => MapEntry(key, value.toString())),
        );
      }

      // Send the request
      var response = await request.send();

      // Get the response data
      var responseBody = await http.Response.fromStream(response);
      return responseBody;
    } catch (e) {
      // Handle errors (logging, rethrow, etc.)
      _onError(e);
      rethrow;
    }
  }
}
