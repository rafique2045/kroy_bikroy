import '../../../../../core/domain/result.dart';
import '../entities/buyer_home_feed.dart';
import '../entities/product_entity.dart';
import '../entities/shop_sort_option.dart';
import '../repositories/buyer_home_repository.dart';

/// Retrieves paginated in-stock shop listings for Buyers with client sort fallback.
class GetBuyerHomeFeedUseCase {
  const GetBuyerHomeFeedUseCase(this._repository);

  static const int defaultPageSize = 10;

  final BuyerHomeRepository _repository;

  Future<Result<BuyerHomeFeed>> call({
    int page = 1,
    int limit = defaultPageSize,
    ShopSortOption sort = ShopSortOption.newest,
  }) async {
    final safePage = page < 1 ? 1 : page;
    final safeLimit = limit < 1 ? defaultPageSize : limit;

    final result = await _repository.getBuyerShopFeed(
      page: safePage,
      limit: safeLimit,
      sort: sort,
    );

    return result.fold(
      onFailure: Err.new,
      onSuccess: (feed) {
        final sorted = sortProducts(feed.products, sort);
        return Success(BuyerHomeFeed(products: sorted, meta: feed.meta));
      },
    );
  }

  /// Client-side sort fallback because the live deployment ignores `?sort=`.
  static List<ProductEntity> sortProducts(
    List<ProductEntity> items,
    ShopSortOption sort,
  ) {
    final copy = List<ProductEntity>.of(items);
    switch (sort) {
      case ShopSortOption.newest:
        copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case ShopSortOption.priceAsc:
        copy.sort((a, b) => a.price.compareTo(b.price));
      case ShopSortOption.priceDesc:
        copy.sort((a, b) => b.price.compareTo(a.price));
    }
    return copy;
  }
}
