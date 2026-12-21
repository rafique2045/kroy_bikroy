import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../network/dio_client.dart';
import '../storage/token_storage.dart';

/// Registers permanent core dependencies for the entire application lifecycle.
class InitialBinding extends Bindings {
  InitialBinding({TokenStorage? tokenStorage}) : _tokenStorage = tokenStorage;

  final TokenStorage? _tokenStorage;

  @override
  void dependencies() {
    if (!Get.isRegistered<TokenStorage>()) {
      Get.put<TokenStorage>(
        _tokenStorage ?? SecureTokenStorage(),
        permanent: true,
      );
    }

    if (!Get.isRegistered<DioClient>()) {
      Get.put<DioClient>(
        DioClient(
          tokenStorage: Get.find<TokenStorage>(),
          onSessionExpired: _handleSessionExpired,
        ),
        permanent: true,
      );
    }
  }

  void _handleSessionExpired() {
    if (Get.currentRoute != AppRoutes.login) {
      Get.offAllNamed<void>(AppRoutes.login);
    }
  }
}
