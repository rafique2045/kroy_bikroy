import 'package:get/get.dart';

import '../../../../routes/app_routes.dart';
import '../../../../routes/role_resolver.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/bootstrap_session_usecase.dart';
import 'auth_form_controller.dart';

/// Bootstraps initial session state on `/splash` and routes by authentication and role.
class SplashController extends GetxController {
  SplashController({
    required BootstrapSessionUseCase bootstrapSessionUseCase,
    RouteNavigateCallback? onOffAllNamed,
  })  : _bootstrapSessionUseCase = bootstrapSessionUseCase,
        _onOffAllNamed = onOffAllNamed;

  final BootstrapSessionUseCase _bootstrapSessionUseCase;
  final RouteNavigateCallback? _onOffAllNamed;

  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onReady() {
    super.onReady();
    bootstrap();
  }

  Future<void> bootstrap() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _bootstrapSessionUseCase();
    result.fold(
      onFailure: (failure) {
        isLoading.value = false;
        errorMessage.value = failure.message;
      },
      onSuccess: (user) {
        isLoading.value = false;
        _navigateForUser(user);
      },
    );
  }

  void continueToLogin() {
    _navigateOffAll(AppRoutes.login);
  }

  void _navigateForUser(UserEntity? user) {
    if (user == null) {
      _navigateOffAll(AppRoutes.login);
      return;
    }

    final targetRoute = RoleResolver.homeRouteFor(user.role);
    if (targetRoute == null) {
      errorMessage.value =
          'Account role is missing or unrecognized. Access denied.';
      return;
    }
    _navigateOffAll(targetRoute);
  }

  void _navigateOffAll(String route) {
    final override = _onOffAllNamed;
    if (override != null) {
      override(route);
      return;
    }
    Get.offAllNamed<void>(route);
  }
}
