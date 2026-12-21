import 'package:dio/dio.dart';

import '../../domain/errors/failure.dart';
import '../models/api_error_response_model.dart';
import 'api_exception.dart';

/// Maps low-level [DioException] and [ApiException] instances to domain [Failure]s.
class DioErrorMapper {
  DioErrorMapper._();

  static Failure map(Object error) {
    if (error is Failure) return error;
    if (error is ApiException) {
      return _fromApiException(error);
    }
    if (error is DioException) {
      return _fromDioException(error);
    }
    return UnexpectedFailure(message: error.toString());
  }

  static Failure _fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        final data = e.response?.data;
        if (data is Map<String, dynamic>) {
          final parsed = ApiErrorResponseModel.fromJson(data);
          return _fromApiException(
            ApiException.fromErrorResponse(statusCode: status, model: parsed),
          );
        }
        return _fromStatusCode(status, e.message ?? 'Request failed');
      case DioExceptionType.cancel:
        return const UnexpectedFailure(
          message: 'Request was cancelled.',
          errorCode: 'REQUEST_CANCELLED',
        );
      case DioExceptionType.badCertificate:
        return const NetworkFailure(
          message: 'Secure connection could not be verified.',
          errorCode: 'BAD_CERTIFICATE',
        );
      case DioExceptionType.unknown:
        return const NetworkFailure();
    }
  }

  static Failure _fromApiException(ApiException ex) {
    return _fromStatusCode(
      ex.statusCode,
      ex.message,
      errorCode: ex.errorCode,
      fieldErrors: ex.fieldErrors,
    );
  }

  static Failure _fromStatusCode(
    int? statusCode,
    String message, {
    String? errorCode,
    Map<String, String> fieldErrors = const {},
  }) {
    switch (statusCode) {
      case 400:
      case 422:
        return ValidationFailure(
          message: message,
          errorCode: errorCode ?? 'VALIDATION_ERROR',
          statusCode: statusCode,
          fieldErrors: fieldErrors,
        );
      case 401:
        return UnauthorizedFailure(
          message: message,
          errorCode: errorCode ?? 'UNAUTHORIZED',
          statusCode: statusCode,
        );
      case 403:
        return ForbiddenFailure(
          message: message,
          errorCode: errorCode ?? 'FORBIDDEN',
          statusCode: statusCode,
        );
      case 404:
        return NotFoundFailure(
          message: message,
          errorCode: errorCode ?? 'NOT_FOUND',
          statusCode: statusCode,
        );
      default:
        if (statusCode != null && statusCode >= 500) {
          return ServerFailure(
            message: message,
            errorCode: errorCode ?? 'SERVER_ERROR',
            statusCode: statusCode,
          );
        }
        return UnexpectedFailure(
          message: message,
          errorCode: errorCode ?? 'UNEXPECTED_ERROR',
          statusCode: statusCode,
        );
    }
  }
}
