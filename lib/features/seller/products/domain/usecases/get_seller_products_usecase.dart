import '../../../../../core/domain/result.dart';
import '../entities/seller_product.dart';
import '../repositories/seller_products_repository.dart';

/// Retrieves the signed-in seller's product inventory (`GET /products`).
class GetSellerProductsUseCase {
  const GetSellerProductsUseCase(this._repository);

  final SellerProductsRepository _repository;

  Future<Result<SellerProductsPage>> call({
    int page = 1,
    int limit = 10,
    SellerInventoryFilter filter = SellerInventoryFilter.all,
  }) async {
    final safePage = page < 1 ? 1 : page;
    final safeLimit = limit < 1 ? 10 : (limit > 50 ? 50 : limit);

    final result = await _repository.getMyProducts(
      page: safePage,
      limit: safeLimit,
      filter: filter,
    );

    return result.fold(
      onFailure: Err.new,
      onSuccess: (pageData) {
        if (filter == SellerInventoryFilter.all) {
          return Success(pageData);
        }
        // Defensive fallback: live deployment ignores ?inventory=... query filter.
        final filtered = pageData.products.where(filter.matches).toList();
        return Success(
          SellerProductsPage(
            products: filtered,
            meta: pageData.meta,
            stats: pageData.stats,
          ),
        );
      },
    );
  }
}
