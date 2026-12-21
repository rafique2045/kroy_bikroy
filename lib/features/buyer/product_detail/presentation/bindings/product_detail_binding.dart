import 'package:get/get.dart';

import '../screens/product_detail_screen.dart';

/// Dependency injection binding for the Buyer Product Detail screen.
class ProductDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductDetailController>(
      () => ProductDetailController(),
    );
  }
}
