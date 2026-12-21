import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_buttons.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/app_top_bars.dart';
import '../../../../auth/presentation/widgets/auth_components.dart';
import '../controllers/seller_store_account_controller.dart';

/// Screen allowing a seller to update their store / owner display name via `PATCH /auth/me`.
class SellerEditStoreScreen extends GetView<SellerStoreAccountController> {
  const SellerEditStoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;
      final formError = controller.formError.value;
      final nameError = controller.fieldErrors['name'];

      return Scaffold(
        backgroundColor: AppColors.paper,
        body: SafeArea(
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.s12),
                      AppBackTopBar(
                        backLabel: 'Store profile',
                        onBack: isSubmitting ? null : controller.goBack,
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Text(
                        'Update your store',
                        style: AppTypography.title(color: AppColors.ink),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        'Update the seller & store display name shown on your account.',
                        style: AppTypography.body(color: AppColors.cocoa),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Form(
                        key: controller.nameFormKey,
                        autovalidateMode: controller.autovalidateMode.value,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              label: 'Store or seller name',
                              hintText: 'Your store name',
                              controller: controller.storeNameController,
                              errorText: nameError,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.done,
                              enabled: !isSubmitting,
                              validator: controller.validateStoreName,
                              onChanged: (_) =>
                                  controller.onFieldChanged('name'),
                              onSubmitted: (_) => controller.saveStoreName(),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.s16),
                              decoration: BoxDecoration(
                                color: AppColors.oat,
                                borderRadius: AppRadii.radius14,
                              ),
                              child: Text(
                                'Note: The current backend API supports updating your seller/store display name via /auth/me. Dedicated store bio and banner endpoints are not exposed yet.',
                                style:
                                    AppTypography.small(color: AppColors.cocoa),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (formError != null) ...[
                        const SizedBox(height: AppSpacing.s16),
                        AuthErrorBanner(message: formError),
                      ],
                      const Spacer(),
                      const SizedBox(height: AppSpacing.s24),
                      AppPrimaryButton(
                        label: 'Save changes',
                        isLoading: isSubmitting,
                        onPressed: controller.saveStoreName,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      AppSecondaryButton(
                        label: 'Cancel',
                        isDisabled: isSubmitting,
                        onPressed: controller.goBack,
                      ),
                      const SizedBox(height: AppSpacing.s24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
