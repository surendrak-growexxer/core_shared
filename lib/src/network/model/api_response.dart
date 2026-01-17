import 'package:core_shared/src/error/exceptions.dart';

class ApiResponse<T> {
  final T? data;
  final AppException? error;
  final int? statusCode;

  const ApiResponse._({
    this.data,
    this.error,
    this.statusCode,
  });

  bool get isSuccess => data != null;
  bool get isFailure => error != null;

  factory ApiResponse.success(
    T data, {
    int? statusCode,
  }) {
    return ApiResponse._(
      data: data,
      statusCode: statusCode,
    );
  }

  factory ApiResponse.failure(AppException error) {
    return ApiResponse._(error: error);
  }
}
