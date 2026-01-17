class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => 'AppException: $message (code: $code)';
}

class NetworkException extends AppException {
  NetworkException(String message, {String? code, dynamic originalError})
      : super(message, code: code, originalError: originalError);
}

class ServerException extends AppException {
  ServerException(String message, {String? code, dynamic originalError})
      : super(message, code: code, originalError: originalError);
}

class CacheException extends AppException {
  CacheException(String message, {String? code, dynamic originalError})
      : super(message, code: code, originalError: originalError);
}

class NoInternetException extends NetworkException {
  NoInternetException(String message, {String? code, dynamic originalError})
      : super(message, code: code, originalError: originalError);
}

class TimeoutException extends NetworkException {
  TimeoutException(String message, {String? code, dynamic originalError})
      : super(message, code: code, originalError: originalError);
}

class UnauthorizedException extends NetworkException {
  UnauthorizedException(String message, {String? code, dynamic originalError})
      : super(message, code: code, originalError: originalError);
}

class FetchDataException extends NetworkException {
  FetchDataException(String message, {String? code, dynamic originalError})
      : super(message, code: code, originalError: originalError);
}
