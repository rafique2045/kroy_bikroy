import 'package:get/get.dart';

import '../../../../../core/network/dio_client.dart';
import '../../../../auth/presentation/bindings/auth_dependencies.dart';
import '../../../home/data/datasources/buyer_home_remote_data_source.dart';
import '../../../home/data/repositories/buyer_home_repository_impl.dart';
import '../../../home/domain/repositories/buyer_home_repository.dart';
import '../../../home/domain/usecases/get_buyer_home_feed_usecase.dart';
import '../screens/shop_search_screen.dart';

/// Dependency injection binding for the Buyer Shop Search screen.
///
/// Reuses the buyer home catalog data layer (`GET /products/shop`) because the
/// backend contract exposes no dedicated search endpoint; filtering happens
/// client-side inside [ShopSearchController].
class ShopSearchBinding extends Bindings {
  @override
  void dependencies() {
    AuthDependencies.ensureRepositoryRegistered();

    if (!Get.isRegistered<BuyerHomeRemoteDataSource>()) {
      Get.lazyPut<BuyerHomeRemoteDataSource>(
        () => BuyerHomeRemoteDataSourceImpl(Get.find<DioClient>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<BuyerHomeRepository>()) {
      Get.lazyPut<BuyerHomeRepository>(
        () => BuyerHomeRepositoryImpl(Get.find<BuyerHomeRemoteDataSource>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<GetBuyerHomeFeedUseCase>()) {
      Get.lazyPut<GetBuyerHomeFeedUseCase>(
        () => GetBuyerHomeFeedUseCase(Get.find<BuyerHomeRepository>()),
        fenix: true,
      );
    }

    Get.lazyPut<ShopSearchController>(
      () => ShopSearchController(
        getBuyerHomeFeedUseCase: Get.find<GetBuyerHomeFeedUseCase>(),
      ),
      fenix: true,
    );
  }
}
