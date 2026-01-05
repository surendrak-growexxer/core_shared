import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:core_shared/src/network/network_error_mapper.dart';
import 'package:core_shared/src/error/exceptions.dart';

void main() {
  group('NetworkErrorMapper', () {
    test('returns AppException as-is', () {
      final exception = NetworkException('Test error');
      final result = NetworkErrorMapper.map(exception);

      expect(result, equals(exception));
    });

    group('DioException mapping', () {
      test('maps connectionTimeout to TimeoutException', () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionTimeout,
        );
        final result = NetworkErrorMapper.map(dioException);

        expect(result, isA<TimeoutException>());
        expect(result.message, equals('Request timed out'));
      });

      test('maps receiveTimeout to TimeoutException', () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.receiveTimeout,
        );
        final result = NetworkErrorMapper.map(dioException);

        expect(result, isA<TimeoutException>());
      });

      test('maps sendTimeout to TimeoutException', () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.sendTimeout,
        );
        final result = NetworkErrorMapper.map(dioException);

        expect(result, isA<TimeoutException>());
      });

      test('maps badResponse with 401 to UnauthorizedException', () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 401,
            statusMessage: 'Unauthorized',
          ),
        );
        final result = NetworkErrorMapper.map(dioException);

        expect(result, isA<UnauthorizedException>());
        expect(result.code, equals('401'));
      });

      test('maps badResponse with other status to ServerException', () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 500,
            statusMessage: 'Internal Server Error',
          ),
        );
        final result = NetworkErrorMapper.map(dioException);

        expect(result, isA<ServerException>());
        expect(result.code, equals('500'));
      });

      test('maps connectionError to NoInternetException', () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
        );
        final result = NetworkErrorMapper.map(dioException);

        expect(result, isA<NoInternetException>());
        expect(result.message, equals('No internet connection'));
      });

      test('maps other DioException types to FetchDataException', () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.cancel,
        );
        final result = NetworkErrorMapper.map(dioException);

        expect(result, isA<FetchDataException>());
      });
    });

    test('maps SocketException to NoInternetException', () {
      final socketException = SocketException('Network error');
      final result = NetworkErrorMapper.map(socketException);

      expect(result, isA<NoInternetException>());
      expect(result.message, equals('No internet connection'));
    });

    test('maps http.ClientException to NoInternetException', () {
      final clientException = http.ClientException('Connection failed');
      final result = NetworkErrorMapper.map(clientException);

      expect(result, isA<NoInternetException>());
      expect(result.message, equals('Connection failed'));
    });

    test('maps unknown error to FetchDataException', () {
      final unknownError = 'Some unknown error';
      final result = NetworkErrorMapper.map(unknownError);

      expect(result, isA<FetchDataException>());
      expect(result.message, equals('Something went wrong'));
    });

    test('maps badResponse with null response to ServerException', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: null,
      );
      final result = NetworkErrorMapper.map(dioException);

      expect(result, isA<ServerException>());
      expect(result.code, isNull);
    });

    test('maps badResponse with null statusCode to ServerException', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: null,
          statusMessage: 'Error',
        ),
      );
      final result = NetworkErrorMapper.map(dioException);

      expect(result, isA<ServerException>());
      expect(result.code, isNull);
    });

    test('maps badResponse with null statusMessage to ServerException', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 500,
          statusMessage: null,
        ),
      );
      final result = NetworkErrorMapper.map(dioException);

      expect(result, isA<ServerException>());
      expect(result.message, equals('Server error'));
    });
  });
}

