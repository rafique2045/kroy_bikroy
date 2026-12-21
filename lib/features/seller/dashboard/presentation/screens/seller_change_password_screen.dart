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

/// Seller Change Password screen (`PATCH /auth/change-password`, Figma `36:489` / `46:1137`).
class SellerChangePasswordScreen extends GetView<SellerStoreAccountController> {
  const SellerChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;
      final formError = controller.formError.value;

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
                        'Change password',
                        style: AppTypography.title(color: AppColors.ink),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        'Enter your current password and choose a new password.',
                        style: AppTypography.body(color: AppColors.cocoa),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Form(
                        key: controller.passwordFormKey,
                        autovalidateMode: controller.autovalidateMode.value,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              label: 'Current password',
                              hintText: 'Enter current password',
                              controller: controller.currentPasswordController,
                              errorText:
                                  controller.fieldErrors['currentPassword'],
                              obscureText: true,
                              showObscureToggle: true,
                              textInputAction: TextInputAction.next,
                              enabled: !isSubmitting,
                              validator: controller.validateCurrentPassword,
                              onChanged: (_) =>
                                  controller.onFieldChanged('currentPassword'),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            AppTextField(
                              label: 'New password',
                              hintText: 'At least 6 characters',
                              controller: controller.newPasswordController,
                              errorText: controller.fieldErrors['newPassword'],
                              obscureText: true,
                              showObscureToggle: true,
                              textInputAction: TextInputAction.done,
                              enabled: !isSubmitting,
                              validator: controller.validateNewPassword,
                              onChanged: (_) =>
                                  controller.onFieldChanged('newPassword'),
                              onSubmitted: (_) => controller.savePassword(),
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
                        label: 'Save password',
                        isLoading: isSubmitting,
                        onPressed: controller.savePassword,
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
