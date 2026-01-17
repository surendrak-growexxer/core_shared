import 'package:dio/dio.dart';
import 'network_engine.dart';
import 'network_config.dart';
import 'network_interceptor.dart';

class DioHttpEngine implements NetworkEngine {
  final Dio _dio;
  final List<NetworkInterceptor> interceptors;

  DioHttpEngine(
    this._dio, {
    required NetworkConfig config,
    this.interceptors = const [],
  }) {
    _dio.options
      ..baseUrl = config.baseUrl
      ..connectTimeout = config.timeout
      ..receiveTimeout = config.timeout;
  }

  Map<String, dynamic> _applyInterceptors(
    String path,
    Map<String, dynamic>? headers,
  ) {
    final mergedHeaders = {...?headers};
    for (final interceptor in interceptors) {
      interceptor.onRequest(path, mergedHeaders);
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

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: query,
        options: Options(headers: _applyInterceptors(path, headers)),
      );
      _onResponse(response);
      return response;
    } catch (e) {
      _onError(e);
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
      final response = await _dio.post(
        path,
        data: body,
        options: Options(headers: _applyInterceptors(path, headers)),
      );
      _onResponse(response);
      return response;
    } catch (e) {
      _onError(e);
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
      final response = await _dio.put(
        path,
        data: body,
        options: Options(headers: _applyInterceptors(path, headers)),
      );
      _onResponse(response);
      return response;
    } catch (e) {
      _onError(e);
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
      final response = await _dio.delete(
        path,
        data: body,
        options: Options(headers: _applyInterceptors(path, headers)),
      );
      _onResponse(response);
      return response;
    } catch (e) {
      _onError(e);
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
      final formData = FormData();

      // Add fields
      fields.forEach((key, value) {
        formData.fields.add(MapEntry(key, value));
      });

      // Add files
      for (final entry in files.entries) {
        formData.files.add(
          MapEntry(entry.key, await MultipartFile.fromFile(entry.value)),
        );
      }

      final response = await _dio.post(
        path,
        data: formData,
        options: Options(headers: _applyInterceptors(path, headers)),
      );

      _onResponse(response);
      return response;
    } catch (e) {
      _onError(e);
      rethrow;
    }
  }
}
