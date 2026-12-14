import 'package:dio/dio.dart';

import '../exceptions/api_exception.dart';
import 'pagination_meta_model.dart';

/// Standard success response envelope returned by the Bazaarly API.
class ApiResponseModel<T> {
  const ApiResponseModel({
    required this.success,
    required this.message,
    this.statusCode,
    this.meta,
    this.data,
  });

  final bool success;
  final int? statusCode;
  final String message;
  final PaginationMetaModel? meta;
  final T? data;

  factory ApiResponseModel.fromJson(
    Map<String, dynamic> json,
    T Function(Object? rawData)? fromJsonT,
  ) {
    final rawMeta = json['meta'];
    final rawData = json['data'];
    return ApiResponseModel<T>(
      success: json['success'] as bool? ?? false,
      statusCode: (json['statusCode'] as num?)?.toInt(),
      message: json['message'] as String? ?? '',
      meta: rawMeta is Map<String, dynamic>
          ? PaginationMetaModel.fromJson(rawMeta)
          : null,
      data: fromJsonT != null && rawData != null ? fromJsonT(rawData) : null,
    );
  }

  /// Parses a paginated list response envelope with standardized error assertions.
  static ApiPaginatedList<Item> parsePaginatedList<Item>(
    Response<Map<String, dynamic>> response,
    Item Function(Map<String, dynamic> json) itemParser, {
    required int fallbackPage,
    required int fallbackLimit,
  }) {
    final body = response.data;
    if (body == null) {
      throw ApiException(
        message: 'Empty response from server.',
        statusCode: response.statusCode,
      );
    }

    final envelope = ApiResponseModel<List<Item>>.fromJson(
      body,
      (rawData) {
        if (rawData is! List) {
          throw const ApiException(message: 'Expected list payload.');
        }
        return rawData
            .whereType<Map<String, dynamic>>()
            .map(itemParser)
            .toList();
      },
    );

    if (!envelope.success) {
      throw ApiException(
        message:
            envelope.message.isNotEmpty ? envelope.message : 'Request failed.',
        statusCode: envelope.statusCode ?? response.statusCode,
      );
    }

    final items = envelope.data ?? <Item>[];
    final meta = envelope.meta ??
        PaginationMetaModel(
          page: fallbackPage,
          limit: fallbackLimit,
          total: items.length,
          totalPage: 1,
        );

    return ApiPaginatedList<Item>(items: items, meta: meta);
  }
}

/// Pair holding parsed paginated data models and envelope pagination metadata.
class ApiPaginatedList<T> {
  const ApiPaginatedList({
    required this.items,
    required this.meta,
  });

  final List<T> items;
  final PaginationMetaModel meta;
}
