import '../../../../../core/domain/errors/failure.dart';
import '../../../../../core/domain/result.dart';
import '../entities/seller_product.dart';
import '../repositories/seller_products_repository.dart';
import 'create_seller_product_usecase.dart';

/// Updates an existing owned product listing (`PATCH /products/{id}` multipart).
class UpdateSellerProductUseCase {
  const UpdateSellerProductUseCase(this._repository);

  final SellerProductsRepository _repository;

  Future<Result<SellerProduct>> call({
    required String productId,
    String? name,
    double? price,
    int? stock,
    String? imageFilePath,
    int? imageSizeBytes,
  }) async {
    final trimmedId = productId.trim();
    if (trimmedId.isEmpty) {
      return const Err(ValidationFailure(message: 'Product ID is required.'));
    }

    final fieldErrors = <String, String>{};
    String? normalizedName;
    if (name != null) {
      normalizedName = name.trim();
      if (normalizedName.isEmpty) {
        fieldErrors['name'] = 'Product name is required.';
      }
    }
    if (price != null && (price.isNaN || price.isInfinite || price < 0)) {
      fieldErrors['price'] = 'Price must be 0 or more.';
    }
    if (stock != null && stock < 0) {
      fieldErrors['stock'] = 'Stock must be a whole number of 0 or more.';
    }

    final imageError = SellerProductValidator.validateImage(
      imagePath: imageFilePath,
      imageSizeBytes: imageSizeBytes,
      required: false,
    );
    if (imageError != null) {
      fieldErrors['image'] = imageError;
    }

    if (fieldErrors.isNotEmpty) {
      return Err(
        ValidationFailure(
          message: fieldErrors.values.first,
          fieldErrors: fieldErrors,
        ),
      );
    }

    final cleanedImagePath =
        imageFilePath == null || imageFilePath.trim().isEmpty
            ? null
            : imageFilePath.trim();

    if (normalizedName == null &&
        price == null &&
        stock == null &&
        cleanedImagePath == null) {
      return const Err(
        ValidationFailure(message: 'Update at least one product field.'),
      );
    }

    return _repository.updateProduct(
      productId: trimmedId,
      name: normalizedName,
      price: price,
      stock: stock,
      imageFilePath: cleanedImagePath,
    );
  }
}
