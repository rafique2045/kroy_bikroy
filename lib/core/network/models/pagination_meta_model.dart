import '../../domain/entities/pagination_meta.dart';

/// Data model for the API pagination `meta` envelope object.
class PaginationMetaModel {
  const PaginationMetaModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPage,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPage;

  factory PaginationMetaModel.fromJson(Map<String, dynamic> json) {
    return PaginationMetaModel(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 10,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPage: (json['totalPage'] as num?)?.toInt() ?? 1,
    );
  }

  PaginationMeta toEntity() {
    return PaginationMeta(
      page: page,
      limit: limit,
      total: total,
      totalPage: totalPage,
    );
  }
}
