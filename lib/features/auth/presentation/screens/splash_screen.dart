import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/brand_wordmark.dart';
import '../controllers/splash_controller.dart';

/// Entry bootstrap screen checking stored JWT credentials and routing by role.
class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Obx(() {
          final error = controller.errorMessage.value;
          if (error != null) {
            return Column(
              children: [
                Expanded(
                  child: AppErrorStateView(
                    message: error,
                    onRetry: controller.bootstrap,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    0,
                    AppSpacing.screenHorizontal,
                    AppSpacing.s24,
                  ),
                  child: AppSecondaryButton(
                    label: 'Log in with another account',
                    onPressed: controller.continueToLogin,
                  ),
                ),
              ],
            );
          }

          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandWordmark(),
                const SizedBox(height: AppSpacing.s24),
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.forest),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(
                  'Checking your session...',
                  style: AppTypography.small(color: AppColors.cocoa),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
