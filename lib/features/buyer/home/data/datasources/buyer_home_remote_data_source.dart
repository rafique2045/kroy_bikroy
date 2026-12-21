import '../../../../../core/config/api_endpoints.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/network/models/api_response_model.dart';
import '../../domain/entities/shop_sort_option.dart';
import '../models/product_model.dart';

/// Remote API contract for Buyer Home (`GET /products/shop`).
abstract class BuyerHomeRemoteDataSource {
  Future<ApiPaginatedList<ProductModel>> fetchShopProducts({
    required int page,
    required int limit,
    required ShopSortOption sort,
  });
}

/// Dio-backed implementation of [BuyerHomeRemoteDataSource].
class BuyerHomeRemoteDataSourceImpl implements BuyerHomeRemoteDataSource {
  const BuyerHomeRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<ApiPaginatedList<ProductModel>> fetchShopProducts({
    required int page,
    required int limit,
    required ShopSortOption sort,
  }) async {
    final response = await _client.get(
      ApiEndpoints.productsShop,
      queryParameters: {
        'page': page,
        'limit': limit,
        'sort': sort.apiValue,
      },
    );

    return ApiResponseModel.parsePaginatedList(
      response,
      ProductModel.fromJson,
      fallbackPage: page,
      fallbackLimit: limit,
    );
  }
}
