import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_buttons.dart';
import '../../../../../core/widgets/app_icon.dart';
import '../../../../../core/widgets/app_top_bars.dart';
import '../../../../auth/presentation/widgets/auth_components.dart';
import '../controllers/seller_product_form_controller.dart';

/// Delete confirmation screen matching Figma `Delete product confirmation` (`36:1221`).
class DeleteProductConfirmScreen extends GetView<SellerProductFormController> {
  const DeleteProductConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDeleting = controller.isDeleting.value;
      final product = controller.editingProduct.value;
      final formError = controller.formError.value;
      final name = product?.name ?? 'this product';

      return Scaffold(
        backgroundColor: AppColors.paper,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.s12),
                AppBackTopBar(
                  backLabel: 'Edit product',
                  onBack: isDeleting ? null : controller.cancel,
                ),
                const Spacer(),
                Center(
                  child: Container(
                    width: 62,
                    height: 62,
                    decoration: const BoxDecoration(
                      color: AppColors.sand,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const AppIcon(
                      AppAssets.iconClose,
                      size: 26,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s20),
                Text(
                  'Delete this product?',
                  style: AppTypography.title(color: AppColors.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s12),
                Text(
                  '“$name” will be removed from Bazaarly Shop. Existing orders already placed will keep the item record.',
                  style: AppTypography.body(color: AppColors.cocoa),
                  textAlign: TextAlign.center,
                ),
                if (formError != null) ...[
                  const SizedBox(height: AppSpacing.s20),
                  AuthErrorBanner(message: formError),
                ],
                const Spacer(),
                AppDangerButton(
                  label: 'Delete product',
                  isLoading: isDeleting,
                  onPressed: controller.confirmDelete,
                ),
                const SizedBox(height: AppSpacing.s12),
                AppSecondaryButton(
                  label: 'Go back',
                  isDisabled: isDeleting,
                  onPressed: controller.cancel,
                ),
                const SizedBox(height: AppSpacing.s24),
              ],
            ),
          ),
        ),
      );
    });
  }
}
