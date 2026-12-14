import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/domain/errors/failure.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../routes/app_routes.dart';
import '../../domain/entities/seller_product.dart';
import '../../domain/usecases/create_seller_product_usecase.dart';
import '../../domain/usecases/delete_seller_product_usecase.dart';
import '../../domain/usecases/get_seller_product_detail_usecase.dart';
import '../../domain/usecases/update_seller_product_usecase.dart';

/// Selected local image descriptor returned by gallery/camera picker.
class PickedProductImage {
  const PickedProductImage({
    required this.path,
    required this.name,
    this.sizeBytes,
  });

  final String path;
  final String name;
  final int? sizeBytes;
}

typedef SellerImagePickerCallback = Future<PickedProductImage?> Function(
  ImageSource source,
);
typedef SellerFormRouteCallback = Future<dynamic>? Function(
  String route, {
  Object? arguments,
});
typedef SellerFormBackCallback = void Function({dynamic result});

/// Controller shared across Create Product, Edit Product, and Delete Confirmation screens.
class SellerProductFormController extends GetxController {
  SellerProductFormController({
    required CreateSellerProductUseCase createProductUseCase,
    required UpdateSellerProductUseCase updateProductUseCase,
    required DeleteSellerProductUseCase deleteProductUseCase,
    GetSellerProductDetailUseCase? getProductDetailUseCase,
    SellerProduct? initialProduct,
    SellerImagePickerCallback? imagePicker,
    SellerFormRouteCallback? onToNamed,
    SellerFormBackCallback? onBack,
  })  : _createProductUseCase = createProductUseCase,
        _updateProductUseCase = updateProductUseCase,
        _deleteProductUseCase = deleteProductUseCase,
        _getProductDetailUseCase = getProductDetailUseCase,
        _imagePicker = imagePicker ?? _defaultImagePicker,
        _onToNamed = onToNamed,
        _onBack = onBack,
        editingProduct = Rxn<SellerProduct>(initialProduct);

  final CreateSellerProductUseCase _createProductUseCase;
  final UpdateSellerProductUseCase _updateProductUseCase;
  final DeleteSellerProductUseCase _deleteProductUseCase;
  final GetSellerProductDetailUseCase? _getProductDetailUseCase;
  final SellerImagePickerCallback _imagePicker;
  final SellerFormRouteCallback? _onToNamed;
  final SellerFormBackCallback? _onBack;

  final Rxn<SellerProduct> editingProduct;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();

  final Rx<AutovalidateMode> autovalidateMode = AutovalidateMode.disabled.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isLoadingDetail = false.obs;
  final RxBool isDeleting = false.obs;
  final RxBool isFormReady = false.obs;

  final RxnString pickedImagePath = RxnString();
  final RxnString pickedImageName = RxnString();
  final RxnInt pickedImageSizeBytes = RxnInt();
  final RxnString imageError = RxnString();
  final RxnString formError = RxnString();
  final RxMap<String, String> fieldErrors = <String, String>{}.obs;

  bool get isEditMode => editingProduct.value != null;

  String get existingImagePath => editingProduct.value?.imagePath ?? '';

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (editingProduct.value == null && arg is SellerProduct) {
      editingProduct.value = arg;
    }

    final initial = editingProduct.value;
    if (initial != null) {
      _populateFromProduct(initial);
      _refreshProductDetail(initial.id);
    }

    nameController.addListener(_recomputeFormReady);
    priceController.addListener(_recomputeFormReady);
    stockController.addListener(_recomputeFormReady);
    _recomputeFormReady();
  }

  void _populateFromProduct(SellerProduct product) {
    nameController.text = product.name;
    priceController.text = product.price.toStringAsFixed(2);
    stockController.text = product.stock.toString();
    _recomputeFormReady();
  }

  Future<void> _refreshProductDetail(String productId) async {
    final useCase = _getProductDetailUseCase;
    if (useCase == null) return;
    isLoadingDetail.value = true;
    final res = await useCase(productId);
    isLoadingDetail.value = false;
    res.fold(
      onFailure: (_) {},
      onSuccess: (fresh) {
        editingProduct.value = fresh;
        _populateFromProduct(fresh);
      },
    );
  }

  static Future<PickedProductImage?> _defaultImagePicker(
    ImageSource source,
  ) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source);
    if (file == null) return null;
    final bytes = await file.length();
    return PickedProductImage(
      path: file.path,
      name: file.name,
      sizeBytes: bytes,
    );
  }

  void _recomputeFormReady() {
    final nameValid = nameController.text.trim().isNotEmpty;
    final priceValid = double.tryParse(priceController.text.trim()) != null;
    final stockValid = int.tryParse(stockController.text.trim()) != null;
    final hasImage =
        (pickedImagePath.value?.trim().isNotEmpty ?? false) || isEditMode;
    isFormReady.value =
        nameValid && priceValid && stockValid && hasImage && imageError.value == null;
  }

  void onFieldChanged(String fieldName) {
    if (formError.value != null) {
      formError.value = null;
    }
    if (fieldErrors.containsKey(fieldName)) {
      fieldErrors.remove(fieldName);
    }
  }

  String? validateName(String? value) =>
      AppValidators.requiredField(value, label: 'Product name');

  String? validatePrice(String? value) => AppValidators.price(value);

  String? validateStock(String? value) => AppValidators.stock(value);

  Future<void> pickImage({ImageSource source = ImageSource.gallery}) async {
    if (isSubmitting.value || isDeleting.value) return;
    formError.value = null;
    imageError.value = null;

    final picked = await _imagePicker(source);
    if (picked == null) return;

    final validationError = SellerProductValidator.validateImage(
      imagePath: picked.path,
      imageSizeBytes: picked.sizeBytes,
      required: true,
    );
    if (validationError != null) {
      imageError.value = validationError;
      pickedImagePath.value = null;
      pickedImageName.value = null;
      pickedImageSizeBytes.value = null;
      _recomputeFormReady();
      return;
    }

    pickedImagePath.value = picked.path;
    pickedImageName.value = picked.name;
    pickedImageSizeBytes.value = picked.sizeBytes;
    _recomputeFormReady();
  }

  Future<bool> submitCreate() async {
    if (isSubmitting.value) return false;
    formError.value = null;
    fieldErrors.clear();
    autovalidateMode.value = AutovalidateMode.onUserInteraction;

    final state = formKey.currentState;
    final fieldsValid = state == null || state.validate();
    final photoPath = pickedImagePath.value ?? '';
    final photoValidation = SellerProductValidator.validateImage(
      imagePath: photoPath,
      imageSizeBytes: pickedImageSizeBytes.value,
      required: true,
    );
    if (photoValidation != null) {
      imageError.value = photoValidation;
    }
    if (!fieldsValid || photoValidation != null) {
      return false;
    }

    final parsedPrice = double.tryParse(priceController.text.trim()) ?? -1;
    final parsedStock = int.tryParse(stockController.text.trim()) ?? -1;

    isSubmitting.value = true;
    final result = await _createProductUseCase(
      name: nameController.text,
      price: parsedPrice,
      stock: parsedStock,
      imageFilePath: photoPath,
      imageSizeBytes: pickedImageSizeBytes.value,
    );
    isSubmitting.value = false;

    return result.fold(
      onFailure: (failure) {
        _applyFailure(failure);
        return false;
      },
      onSuccess: (_) {
        _goBack(result: true);
        return true;
      },
    );
  }

  Future<bool> submitUpdate() async {
    final target = editingProduct.value;
    if (target == null || isSubmitting.value) return false;

    formError.value = null;
    fieldErrors.clear();
    autovalidateMode.value = AutovalidateMode.onUserInteraction;

    final state = formKey.currentState;
    if (state != null && !state.validate()) {
      return false;
    }
    if (imageError.value != null) {
      return false;
    }

    final parsedPrice = double.tryParse(priceController.text.trim());
    final parsedStock = int.tryParse(stockController.text.trim());

    isSubmitting.value = true;
    final result = await _updateProductUseCase(
      productId: target.id,
      name: nameController.text,
      price: parsedPrice,
      stock: parsedStock,
      imageFilePath: pickedImagePath.value,
      imageSizeBytes: pickedImageSizeBytes.value,
    );
    isSubmitting.value = false;

    return result.fold(
      onFailure: (failure) {
        _applyFailure(failure);
        return false;
      },
      onSuccess: (updated) {
        editingProduct.value = updated;
        _goBack(result: true);
        return true;
      },
    );
  }

  Future<void> openDeleteConfirmation() async {
    final target = editingProduct.value;
    if (target == null) return;
    final override = _onToNamed;
    final deleted = override != null
        ? await override(AppRoutes.sellerProductsDelete, arguments: target)
        : await Get.toNamed<dynamic>(
            AppRoutes.sellerProductsDelete,
            arguments: target,
          );
    if (deleted == true) {
      _goBack(result: true);
    }
  }

  Future<bool> confirmDelete() async {
    final target = editingProduct.value;
    if (target == null || isDeleting.value) return false;

    formError.value = null;
    isDeleting.value = true;
    final result = await _deleteProductUseCase(target.id);
    isDeleting.value = false;

    return result.fold(
      onFailure: (failure) {
        formError.value = failure.message;
        return false;
      },
      onSuccess: (_) {
        _goBack(result: true);
        return true;
      },
    );
  }

  void cancel() => _goBack();

  void _applyFailure(Failure failure) {
    formError.value = failure.message;
    if (failure is ValidationFailure && failure.fieldErrors.isNotEmpty) {
      fieldErrors.assignAll(Map<String, String>.of(failure.fieldErrors));
    }
  }

  void _goBack({dynamic result}) {
    final override = _onBack;
    if (override != null) {
      override(result: result);
      return;
    }
    Get.back<dynamic>(result: result);
  }

  bool get hasLocalPreviewFile {
    final path = pickedImagePath.value;
    if (path == null || path.isEmpty) return false;
    return File(path).existsSync();
  }

  @override
  void onClose() {
    nameController.removeListener(_recomputeFormReady);
    priceController.removeListener(_recomputeFormReady);
    stockController.removeListener(_recomputeFormReady);
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    super.onClose();
  }
}
