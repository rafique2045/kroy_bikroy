import 'package:get/get.dart';

import '../../domain/usecases/get_seller_products_usecase.dart';
import '../controllers/seller_products_controller.dart';
import 'seller_product_dependencies.dart';

/// Dependency injection binding for the Seller Products (inventory) routes.
class SellerProductsBinding extends Bindings {
  @override
  void dependencies() {
    SellerProductDependencies.ensureRegistered();

    Get.lazyPut<SellerProductsController>(
      () => SellerProductsController(
        getSellerProductsUseCase: Get.find<GetSellerProductsUseCase>(),
      ),
      fenix: true,
    );
  }
}
