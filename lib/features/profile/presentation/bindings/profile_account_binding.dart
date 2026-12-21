import 'package:get/get.dart';

import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../auth/domain/usecases/change_password_usecase.dart';
import '../../../auth/domain/usecases/update_profile_name_usecase.dart';
import '../../../auth/presentation/bindings/auth_dependencies.dart';
import '../../../seller/dashboard/presentation/controllers/seller_store_account_controller.dart';

/// Dependency binding for Buyer Profile screens (Edit name & Change password).
///
/// Reuses [SellerStoreAccountController] which already implements the
/// `PATCH /auth/me` and `PATCH /auth/change-password` flows; the controller
/// logic is role-agnostic despite its historical name.
class ProfileAccountBinding extends Bindings {
  @override
  void dependencies() {
    AuthDependencies.ensureRepositoryRegistered();

    if (!Get.isRegistered<UpdateProfileNameUseCase>()) {
      Get.lazyPut<UpdateProfileNameUseCase>(
        () => UpdateProfileNameUseCase(Get.find<AuthRepository>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<ChangePasswordUseCase>()) {
      Get.lazyPut<ChangePasswordUseCase>(
        () => ChangePasswordUseCase(Get.find<AuthRepository>()),
        fenix: true,
      );
    }

    Get.lazyPut<SellerStoreAccountController>(
      () => SellerStoreAccountController(
        authRepository: Get.find<AuthRepository>(),
        updateProfileNameUseCase: Get.find<UpdateProfileNameUseCase>(),
        changePasswordUseCase: Get.find<ChangePasswordUseCase>(),
      ),
    );
  }
}
