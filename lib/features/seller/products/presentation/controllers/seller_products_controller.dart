import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../routes/app_routes.dart';
import '../../domain/entities/seller_product.dart';
import '../../domain/usecases/get_seller_products_usecase.dart';

typedef SellerProductsRouteCallback = Future<dynamic>? Function(
  String route, {
  Object? arguments,
});

/// Manages Seller Store Inventory (`Products` tab / Figma `My listings` `36:664`).
class SellerProductsController extends GetxController {
  SellerProductsController({
    required GetSellerProductsUseCase getSellerProductsUseCase,
    SellerProductsRouteCallback? onToNamed,
    VoidCallback? onInventoryChanged,
  })  : _getSellerProductsUseCase = getSellerProductsUseCase,
        _onToNamed = onToNamed,
        _onInventoryChanged = onInventoryChanged;

  final GetSellerProductsUseCase _getSellerProductsUseCase;
  final SellerProductsRouteCallback? _onToNamed;
  final VoidCallback? _onInventoryChanged;

  static const int _pageSize = 20;

  final RxList<SellerProduct> products = <SellerProduct>[].obs;
  final Rx<SellerInventoryStats> stats = SellerInventoryStats.empty.obs;
  final Rx<SellerInventoryFilter> selectedFilter = SellerInventoryFilter.all.obs;

  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString paginationError = RxnString();

  int _currentPage = 1;
  int _totalPage = 1;

  bool get canLoadMore => _currentPage < _totalPage;

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  Future<void> loadProducts({bool refreshCatalogStats = true}) async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    paginationError.value = null;
    _currentPage = 1;

    final result = await _getSellerProductsUseCase(
      page: 1,
      limit: _pageSize,
      filter: selectedFilter.value,
    );
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (pageData) {
        products.assignAll(pageData.products);
        _currentPage = pageData.meta.page;
        _totalPage = pageData.meta.totalPage;
        if (selectedFilter.value == SellerInventoryFilter.all ||
            refreshCatalogStats) {
          stats.value = pageData.stats;
        }
      },
    );

    if (selectedFilter.value != SellerInventoryFilter.all &&
        refreshCatalogStats) {
      await _refreshFullCatalogStats();
    }
  }

  Future<void> _refreshFullCatalogStats() async {
    final allResult = await _getSellerProductsUseCase(
      page: 1,
      limit: 50,
      filter: SellerInventoryFilter.all,
    );
    allResult.fold(
      onFailure: (_) {},
      onSuccess: (allData) => stats.value = allData.stats,
    );
  }

  Future<void> refreshProducts() async {
    if (isRefreshing.value || isLoading.value) return;
    isRefreshing.value = true;
    paginationError.value = null;
    _currentPage = 1;

    final result = await _getSellerProductsUseCase(
      page: 1,
      limit: _pageSize,
      filter: selectedFilter.value,
    );
    isRefreshing.value = false;

    result.fold(
      onFailure: (failure) {
        if (products.isEmpty) {
          errorMessage.value = failure.message;
        }
      },
      onSuccess: (pageData) {
        errorMessage.value = null;
        products.assignAll(pageData.products);
        _currentPage = pageData.meta.page;
        _totalPage = pageData.meta.totalPage;
        if (selectedFilter.value == SellerInventoryFilter.all) {
          stats.value = pageData.stats;
        }
      },
    );

    if (selectedFilter.value != SellerInventoryFilter.all) {
      await _refreshFullCatalogStats();
    }
  }

  Future<void> changeFilter(SellerInventoryFilter filter) async {
    if (selectedFilter.value == filter && products.isNotEmpty) return;
    selectedFilter.value = filter;
    await loadProducts(refreshCatalogStats: filter == SellerInventoryFilter.all);
  }

  Future<void> loadMore() async {
    if (isLoading.value ||
        isRefreshing.value ||
        isLoadingMore.value ||
        !canLoadMore) {
      return;
    }

    isLoadingMore.value = true;
    paginationError.value = null;
    final nextPage = _currentPage + 1;

    final result = await _getSellerProductsUseCase(
      page: nextPage,
      limit: _pageSize,
      filter: selectedFilter.value,
    );
    isLoadingMore.value = false;

    result.fold(
      onFailure: (failure) => paginationError.value = failure.message,
      onSuccess: (pageData) {
        products.addAll(pageData.products);
        _currentPage = pageData.meta.page;
        _totalPage = pageData.meta.totalPage;
      },
    );
  }

  Future<void> openCreateProduct() async {
    final result = await _pushRoute(AppRoutes.sellerProductsCreate);
    if (result == true) {
      await refreshProducts();
      _onInventoryChanged?.call();
    }
  }

  Future<void> openEditProduct(SellerProduct product) async {
    final result = await _pushRoute(
      AppRoutes.sellerProductsEdit,
      arguments: product,
    );
    if (result == true) {
      await refreshProducts();
      _onInventoryChanged?.call();
    }
  }

  Future<dynamic> _pushRoute(String route, {Object? arguments}) async {
    final override = _onToNamed;
    if (override != null) {
      return override(route, arguments: arguments);
    }
    return Get.toNamed<dynamic>(route, arguments: arguments);
  }
}
