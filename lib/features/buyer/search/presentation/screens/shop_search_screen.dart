import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_icon.dart';
import '../../../../../core/widgets/app_state_views.dart';
import '../../../../../core/widgets/app_top_bars.dart';
import '../../../../routes/app_routes.dart';
import '../../../home/domain/entities/product_entity.dart';
import '../../../home/domain/entities/shop_sort_option.dart';
import '../../../home/domain/usecases/get_buyer_home_feed_usecase.dart';

typedef ShopSearchRouteCallback = void Function(
  String route, {
  Object? arguments,
});

/// Controller for the Buyer Shop Search screen.
///
/// The backend `GET /products/shop` contract exposes no `?q=` parameter, so
/// search runs client-side over the fetched catalog pages with debounced
/// input and progressive "load more" paging.
class ShopSearchController extends GetxController {
  ShopSearchController({
    required GetBuyerHomeFeedUseCase getBuyerHomeFeedUseCase,
    ShopSearchRouteCallback? onToNamed,
    ShopSearchRouteCallback? onBack,
    this.debounce = const Duration(milliseconds: 300),
  })  : _getBuyerHomeFeedUseCase = getBuyerHomeFeedUseCase,
        _onToNamed = onToNamed,
        _onBack = onBack;

  final GetBuyerHomeFeedUseCase _getBuyerHomeFeedUseCase;
  final ShopSearchRouteCallback? _onToNamed;
  final ShopSearchRouteCallback? _onBack;
  final Duration debounce;

  final TextEditingController queryController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final RxString query = ''.obs;
  final RxList<ProductEntity> catalog = <ProductEntity>[].obs;
  final Rx<ShopSortOption> selectedSort = ShopSortOption.newest.obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxnString errorMessage = RxnString();

  Timer? _debounceTimer;

  List<ProductEntity> get results {
    final q = query.value.trim().toLowerCase();
    final filtered = q.isEmpty
        ? List<ProductEntity>.of(catalog)
        : catalog
            .where((p) => p.name.toLowerCase().contains(q))
            .toList(growable: false);
    return GetBuyerHomeFeedUseCase.sortProducts(filtered, selectedSort.value);
  }

  bool get hasMorePages => _hasMore;
  bool _hasMore = false;
  int _page = 1;

  @override
  void onInit() {
    super.onInit();
    loadCatalog();
    scrollController.addListener(_onScroll);
  }

  void onQueryChanged(String value) {
    if (query.value != value) {
      query.value = value;
    }
    _debounceTimer?.cancel();
    // Fetch additional pages while the user keeps typing so deeper
    // listings become searchable too.
    _debounceTimer = Timer(debounce, () {
      if (hasMorePages && !isLoadingMore.value && !isLoading.value) {
        loadMore();
      }
    });
  }

  Future<void> loadCatalog() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _getBuyerHomeFeedUseCase(
      page: 1,
      sort: selectedSort.value,
    );
    isLoading.value = false;

    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (feed) {
        catalog.assignAll(feed.products);
        _page = feed.meta.page;
        _hasMore = feed.meta.hasNextPage;
      },
    );
  }

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !_hasMore) return;
    isLoadingMore.value = true;

    final result = await _getBuyerHomeFeedUseCase(
      page: _page + 1,
      sort: selectedSort.value,
    );
    isLoadingMore.value = false;

    result.fold(
      onFailure: (_) {},
      onSuccess: (feed) {
        final existingIds = catalog.map((p) => p.id).toSet();
        catalog.addAll(feed.products.where((p) => !existingIds.contains(p.id)));
        _page = feed.meta.page;
        _hasMore = feed.meta.hasNextPage;
      },
    );
  }

  void changeSort(ShopSortOption option) {
    if (selectedSort.value != option) {
      selectedSort.value = option;
    }
  }

  void openProductDetail(ProductEntity product) {
    final override = _onToNamed;
    if (override != null) {
      override(AppRoutes.buyerProductDetail, arguments: product);
      return;
    }
    Get.toNamed<void>(AppRoutes.buyerProductDetail, arguments: product);
  }

  void goBack() {
    final override = _onBack;
    if (override != null) {
      override('back');
      return;
    }
    Get.back<void>();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      loadMore();
    }
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    queryController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}

/// Buyer Shop Search screen (`/buyer/shop/search`).
class ShopSearchScreen extends GetView<ShopSearchController> {
  const ShopSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.s12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppBackTopBar(
                backLabel: 'Shop',
                onBack: controller.goBack,
              ),
              const SizedBox(height: AppSpacing.s16),
              _SearchField(controller: controller),
              const SizedBox(height: AppSpacing.s16),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.errorMessage.value != null &&
                      controller.catalog.isEmpty) {
                    return AppErrorStateView(
                      message: controller.errorMessage.value!,
                      onRetry: controller.loadCatalog,
                    );
                  }
                  final results = controller.results;
                  if (results.isEmpty) {
                    return AppEmptyStateView(
                      iconPath: AppAssets.iconSearch,
                      title: 'No matches',
                      description: controller.query.value.trim().isEmpty
                          ? 'This shop has no listings yet.'
                          : 'No products match "${controller.query.value.trim()}".',
                    );
                  }
                  return ListView.builder(
                    controller: controller.scrollController,
                    itemCount: results.length +
                        (controller.isLoadingMore.value ? 1 : 0),
                    itemBuilder: (_, index) {
                      if (index >= results.length) {
                        return const Padding(
                          padding: EdgeInsets.all(AppSpacing.s16),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      final product = results[index];
                      return _SearchResultRow(
                        product: product,
                        onTap: () => controller.openProductDetail(product),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final ShopSearchController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.oat,
        borderRadius: AppRadii.radius12,
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.only(left: AppSpacing.s16),
            child: AppIcon(
              AppAssets.iconSearch,
              size: 19,
              color: AppColors.ink,
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller.queryController,
              onChanged: controller.onQueryChanged,
              textInputAction: TextInputAction.search,
              style: AppTypography.body(color: AppColors.ink),
              decoration: InputDecoration(
                hintText: 'Search products',
                hintStyle: AppTypography.body(color: AppColors.cocoa),
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8,
                  vertical: AppSpacing.s14,
                ),
              ),
            ),
          ),
          Obx(() {
            if (controller.query.value.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(right: AppSpacing.s12),
              child: InkWell(
                onTap: () {
                  controller.queryController.clear();
                  controller.onQueryChanged('');
                },
                child: const AppIcon(
                  AppAssets.iconClose,
                  size: 16,
                  color: AppColors.cocoa,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _SearchResultRow extends StatelessWidget {
  const _SearchResultRow({
    required this.product,
    required this.onTap,
  });

  final ProductEntity product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: Material(
        color: AppColors.paper,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.radius14,
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.radius14,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s12),
            child: Row(
              children: [
                AppNetworkImage(
                  imagePath: product.imagePath,
                  width: 56,
                  height: 56,
                  borderRadius: AppRadii.radius12,
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: AppTypography.h3(color: AppColors.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        product.isInStock
                            ? '${product.stock} in stock'
                            : 'Out of stock',
                        style: AppTypography.small(color: AppColors.cocoa),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                AppIcon(
                  AppAssets.iconRight,
                  size: 17,
                  color: AppColors.cocoa,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
