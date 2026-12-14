import '../../../../../core/domain/errors/failure.dart';
import '../../../../../core/domain/result.dart';
import '../repositories/seller_products_repository.dart';

/// Deletes a seller's product listing (`DELETE /products/{id}`).
class DeleteSellerProductUseCase {
  const DeleteSellerProductUseCase(this._repository);

  final SellerProductsRepository _repository;

  Future<Result<void>> call(String productId) async {
    final trimmed = productId.trim();
    if (trimmed.isEmpty) {
      return const Err(ValidationFailure(message: 'Product ID is required.'));
    }
    return _repository.deleteProduct(trimmed);
  }
}
