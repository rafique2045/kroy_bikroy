import 'package:get/get.dart';

import '../../../../../core/domain/entities/pagination_meta.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../auth/domain/entities/user_entity.dart';
import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../../../auth/domain/usecases/logout_usecase.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/entities/shop_sort_option.dart';
import '../../domain/usecases/get_buyer_home_feed_usecase.dart';

typedef BuyerRouteCallback = void Function(String route, {Object? arguments});

/// Controller for Buyer Home (`Shop`, Figma `34:5`) navigation, catalog, and session actions.
class BuyerHomeController extends GetxController {
  BuyerHomeController({
    required GetBuyerHomeFeedUseCase getBuyerHomeFeedUseCase,
    required AuthRepository authRepository,
    required LogoutUseCase logoutUseCase,
    BuyerRouteCallback? onToNamed,
    BuyerRouteCallback? onOffAllNamed,
  })  : _getBuyerHomeFeedUseCase = getBuyerHomeFeedUseCase,
        _authRepository = authRepository,
        _logoutUseCase = logoutUseCase,
        _onToNamed = onToNamed,
        _onOffAllNamed = onOffAllNamed;

  final GetBuyerHomeFeedUseCase _getBuyerHomeFeedUseCase;
  final AuthRepository _authRepository;
  final LogoutUseCase _logoutUseCase;
  final BuyerRouteCallback? _onToNamed;
  final BuyerRouteCallback? _onOffAllNamed;

  final RxInt currentTab = 0.obs;
  final Rxn<UserEntity> currentUser = Rxn<UserEntity>();
  final RxBool isLoggingOut = false.obs;

  final RxList<ProductEntity> products = <ProductEntity>[].obs;
  final Rx<ShopSortOption> selectedSort = ShopSortOption.newest.obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString paginationError = RxnString();
  final Rxn<PaginationMeta> meta = Rxn<PaginationMeta>();

  String get avatarInitial => currentUser.value?.initial ?? 'B';
  bool get hasMorePages => meta.value?.hasNextPage ?? false;

  @override
  void onInit() {
    super.onInit();
    loadCurrentUser();
    loadInitial();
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

  Future<void> loadInitial() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    paginationError.value = null;

    final result = await _getBuyerHomeFeedUseCase(
      page: 1,
      sort: selectedSort.value,
    );
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (feed) {
        products.assignAll(feed.products);
        meta.value = feed.meta;
      },
    );
  }

  Future<void> refreshFeed() async {
    if (isRefreshing.value || isLoading.value) return;
    isRefreshing.value = true;
    paginationError.value = null;

    final result = await _getBuyerHomeFeedUseCase(
      page: 1,
      sort: selectedSort.value,
    );
    isRefreshing.value = false;

    result.fold(
      onFailure: (failure) {
        if (products.isEmpty) {
          errorMessage.value = failure.message;
        } else {
          paginationError.value = failure.message;
        }
      },
      onSuccess: (feed) {
        errorMessage.value = null;
        products.assignAll(feed.products);
        meta.value = feed.meta;
      },
    );
  }

  Future<void> loadMore() async {
    if (isLoading.value ||
        isRefreshing.value ||
        isLoadingMore.value ||
        !hasMorePages) {
      return;
    }

    isLoadingMore.value = true;
    paginationError.value = null;
    final nextPage = (meta.value?.page ?? 1) + 1;

    final result = await _getBuyerHomeFeedUseCase(
      page: nextPage,
      sort: selectedSort.value,
    );
    isLoadingMore.value = false;

    result.fold(
      onFailure: (failure) => paginationError.value = failure.message,
      onSuccess: (feed) {
        final existingIds = products.map((p) => p.id).toSet();
        final combined = [
          ...products,
          ...feed.products.where((p) => !existingIds.contains(p.id)),
        ];
        products.assignAll(
          GetBuyerHomeFeedUseCase.sortProducts(combined, selectedSort.value),
        );
        meta.value = feed.meta;
      },
    );
  }

  Future<void> changeSort(ShopSortOption option) async {
    if (selectedSort.value == option) return;
    selectedSort.value = option;
    products.assignAll(
      GetBuyerHomeFeedUseCase.sortProducts(products, option),
    );
    await refreshFeed();
  }

  void openSearch() {
    _pushRoute(AppRoutes.buyerShopSearch);
  }

  void openProductDetail(ProductEntity product) {
    _pushRoute(AppRoutes.buyerProductDetail, arguments: product);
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

  void _pushRoute(String route, {Object? arguments}) {
    final override = _onToNamed;
    if (override != null) {
      override(route, arguments: arguments);
      return;
    }
    Get.toNamed<void>(route, arguments: arguments);
  }
}
