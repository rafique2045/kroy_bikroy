import 'package:equatable/equatable.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/domain/entities/pagination_meta.dart';

/// Inventory filter tabs matching Postman `GET /products?inventory=...` and Figma `My listings`.
enum SellerInventoryFilter {
  all(null, 'All'),
  available('available', 'In stock'),
  low('low', 'Low stock'),
  out('out', 'Out of stock');

  const SellerInventoryFilter(this.apiValue, this.label);

  final String? apiValue;
  final String label;

  bool matches(SellerProduct product) {
    return switch (this) {
      SellerInventoryFilter.all => true,
      SellerInventoryFilter.available => product.isInStock,
      SellerInventoryFilter.low => product.isLowStock,
      SellerInventoryFilter.out => product.isOutOfStock,
    };
  }
}

/// Pure domain entity representing a listing owned by the signed-in seller (`GET /products`).
class SellerProduct extends Equatable {
  const SellerProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.imagePath,
    required this.ownerId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final double price;
  final int stock;
  final String imagePath;
  final String ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isInStock => stock > 0;

  bool get isLowStock =>
      stock >= BusinessConstants.lowStockMin &&
      stock <= BusinessConstants.lowStockMax;

  bool get isOutOfStock => stock <= 0;

  /// Monetary valuation of remaining inventory units for this SKU.
  double get stockValue => price * stock;

  @override
  List<Object?> get props => [
        id,
        name,
        price,
        stock,
        imagePath,
        ownerId,
        createdAt,
        updatedAt,
      ];
}

/// Store inventory metrics computed directly from owned `GET /products` records.
class SellerInventoryStats extends Equatable {
  const SellerInventoryStats({
    required this.totalListings,
    required this.inStockCount,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.totalUnits,
    required this.catalogValue,
    required this.averagePrice,
  });

  factory SellerInventoryStats.fromProducts(
    List<SellerProduct> products, {
    int? reportedTotal,
  }) {
    var inStock = 0;
    var lowStock = 0;
    var outOfStock = 0;
    var units = 0;
    var totalValuation = 0.0;
    var sumPrices = 0.0;

    for (final product in products) {
      if (product.isOutOfStock) {
        outOfStock++;
      } else {
        inStock++;
        if (product.isLowStock) {
          lowStock++;
        }
      }
      if (product.stock > 0) {
        units += product.stock;
        totalValuation += product.stockValue;
      }
      sumPrices += product.price;
    }

    final totalCount = reportedTotal != null && reportedTotal > products.length
        ? reportedTotal
        : products.length;
    final avgPrice =
        products.isEmpty ? 0.0 : sumPrices / products.length.toDouble();

    return SellerInventoryStats(
      totalListings: totalCount,
      inStockCount: inStock,
      lowStockCount: lowStock,
      outOfStockCount: outOfStock,
      totalUnits: units,
      catalogValue: totalValuation,
      averagePrice: avgPrice,
    );
  }

  static const SellerInventoryStats empty = SellerInventoryStats(
    totalListings: 0,
    inStockCount: 0,
    lowStockCount: 0,
    outOfStockCount: 0,
    totalUnits: 0,
    catalogValue: 0,
    averagePrice: 0,
  );

  final int totalListings;
  final int inStockCount;
  final int lowStockCount;
  final int outOfStockCount;
  final int totalUnits;
  final double catalogValue;
  final double averagePrice;

  @override
  List<Object?> get props => [
        totalListings,
        inStockCount,
        lowStockCount,
        outOfStockCount,
        totalUnits,
        catalogValue,
        averagePrice,
      ];
}

/// Paginated response wrapper containing owned products and computed inventory metrics.
class SellerProductsPage extends Equatable {
  const SellerProductsPage({
    required this.products,
    required this.meta,
    required this.stats,
  });

  final List<SellerProduct> products;
  final PaginationMeta meta;
  final SellerInventoryStats stats;

  @override
  List<Object?> get props => [products, meta, stats];
}
