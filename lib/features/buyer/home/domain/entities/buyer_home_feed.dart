import 'package:equatable/equatable.dart';

import '../../../../../core/domain/entities/pagination_meta.dart';
import 'product_entity.dart';

/// Paginated shop catalog feed returned for Buyer Home (`Shop`, `34:5`).
class BuyerHomeFeed extends Equatable {
  const BuyerHomeFeed({
    required this.products,
    required this.meta,
  });

  final List<ProductEntity> products;
  final PaginationMeta meta;

  @override
  List<Object?> get props => [products, meta];
}
