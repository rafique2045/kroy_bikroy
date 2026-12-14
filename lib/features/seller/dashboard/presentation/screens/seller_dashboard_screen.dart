import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_state_views.dart';
import '../../../../../core/widgets/app_top_bars.dart';
import '../../../../../core/widgets/shell_bottom_nav.dart';
import '../../../../../core/widgets/shell_tab_views.dart';
import '../controllers/seller_dashboard_controller.dart';
import '../widgets/seller_kpi_card.dart';
import '../widgets/seller_user_row.dart';

/// Authenticated Seller/Admin Dashboard (`Admin dashboard`, Figma `36:920`) with 3-tab navigation.
class SellerDashboardScreen extends GetView<SellerDashboardController> {
  const SellerDashboardScreen({super.key});

  static const List<ShellNavItemData> _tabs = [
    ShellNavItemData(label: 'Dashboard', iconPath: AppAssets.iconGrid),
    ShellNavItemData(label: 'Users', iconPath: AppAssets.iconUsers),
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
            _SellerOverviewView(controller: controller),
            ShellSectionPlaceholderView(
              iconPath: AppAssets.iconUsers,
              title: 'Users',
              description:
                  'Full user directory management will be added in a future phase.',
              avatarInitial: avatarInitial,
              onAvatarTap: () => controller.selectTab(2),
            ),
            ShellProfileSummaryView(
              avatarInitial: avatarInitial,
              displayName: user?.name ?? 'Signed-in admin',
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

class _SellerOverviewView extends StatelessWidget {
  const _SellerOverviewView({required this.controller});

  final SellerDashboardController controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.forest,
        backgroundColor: AppColors.paper,
        onRefresh: controller.refreshDashboard,
        child: Obx(() {
          final isLoading = controller.isLoading.value;
          final error = controller.errorMessage.value;
          final summary = controller.summary.value;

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
                    const SizedBox(height: 23),
                    Text(
                      'Admin dashboard',
                      style: AppTypography.title(color: AppColors.ink),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      'Manage access to the marketplace.',
                      style: AppTypography.body(color: AppColors.cocoa),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
              if (isLoading && summary == null)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                  ),
                  sliver: SliverList.list(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppLoadingBox(
                              height: 120,
                              borderRadius: AppRadii.radius20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gridGutter),
                          Expanded(
                            child: AppLoadingBox(
                              height: 120,
                              borderRadius: AppRadii.radius20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),
                      AppLoadingBox(
                        height: 76,
                        borderRadius: AppRadii.radius14,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      AppLoadingBox(
                        height: 76,
                        borderRadius: AppRadii.radius14,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      AppLoadingBox(
                        height: 76,
                        borderRadius: AppRadii.radius14,
                      ),
                    ],
                  ),
                )
              else if (error != null && summary == null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppErrorStateView(
                    message: error,
                    onRetry: controller.loadDashboard,
                  ),
                )
              else if (summary != null)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                  ),
                  sliver: SliverList.list(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: SellerKpiCard(
                              label: 'All accounts',
                              value: summary.totalUsers,
                              sublabel: 'Total accounts',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gridGutter),
                          Expanded(
                            child: SellerKpiCard(
                              label: 'Admins',
                              value: summary.totalAdmins,
                              sublabel: 'Manage access',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 38),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent users',
                            style: AppTypography.h2(color: AppColors.ink),
                          ),
                          GestureDetector(
                            onTap: () => controller.selectTab(1),
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.s4,
                              ),
                              child: Text(
                                'View all',
                                style: AppTypography.bodyStrong(
                                  color: AppColors.forest,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (summary.recentUsers.isEmpty)
                        const AppEmptyStateView(
                          iconPath: AppAssets.iconUsers,
                          title: 'No users found',
                          description:
                              'Registered marketplace accounts will appear here.',
                        )
                      else
                        for (final user in summary.recentUsers) ...[
                          SellerUserRow(
                            user: user,
                            onTap: () => controller.openUserDetail(user),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                        ],
                      const SizedBox(height: AppSpacing.s16),
                    ],
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}
