import 'package:equatable/equatable.dart';

/// Pure Dart pagination metadata matching the API's `meta` envelope object.
class PaginationMeta extends Equatable {
  const PaginationMeta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPage,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPage;

  bool get hasNextPage => page < totalPage;

  @override
  List<Object?> get props => [page, limit, total, totalPage];
}

/// Generic paginated domain response container.
class PaginatedResult<T> extends Equatable {
  const PaginatedResult({
    required this.items,
    required this.meta,
  });

  final List<T> items;
  final PaginationMeta meta;

  @override
  List<Object?> get props => [items, meta];
}
