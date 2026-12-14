import 'package:get/get.dart';

import '../../../../../core/network/dio_client.dart';
import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../../../auth/domain/usecases/logout_usecase.dart';
import '../../../../auth/presentation/bindings/auth_dependencies.dart';
import '../../data/datasources/buyer_home_remote_data_source.dart';
import '../../data/repositories/buyer_home_repository_impl.dart';
import '../../domain/repositories/buyer_home_repository.dart';
import '../../domain/usecases/get_buyer_home_feed_usecase.dart';
import '../controllers/buyer_home_controller.dart';

/// Dependency injection binding for the Buyer Home (`Shop`, `/buyer/home`) experience.
class BuyerHomeBinding extends Bindings {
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

    if (!Get.isRegistered<LogoutUseCase>()) {
      Get.lazyPut<LogoutUseCase>(
        () => LogoutUseCase(Get.find<AuthRepository>()),
        fenix: true,
      );
    }

    Get.lazyPut<BuyerHomeController>(
      () => BuyerHomeController(
        getBuyerHomeFeedUseCase: Get.find<GetBuyerHomeFeedUseCase>(),
        authRepository: Get.find<AuthRepository>(),
        logoutUseCase: Get.find<LogoutUseCase>(),
      ),
      fenix: true,
    );
  }
}
