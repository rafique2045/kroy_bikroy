import 'package:get/get.dart';

import '../../../../../core/network/dio_client.dart';
import '../../data/datasources/seller_products_remote_data_source.dart';
import '../../data/repositories/seller_products_repository_impl.dart';
import '../../domain/repositories/seller_products_repository.dart';
import '../../domain/usecases/create_seller_product_usecase.dart';
import '../../domain/usecases/delete_seller_product_usecase.dart';
import '../../domain/usecases/get_seller_product_detail_usecase.dart';
import '../../domain/usecases/get_seller_products_usecase.dart';
import '../../domain/usecases/update_seller_product_usecase.dart';

/// Shared dependency registration helper for Seller product management.
class SellerProductDependencies {
  SellerProductDependencies._();

  static void ensureRegistered() {
    if (!Get.isRegistered<SellerProductsRemoteDataSource>()) {
      Get.lazyPut<SellerProductsRemoteDataSource>(
        () => SellerProductsRemoteDataSourceImpl(Get.find<DioClient>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<SellerProductsRepository>()) {
      Get.lazyPut<SellerProductsRepository>(
        () => SellerProductsRepositoryImpl(
          Get.find<SellerProductsRemoteDataSource>(),
        ),
        fenix: true,
      );
    }

    if (!Get.isRegistered<GetSellerProductsUseCase>()) {
      Get.lazyPut<GetSellerProductsUseCase>(
        () => GetSellerProductsUseCase(Get.find<SellerProductsRepository>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<GetSellerProductDetailUseCase>()) {
      Get.lazyPut<GetSellerProductDetailUseCase>(
        () =>
            GetSellerProductDetailUseCase(Get.find<SellerProductsRepository>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<CreateSellerProductUseCase>()) {
      Get.lazyPut<CreateSellerProductUseCase>(
        () => CreateSellerProductUseCase(Get.find<SellerProductsRepository>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<UpdateSellerProductUseCase>()) {
      Get.lazyPut<UpdateSellerProductUseCase>(
        () => UpdateSellerProductUseCase(Get.find<SellerProductsRepository>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<DeleteSellerProductUseCase>()) {
      Get.lazyPut<DeleteSellerProductUseCase>(
        () => DeleteSellerProductUseCase(Get.find<SellerProductsRepository>()),
        fenix: true,
      );
    }
  }
}
