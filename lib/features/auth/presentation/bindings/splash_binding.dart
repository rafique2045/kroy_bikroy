import 'package:get/get.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/bootstrap_session_usecase.dart';
import '../controllers/splash_controller.dart';
import 'auth_dependencies.dart';

/// Injects dependencies needed for initial session bootstrap at `/splash`.
class SplashBinding extends Bindings {
  @override
  void dependencies() {
    AuthDependencies.ensureRepositoryRegistered();

    Get.lazyPut<BootstrapSessionUseCase>(
      () => BootstrapSessionUseCase(Get.find<AuthRepository>()),
    );

    Get.lazyPut<SplashController>(
      () => SplashController(
        bootstrapSessionUseCase: Get.find<BootstrapSessionUseCase>(),
      ),
    );
  }
}
