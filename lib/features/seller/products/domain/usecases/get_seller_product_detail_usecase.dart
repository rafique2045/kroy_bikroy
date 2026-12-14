import '../../../../../core/domain/errors/failure.dart';
import '../../../../../core/domain/result.dart';
import '../entities/seller_product.dart';
import '../repositories/seller_products_repository.dart';

/// Retrieves a single product owned by the signed-in seller (`GET /products/{id}`).
class GetSellerProductDetailUseCase {
  const GetSellerProductDetailUseCase(this._repository);

  final SellerProductsRepository _repository;

  Future<Result<SellerProduct>> call(String productId) async {
    final trimmed = productId.trim();
    if (trimmed.isEmpty) {
      return const Err(ValidationFailure(message: 'Product ID is required.'));
    }
    return _repository.getMyProductById(trimmed);
  }
}
