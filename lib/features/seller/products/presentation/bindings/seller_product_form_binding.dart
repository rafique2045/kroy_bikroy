import 'package:get/get.dart';

import '../../domain/usecases/create_seller_product_usecase.dart';
import '../../domain/usecases/delete_seller_product_usecase.dart';
import '../../domain/usecases/get_seller_product_detail_usecase.dart';
import '../../domain/usecases/update_seller_product_usecase.dart';
import '../controllers/seller_product_form_controller.dart';
import 'seller_product_dependencies.dart';

/// Dependency binding for Create, Edit, and Delete Seller Product routes.
class SellerProductFormBinding extends Bindings {
  @override
  void dependencies() {
    SellerProductDependencies.ensureRegistered();

    Get.lazyPut<SellerProductFormController>(
      () => SellerProductFormController(
        createProductUseCase: Get.find<CreateSellerProductUseCase>(),
        updateProductUseCase: Get.find<UpdateSellerProductUseCase>(),
        deleteProductUseCase: Get.find<DeleteSellerProductUseCase>(),
        getProductDetailUseCase: Get.find<GetSellerProductDetailUseCase>(),
      ),
    );
  }
}
