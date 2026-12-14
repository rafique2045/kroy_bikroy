import '../../../../../core/domain/result.dart';
import '../../../../../core/network/exceptions/dio_error_mapper.dart';
import '../../domain/entities/buyer_home_feed.dart';
import '../../domain/entities/shop_sort_option.dart';
import '../../domain/repositories/buyer_home_repository.dart';
import '../datasources/buyer_home_remote_data_source.dart';

/// Concrete [BuyerHomeRepository] strictly scoped to Buyer Shop discovery.
class BuyerHomeRepositoryImpl implements BuyerHomeRepository {
  const BuyerHomeRepositoryImpl(this._remoteDataSource);

  final BuyerHomeRemoteDataSource _remoteDataSource;

  @override
  Future<Result<BuyerHomeFeed>> getBuyerShopFeed({
    int page = 1,
    int limit = 10,
    ShopSortOption sort = ShopSortOption.newest,
  }) async {
    try {
      final result = await _remoteDataSource.fetchShopProducts(
        page: page,
        limit: limit,
        sort: sort,
      );
      return Success(
        BuyerHomeFeed(
          products: result.items.map((item) => item.toEntity()).toList(),
          meta: result.meta.toEntity(),
        ),
      );
    } catch (error) {
      return Err(DioErrorMapper.map(error));
    }
  }
}
