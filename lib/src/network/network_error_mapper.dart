import 'dart:io';
import 'package:core_shared/src/error/exceptions.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

class NetworkErrorMapper {
  static AppException map(dynamic error) {
    if (error is AppException) return error;

    // Dio-specific (optional, not required)
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          return TimeoutException('Request timed out', originalError: error);

        case DioExceptionType.badResponse:
          final status = error.response?.statusCode;
          if (status == 401) {
            return UnauthorizedException(
              'Unauthorized',
              code: status?.toString(),
              originalError: error,
            );
          }
          return ServerException(
            error.response?.statusMessage ?? 'Server error',
            code: status?.toString(),
            originalError: error,
          );

        case DioExceptionType.connectionError:
          return NoInternetException(
            'No internet connection',
            originalError: error,
          );

        default:
          return FetchDataException(
            'Unexpected network error',
            originalError: error,
          );
      }
    }

    if (error is SocketException) {
      return NoInternetException(
        'No internet connection',
        originalError: error,
      );
    }

    // HTTP package exceptions
    if (error is http.ClientException) {
      return NoInternetException(error.message, originalError: error);
    }

    return FetchDataException('Something went wrong', originalError: error);
  }
}
