import 'package:get/get.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../controllers/forgot_password_controller.dart';
import '../controllers/login_controller.dart';
import '../controllers/register_controller.dart';
import 'auth_dependencies.dart';

/// Injects use cases and GetX controllers across `/login`, `/register`, and `/forgot-password`.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    AuthDependencies.ensureRepositoryRegistered();

    if (!Get.isRegistered<LoginUseCase>()) {
      Get.lazyPut<LoginUseCase>(
        () => LoginUseCase(Get.find<AuthRepository>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<RegisterUseCase>()) {
      Get.lazyPut<RegisterUseCase>(
        () => RegisterUseCase(Get.find<AuthRepository>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<ForgotPasswordUseCase>()) {
      Get.lazyPut<ForgotPasswordUseCase>(
        () => ForgotPasswordUseCase(Get.find<AuthRepository>()),
        fenix: true,
      );
    }

    Get.lazyPut<LoginController>(
      () => LoginController(loginUseCase: Get.find<LoginUseCase>()),
      fenix: true,
    );
    Get.lazyPut<RegisterController>(
      () => RegisterController(registerUseCase: Get.find<RegisterUseCase>()),
      fenix: true,
    );
    Get.lazyPut<ForgotPasswordController>(
      () => ForgotPasswordController(
        forgotPasswordUseCase: Get.find<ForgotPasswordUseCase>(),
      ),
      fenix: true,
    );
  }
}
