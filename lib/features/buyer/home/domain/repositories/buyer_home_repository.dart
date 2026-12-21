import '../../../../../core/domain/result.dart';
import '../entities/buyer_home_feed.dart';
import '../entities/shop_sort_option.dart';

/// Domain repository contract strictly scoped to Buyer Home (`Shop`) operations.
abstract class BuyerHomeRepository {
  Future<Result<BuyerHomeFeed>> getBuyerShopFeed({
    int page = 1,
    int limit = 10,
    ShopSortOption sort = ShopSortOption.newest,
  });
}
