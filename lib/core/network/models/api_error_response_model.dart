/// Standard error response envelope observed on 400/401/403/404 responses.
class ApiErrorResponseModel {
  const ApiErrorResponseModel({
    required this.success,
    required this.message,
    this.errorCode,
    this.errorMessages = const [],
    this.errorSources = const [],
  });

  final bool success;
  final String message;
  final String? errorCode;
  final List<ErrorMessageItemModel> errorMessages;
  final List<ErrorSourceItemModel> errorSources;

  factory ApiErrorResponseModel.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['errorMessages'];
    final rawSources = json['errorSources'];
    return ApiErrorResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? 'Request failed',
      errorCode: json['errorCode'] as String?,
      errorMessages: rawMessages is List
          ? rawMessages
              .whereType<Map<String, dynamic>>()
              .map(ErrorMessageItemModel.fromJson)
              .toList()
          : const [],
      errorSources: rawSources is List
          ? rawSources
              .whereType<Map<String, dynamic>>()
              .map(ErrorSourceItemModel.fromJson)
              .toList()
          : const [],
    );
  }
}

class ErrorMessageItemModel {
  const ErrorMessageItemModel({
    required this.path,
    required this.message,
  });

  final String path;
  final String message;

  factory ErrorMessageItemModel.fromJson(Map<String, dynamic> json) {
    return ErrorMessageItemModel(
      path: json['path'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }
}

class ErrorSourceItemModel {
  const ErrorSourceItemModel({
    required this.type,
    required this.details,
  });

  final String type;
  final String details;

  factory ErrorSourceItemModel.fromJson(Map<String, dynamic> json) {
    return ErrorSourceItemModel(
      type: json['type'] as String? ?? '',
      details: json['details'] as String? ?? '',
    );
  }
}
