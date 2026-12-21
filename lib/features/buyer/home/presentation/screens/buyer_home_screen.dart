import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_buttons.dart';
import '../../../../../core/widgets/app_icon.dart';
import '../../../../../core/widgets/app_state_views.dart';
import '../../../../../core/widgets/app_top_bars.dart';
import '../../../../../core/widgets/shell_bottom_nav.dart';
import '../../../../../core/widgets/shell_tab_views.dart';
import '../controllers/buyer_home_controller.dart';
import '../widgets/shop_hero_banner.dart';
import '../widgets/shop_product_card.dart';
import '../widgets/shop_search_trigger.dart';
import '../widgets/shop_sort_sheet.dart';

/// Authenticated Buyer Home screen (`Shop`, Figma `34:5`) with 3-tab Buyer navigation.
class BuyerHomeScreen extends GetView<BuyerHomeController> {
  const BuyerHomeScreen({super.key});

  static const List<ShellNavItemData> _tabs = [
    ShellNavItemData(label: 'Shop', iconPath: AppAssets.iconShop),
    ShellNavItemData(label: 'Orders', iconPath: AppAssets.iconOrders),
    ShellNavItemData(label: 'Sell', iconPath: AppAssets.iconSell),
    ShellNavItemData(label: 'Profile', iconPath: AppAssets.iconProfile),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final index = controller.currentTab.value;
      final avatarInitial = controller.avatarInitial;
      final user = controller.currentUser.value;

      return Scaffold(
        backgroundColor: AppColors.paper,
        body: IndexedStack(
          index: index,
          children: [
            _BuyerShopFeedView(controller: controller),
            ShellSectionPlaceholderView(
              iconPath: AppAssets.iconOrders,
              title: 'My orders',
              description: 'Order tracking will be added in a future phase.',
              avatarInitial: avatarInitial,
              onAvatarTap: () => controller.selectTab(2),
            ),
            ShellSectionPlaceholderView(
              iconPath: AppAssets.iconOrders,
              title: 'My Sells',
              description: 'Sells tracking will be added in a future phase.',
              avatarInitial: avatarInitial,
              onAvatarTap: () => controller.selectTab(3),
            ),
            ShellProfileSummaryView(
              avatarInitial: avatarInitial,
              displayName: user?.name ?? 'Signed-in buyer',
              email: user?.email,
              isLoggingOut: controller.isLoggingOut.value,
              onLogout: controller.logout,
            ),
          ],
        ),
        bottomNavigationBar: ShellBottomNavBar(
          items: _tabs,
          currentIndex: index,
          onTap: controller.selectTab,
        ),
      );
    });
  }
}

class _BuyerShopFeedView extends StatelessWidget {
  const _BuyerShopFeedView({required this.controller});

  final BuyerHomeController controller;

  Future<void> _openSortPicker(BuildContext context) async {
    final chosen = await ShopSortSheet.show(
      context,
      selectedSort: controller.selectedSort.value,
    );
    if (chosen != null) {
      await controller.changeSort(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.35);
    final cardExtent = 181.0 * scale;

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
          onRefresh: controller.refreshFeed,
          child: Obx(() {
            final isLoading = controller.isLoading.value;
            final isLoadingMore = controller.isLoadingMore.value;
            final error = controller.errorMessage.value;
            final pageError = controller.paginationError.value;
            final products = controller.products;
            final sortLabel = controller.selectedSort.value.compactLabel;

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
                        avatarInitial: controller.avatarInitial,
                        onAvatarTap: () => controller.selectTab(2),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      const ShopHeroBanner(),
                      const SizedBox(height: 18),
                      ShopSearchTrigger(onTap: controller.openSearch),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Latest listings',
                            style: AppTypography.h2(color: AppColors.ink),
                          ),
                          InkWell(
                            onTap: () => _openSortPicker(context),
                            borderRadius: AppRadii.radius12,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s4,
                                vertical: AppSpacing.s4,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    sortLabel,
                                    style: AppTypography.small(
                                      color: AppColors.cocoa,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s8),
                                  const AppIcon(
                                    AppAssets.iconDown,
                                    size: 16,
                                    color: AppColors.ink,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
                if (isLoading && products.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenHorizontal,
                    ),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: AppSpacing.gridGutter,
                        mainAxisSpacing: AppSpacing.gridRowGap,
                        mainAxisExtent: cardExtent,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (_, _) => AppLoadingBox(
                          height: cardExtent,
                          borderRadius: AppRadii.radius16,
                        ),
                        childCount: 4,
                      ),
                    ),
                  )
                else if (error != null && products.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppErrorStateView(
                      message: error,
                      onRetry: controller.loadInitial,
                    ),
                  )
                else if (products.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyStateView(
                      iconPath: AppAssets.iconShop,
                      title: 'No products available',
                      description:
                          'Check back soon for new listings from independent sellers.',
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenHorizontal,
                    ),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: AppSpacing.gridGutter,
                        mainAxisSpacing: AppSpacing.gridRowGap,
                        mainAxisExtent: cardExtent,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (_, index) {
                          final product = products[index];
                          return ShopProductCard(
                            product: product,
                            onTap: () => controller.openProductDetail(product),
                          );
                        },
                        childCount: products.length,
                      ),
                    ),
                  ),
                  if (isLoadingMore)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.s16),
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.forest,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (pageError != null && !isLoadingMore)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenHorizontal,
                        AppSpacing.s12,
                        AppSpacing.screenHorizontal,
                        0,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: AppSecondaryButton(
                          label: 'Retry loading more',
                          onPressed: controller.loadMore,
                        ),
                      ),
                    ),
                ],
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.s24),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
