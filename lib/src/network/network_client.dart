import 'package:core_shared/src/network/model/api_response.dart';
import 'network_engine.dart';
import 'network_error_mapper.dart';

class NetworkClient {
  final NetworkEngine engine;

  NetworkClient(this.engine);

  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? headers,
    required T Function(dynamic json) parser,
  }) async {
    try {
      final response = await engine.get(path, query: query, headers: headers);
      // HTTP engine returns decoded JSON directly, Dio returns Response object
      final jsonData = response is Map || response is List
          ? response
          : (response as dynamic).data ?? response;
      return ApiResponse.success(parser(jsonData));
    } catch (e) {
      return ApiResponse.failure(NetworkErrorMapper.map(e));
    }
  }

  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? headers,
    required T Function(dynamic json) parser,
  }) async {
    try {
      final response = await engine.post(path, body: body, headers: headers);
      // HTTP engine returns decoded JSON directly, Dio returns Response object
      final jsonData = response is Map || response is List
          ? response
          : (response as dynamic).data ?? response;
      return ApiResponse.success(parser(jsonData));
    } catch (e) {
      return ApiResponse.failure(NetworkErrorMapper.map(e));
    }
  }

  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? headers,
    required T Function(dynamic json) parser,
  }) async {
    try {
      final response = await engine.put(path, body: body, headers: headers);
      // HTTP engine returns decoded JSON directly, Dio returns Response object
      final jsonData = response is Map || response is List
          ? response
          : (response as dynamic).data ?? response;
      return ApiResponse.success(parser(jsonData));
    } catch (e) {
      return ApiResponse.failure(NetworkErrorMapper.map(e));
    }
  }

  Future<ApiResponse<T>> delete<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? headers,
    required T Function(dynamic json) parser,
  }) async {
    try {
      final response = await engine.delete(path, body: body, headers: headers);
      // HTTP engine returns decoded JSON directly, Dio returns Response object
      final jsonData = response is Map || response is List
          ? response
          : (response as dynamic).data ?? response;
      return ApiResponse.success(parser(jsonData));
    } catch (e) {
      return ApiResponse.failure(NetworkErrorMapper.map(e));
    }
  }

  Future<ApiResponse<T>> multipart<T>(
    String path, {
    required Map<String, String> fields,
    required Map<String, String> files,
    Map<String, dynamic>? headers,
    required T Function(dynamic json) parser,
  }) async {
    try {
      final response = await engine.multipartRequest(
        path,
        fields: fields,
        files: files,
        headers: headers,
      );
      final jsonData = response is Map || response is List
          ? response
          : (response as dynamic).data ?? response;
      return ApiResponse.success(parser(jsonData));
    } catch (e) {
      return ApiResponse.failure(NetworkErrorMapper.map(e));
    }
  }
}
