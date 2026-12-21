import '../../../../../core/domain/result.dart';
import '../../../../../core/network/exceptions/dio_error_mapper.dart';
import '../../domain/entities/seller_product.dart';
import '../../domain/repositories/seller_products_repository.dart';
import '../datasources/seller_products_remote_data_source.dart';

/// Concrete [SellerProductsRepository] backed by `/products` REST endpoints.
class SellerProductsRepositoryImpl implements SellerProductsRepository {
  const SellerProductsRepositoryImpl(this._remoteDataSource);

  final SellerProductsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<SellerProductsPage>> getMyProducts({
    int page = 1,
    int limit = 10,
    SellerInventoryFilter filter = SellerInventoryFilter.all,
  }) async {
    try {
      final result = await _remoteDataSource.fetchMyProducts(
        page: page,
        limit: limit,
        inventory: filter.apiValue,
      );

      final entities = result.items.map((model) => model.toEntity()).toList();
      final meta = result.meta.toEntity();
      final stats = SellerInventoryStats.fromProducts(
        entities,
        reportedTotal: filter == SellerInventoryFilter.all ? meta.total : null,
      );

      return Success(
        SellerProductsPage(
          products: entities,
          meta: meta,
          stats: stats,
        ),
      );
    } catch (error) {
      return Err(DioErrorMapper.map(error));
    }
  }

  @override
  Future<Result<SellerProduct>> getMyProductById(String productId) async {
    try {
      final model = await _remoteDataSource.fetchMyProductById(productId);
      return Success(model.toEntity());
    } catch (error) {
      return Err(DioErrorMapper.map(error));
    }
  }

  @override
  Future<Result<SellerProduct>> createProduct({
    required String name,
    required double price,
    required int stock,
    required String imageFilePath,
  }) async {
    try {
      final model = await _remoteDataSource.createProduct(
        name: name,
        price: price,
        stock: stock,
        imageFilePath: imageFilePath,
      );
      return Success(model.toEntity());
    } catch (error) {
      return Err(DioErrorMapper.map(error));
    }
  }

  @override
  Future<Result<SellerProduct>> updateProduct({
    required String productId,
    String? name,
    double? price,
    int? stock,
    String? imageFilePath,
  }) async {
    try {
      final model = await _remoteDataSource.updateProduct(
        productId: productId,
        name: name,
        price: price,
        stock: stock,
        imageFilePath: imageFilePath,
      );
      return Success(model.toEntity());
    } catch (error) {
      return Err(DioErrorMapper.map(error));
    }
  }

  @override
  Future<Result<void>> deleteProduct(String productId) async {
    try {
      await _remoteDataSource.deleteProduct(productId);
      return const Success<void>(null);
    } catch (error) {
      return Err(DioErrorMapper.map(error));
    }
  }
}
