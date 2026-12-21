import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/domain/errors/failure.dart';
import '../../../../../core/domain/result.dart';
import '../entities/seller_product.dart';
import '../repositories/seller_products_repository.dart';

/// Shared validation helper for seller product creation/update forms.
class SellerProductValidator {
  SellerProductValidator._();

  static String? validateImage({
    required String? imagePath,
    int? imageSizeBytes,
    required bool required,
  }) {
    final trimmed = imagePath?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Product photo is required.' : null;
    }

    final dotIndex = trimmed.lastIndexOf('.');
    final ext = dotIndex == -1
        ? ''
        : trimmed.substring(dotIndex + 1).toLowerCase();
    if (!BusinessConstants.allowedImageExtensions.contains(ext)) {
      return 'Choose a JPG, PNG, WebP, or GIF photo.';
    }

    if (imageSizeBytes != null &&
        imageSizeBytes > BusinessConstants.maxProductImageBytes) {
      return 'Product photo must be 2 MB or smaller.';
    }
    return null;
  }
}

/// Publishes a new product listing (`POST /products` multipart).
class CreateSellerProductUseCase {
  const CreateSellerProductUseCase(this._repository);

  final SellerProductsRepository _repository;

  Future<Result<SellerProduct>> call({
    required String name,
    required double price,
    required int stock,
    required String imageFilePath,
    int? imageSizeBytes,
  }) async {
    final fieldErrors = <String, String>{};
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      fieldErrors['name'] = 'Product name is required.';
    }
    if (price.isNaN || price.isInfinite || price < 0) {
      fieldErrors['price'] = 'Price must be 0 or more.';
    }
    if (stock < 0) {
      fieldErrors['stock'] = 'Stock must be a whole number of 0 or more.';
    }

    final imageError = SellerProductValidator.validateImage(
      imagePath: imageFilePath,
      imageSizeBytes: imageSizeBytes,
      required: true,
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

    return _repository.createProduct(
      name: trimmedName,
      price: price,
      stock: stock,
      imageFilePath: imageFilePath.trim(),
    );
  }
}
