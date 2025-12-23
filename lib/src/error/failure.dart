import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final String? code;
  final dynamic stackTrace;

  const Failure({
    required this.message,
    this.code,
    this.stackTrace,
  });

  @override
  List<Object?> get props => [message, code, stackTrace];
}

class NetworkFailure extends Failure {
  const NetworkFailure({
    required String message,
    String? code,
    dynamic stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

class ServerFailure extends Failure {
  const ServerFailure({
    required String message,
    String? code,
    dynamic stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

class CacheFailure extends Failure {
  const CacheFailure({
    required String message,
    String? code,
    dynamic stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

class ValidationFailure extends Failure {
  const ValidationFailure({
    required String message,
    String? code,
    dynamic stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}

class UnknownFailure extends Failure {
  const UnknownFailure({
    required String message,
    String? code,
    dynamic stackTrace,
  }) : super(message: message, code: code, stackTrace: stackTrace);
}
