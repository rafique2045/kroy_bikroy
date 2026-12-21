import 'package:get/get.dart';

import '../../../../../core/network/dio_client.dart';
import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../../../auth/domain/usecases/logout_usecase.dart';
import '../../../../auth/presentation/bindings/auth_dependencies.dart';
import '../../data/datasources/seller_dashboard_remote_data_source.dart';
import '../../data/repositories/seller_dashboard_repository_impl.dart';
import '../../domain/repositories/seller_dashboard_repository.dart';
import '../../domain/usecases/get_seller_dashboard_usecase.dart';
import '../controllers/seller_dashboard_controller.dart';

/// Dependency injection binding for the Seller/Admin Dashboard (`/seller/dashboard`).
class SellerDashboardBinding extends Bindings {
  @override
  void dependencies() {
    AuthDependencies.ensureRepositoryRegistered();

    if (!Get.isRegistered<SellerDashboardRemoteDataSource>()) {
      Get.lazyPut<SellerDashboardRemoteDataSource>(
        () => SellerDashboardRemoteDataSourceImpl(Get.find<DioClient>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<SellerDashboardRepository>()) {
      Get.lazyPut<SellerDashboardRepository>(
        () => SellerDashboardRepositoryImpl(
          Get.find<SellerDashboardRemoteDataSource>(),
        ),
        fenix: true,
      );
    }

    if (!Get.isRegistered<GetSellerDashboardUseCase>()) {
      Get.lazyPut<GetSellerDashboardUseCase>(
        () => GetSellerDashboardUseCase(Get.find<SellerDashboardRepository>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<LogoutUseCase>()) {
      Get.lazyPut<LogoutUseCase>(
        () => LogoutUseCase(Get.find<AuthRepository>()),
        fenix: true,
      );
    }

    Get.lazyPut<SellerDashboardController>(
      () => SellerDashboardController(
        getSellerDashboardUseCase: Get.find<GetSellerDashboardUseCase>(),
        authRepository: Get.find<AuthRepository>(),
        logoutUseCase: Get.find<LogoutUseCase>(),
      ),
      fenix: true,
    );
  }
}
