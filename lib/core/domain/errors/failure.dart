import 'package:equatable/equatable.dart';

/// Pure Dart domain failure hierarchy mapped from API and device errors.
sealed class Failure extends Equatable {
  const Failure({
    required this.message,
    this.errorCode,
    this.statusCode,
  });

  final String message;
  final String? errorCode;
  final int? statusCode;

  @override
  List<Object?> get props => [message, errorCode, statusCode];
}

final class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'Unable to connect. Check your internet connection.',
    super.errorCode = 'NETWORK_ERROR',
  });
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure({
    super.message = 'The request timed out. Please try again.',
    super.errorCode = 'TIMEOUT',
  });
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'Your session has expired. Please log in again.',
    super.errorCode = 'UNAUTHORIZED',
    super.statusCode = 401,
  });
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure({
    super.message = 'You do not have permission to perform this action.',
    super.errorCode = 'FORBIDDEN',
    super.statusCode = 403,
  });
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.message = 'The requested item was not found.',
    super.errorCode = 'NOT_FOUND',
    super.statusCode = 404,
  });
}

final class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    super.errorCode = 'VALIDATION_ERROR',
    super.statusCode = 400,
    this.fieldErrors = const {},
  });

  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => [message, errorCode, statusCode, fieldErrors];
}

final class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'Something went wrong on our end. Please try again.',
    super.errorCode = 'SERVER_ERROR',
    super.statusCode = 500,
  });
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred.',
    super.errorCode = 'UNEXPECTED_ERROR',
    super.statusCode,
  });
}
