import '../models/api_error_response_model.dart';

/// Structured exception thrown by [DioClient] / remote data sources.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.errorCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final String? errorCode;
  final Map<String, String> fieldErrors;

  factory ApiException.fromErrorResponse({
    required int? statusCode,
    required ApiErrorResponseModel model,
  }) {
    final fields = <String, String>{};
    for (final item in model.errorMessages) {
      if (item.path.isNotEmpty && item.message.isNotEmpty) {
        fields[item.path] = item.message;
      }
    }
    return ApiException(
      message: model.message,
      statusCode: statusCode,
      errorCode: model.errorCode,
      fieldErrors: fields,
    );
  }

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, errorCode: $errorCode, message: $message)';
}
