import 'package:get/get.dart';

import '../../../../../routes/app_routes.dart';
import '../../../../auth/domain/entities/user_entity.dart';
import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../../../auth/domain/usecases/logout_usecase.dart';
import '../../domain/entities/seller_dashboard_summary.dart';
import '../../domain/usecases/get_seller_dashboard_usecase.dart';

typedef SellerRouteCallback = void Function(String route, {Object? arguments});

/// Controller for Seller/Admin Dashboard (Figma `36:920`) metrics, navigation, and session.
class SellerDashboardController extends GetxController {
  SellerDashboardController({
    required GetSellerDashboardUseCase getSellerDashboardUseCase,
    required AuthRepository authRepository,
    required LogoutUseCase logoutUseCase,
    SellerRouteCallback? onToNamed,
    SellerRouteCallback? onOffAllNamed,
  })  : _getSellerDashboardUseCase = getSellerDashboardUseCase,
        _authRepository = authRepository,
        _logoutUseCase = logoutUseCase,
        _onToNamed = onToNamed,
        _onOffAllNamed = onOffAllNamed;

  final GetSellerDashboardUseCase _getSellerDashboardUseCase;
  final AuthRepository _authRepository;
  final LogoutUseCase _logoutUseCase;
  final SellerRouteCallback? _onToNamed;
  final SellerRouteCallback? _onOffAllNamed;

  final RxInt currentTab = 0.obs;
  final Rxn<UserEntity> currentUser = Rxn<UserEntity>();
  final RxBool isLoggingOut = false.obs;

  final Rxn<SellerDashboardSummary> summary = Rxn<SellerDashboardSummary>();
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxnString errorMessage = RxnString();

  String get avatarInitial => currentUser.value?.initial ?? 'A';

  @override
  void onInit() {
    super.onInit();
    loadCurrentUser();
    loadDashboard();
  }

  Future<void> loadCurrentUser() async {
    final cached = await _authRepository.getCachedUser();
    if (cached != null) {
      currentUser.value = cached;
      return;
    }

    final result = await _authRepository.getCurrentUser();
    result.fold(
      onFailure: (_) {},
      onSuccess: (user) => currentUser.value = user,
    );
  }

  void selectTab(int index) {
    if (currentTab.value != index) {
      currentTab.value = index;
    }
  }

  Future<void> loadDashboard() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _getSellerDashboardUseCase();
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (data) => summary.value = data,
    );
  }

  Future<void> refreshDashboard() async {
    if (isRefreshing.value || isLoading.value) return;
    isRefreshing.value = true;

    final result = await _getSellerDashboardUseCase();
    isRefreshing.value = false;

    result.fold(
      onFailure: (failure) {
        if (summary.value == null) {
          errorMessage.value = failure.message;
        }
      },
      onSuccess: (data) {
        errorMessage.value = null;
        summary.value = data;
      },
    );
  }

  void openUserDetail(UserEntity user) {
    final override = _onToNamed;
    if (override != null) {
      override(AppRoutes.sellerUserDetail, arguments: user);
      return;
    }
    Get.toNamed<void>(AppRoutes.sellerUserDetail, arguments: user);
  }

  Future<void> logout() async {
    if (isLoggingOut.value) return;
    isLoggingOut.value = true;
    await _logoutUseCase();
    isLoggingOut.value = false;

    final override = _onOffAllNamed;
    if (override != null) {
      override(AppRoutes.login);
    } else {
      Get.offAllNamed<void>(AppRoutes.login);
    }
  }
}
