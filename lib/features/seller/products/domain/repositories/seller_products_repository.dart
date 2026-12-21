import '../../../../../core/domain/result.dart';
import '../entities/seller_product.dart';

/// Domain repository contract for Seller store inventory and product CRUD (`/products`).
abstract class SellerProductsRepository {
  Future<Result<SellerProductsPage>> getMyProducts({
    int page = 1,
    int limit = 10,
    SellerInventoryFilter filter = SellerInventoryFilter.all,
  });

  Future<Result<SellerProduct>> getMyProductById(String productId);

  Future<Result<SellerProduct>> createProduct({
    required String name,
    required double price,
    required int stock,
    required String imageFilePath,
  });

  Future<Result<SellerProduct>> updateProduct({
    required String productId,
    String? name,
    double? price,
    int? stock,
    String? imageFilePath,
  });

  Future<Result<void>> deleteProduct(String productId);
}
