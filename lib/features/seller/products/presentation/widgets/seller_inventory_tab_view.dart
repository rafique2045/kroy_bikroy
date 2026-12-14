import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/app_buttons.dart';
import '../../../../../core/widgets/app_filter_chips.dart';
import '../../../../../core/widgets/app_state_views.dart';
import '../../../../../core/widgets/app_top_bars.dart';
import '../../domain/entities/seller_product.dart';
import '../controllers/seller_products_controller.dart';
import 'seller_product_row.dart';

/// Inventory management tab matching Figma `My listings` (`36:664`, `36:733`).
class SellerInventoryTabView extends StatelessWidget {
  const SellerInventoryTabView({
    super.key,
    required this.controller,
    required this.avatarInitial,
    required this.onAvatarTap,
  });

  final SellerProductsController controller;
  final String avatarInitial;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.pixels >=
              notification.metrics.maxScrollExtent - 200) {
            controller.loadMore();
          }
          return false;
        },
        child: RefreshIndicator(
          color: AppColors.forest,
          backgroundColor: AppColors.paper,
          onRefresh: controller.refreshProducts,
          child: Obx(() {
            final isLoading = controller.isLoading.value;
            final isLoadingMore = controller.isLoadingMore.value;
            final error = controller.errorMessage.value;
            final pageError = controller.paginationError.value;
            final filter = controller.selectedFilter.value;
            final products = controller.products;
            final stats = controller.stats.value;

            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                  ),
                  sliver: SliverList.list(
                    children: [
                      const SizedBox(height: AppSpacing.s12),
                      AppBrandTopBar(
                        avatarInitial: avatarInitial,
                        onAvatarTap: onAvatarTap,
                      ),
                      const SizedBox(height: 23),
                      Text(
                        'Store inventory',
                        style: AppTypography.title(color: AppColors.ink),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        '${stats.totalListings} products · ${stats.totalUnits} units · ${Formatters.usd(stats.catalogValue)} value',
                        style: AppTypography.body(color: AppColors.cocoa),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      AppPrimaryButton(
                        label: 'Add new product',
                        onPressed: controller.openCreateProduct,
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      AppFilterChips<SellerInventoryFilter>(
                        items: SellerInventoryFilter.values,
                        selected: filter,
                        labelBuilder: (item) => item.label,
                        onSelected: controller.changeFilter,
                      ),
                      const SizedBox(height: AppSpacing.s16),
                    ],
                  ),
                ),
                if (isLoading && products.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenHorizontal,
                    ),
                    sliver: SliverList.list(
                      children: [
                        for (var i = 0; i < 4; i++) ...[
                          AppLoadingBox(
                            height: 76,
                            borderRadius: AppRadii.radius14,
                          ),
                          const SizedBox(height: AppSpacing.s12),
                        ],
                      ],
                    ),
                  )
                else if (error != null && products.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppErrorStateView(
                      message: error,
                      onRetry: controller.loadProducts,
                    ),
                  )
                else if (products.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyStateView(
                      iconPath: AppAssets.iconSell,
                      title: filter == SellerInventoryFilter.all
                          ? 'No products yet'
                          : 'No ${filter.label.toLowerCase()} products',
                      description: filter == SellerInventoryFilter.all
                          ? 'Add your first listing to start selling on Bazaarly.'
                          : 'Try switching inventory filters or adding stock.',
                      actionLabel: filter == SellerInventoryFilter.all
                          ? 'Add new product'
                          : 'Show all products',
                      onAction: filter == SellerInventoryFilter.all
                          ? controller.openCreateProduct
                          : () => controller
                              .changeFilter(SellerInventoryFilter.all),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenHorizontal,
                    ),
                    sliver: SliverList.list(
                      children: [
                        for (final product in products) ...[
                          SellerProductRow(
                            product: product,
                            onTap: () => controller.openEditProduct(product),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                        ],
                        if (isLoadingMore)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.s12,
                            ),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.forest,
                              ),
                            ),
                          )
                        else if (pageError != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.s12,
                            ),
                            child: AppSecondaryButton(
                              label: 'Retry loading more',
                              onPressed: controller.loadMore,
                            ),
                          ),
                        const SizedBox(height: AppSpacing.s16),
                      ],
                    ),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
