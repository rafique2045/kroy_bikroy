import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_buttons.dart';
import '../../../../../core/widgets/app_icon.dart';
import '../../../../../core/widgets/app_state_views.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/app_top_bars.dart';
import '../../../../auth/presentation/widgets/auth_components.dart';
import '../controllers/seller_product_form_controller.dart';

/// Edit product screen matching Figma `Edit listing` (`36:833`, `36:876`, `46:1074`).
class EditProductScreen extends GetView<SellerProductFormController> {
  const EditProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;
      final isReady = controller.isFormReady.value;
      final formError = controller.formError.value;
      final imageError = controller.imageError.value;
      final pickedPath = controller.pickedImagePath.value;
      final pickedName = controller.pickedImageName.value;
      final existingImage = controller.existingImagePath;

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
                        backLabel: 'Inventory',
                        onBack: isSubmitting ? null : controller.cancel,
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Text(
                        'Edit product',
                        style: AppTypography.title(color: AppColors.ink),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        'Update price, stock quantity, or listing photo.',
                        style: AppTypography.body(color: AppColors.cocoa),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Form(
                        key: controller.formKey,
                        autovalidateMode: controller.autovalidateMode.value,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              label: 'Product name',
                              hintText: 'Product name',
                              controller: controller.nameController,
                              errorText: controller.fieldErrors['name'],
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              enabled: !isSubmitting,
                              validator: controller.validateName,
                              onChanged: (_) =>
                                  controller.onFieldChanged('name'),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    label: 'Price (USD)',
                                    hintText: '0.00',
                                    controller: controller.priceController,
                                    errorText: controller.fieldErrors['price'],
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    textInputAction: TextInputAction.next,
                                    enabled: !isSubmitting,
                                    validator: controller.validatePrice,
                                    onChanged: (_) =>
                                        controller.onFieldChanged('price'),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s12),
                                Expanded(
                                  child: AppTextField(
                                    label: 'Stock quantity',
                                    hintText: '0',
                                    controller: controller.stockController,
                                    errorText: controller.fieldErrors['stock'],
                                    keyboardType: TextInputType.number,
                                    textInputAction: TextInputAction.done,
                                    enabled: !isSubmitting,
                                    validator: controller.validateStock,
                                    onChanged: (_) =>
                                        controller.onFieldChanged('stock'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            Text(
                              'Current photo',
                              style:
                                  AppTypography.bodyStrong(color: AppColors.ink),
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            _EditPhotoCard(
                              key: const Key('edit_product_photo_card'),
                              existingImagePath: existingImage,
                              pickedPath: pickedPath,
                              pickedName: pickedName,
                              hasLocalFile: controller.hasLocalPreviewFile,
                              errorText: imageError ??
                                  controller.fieldErrors['image'],
                              enabled: !isSubmitting,
                              onTap: controller.pickImage,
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
                        isDisabled: !isReady,
                        onPressed: controller.submitUpdate,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      AppSecondaryButton(
                        label: 'Delete product',
                        isDisabled: isSubmitting,
                        onPressed: controller.openDeleteConfirmation,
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

class _EditPhotoCard extends StatelessWidget {
  const _EditPhotoCard({
    super.key,
    required this.existingImagePath,
    required this.pickedPath,
    required this.pickedName,
    required this.hasLocalFile,
    required this.errorText,
    required this.enabled,
    required this.onTap,
  });

  final String existingImagePath;
  final String? pickedPath;
  final String? pickedName;
  final bool hasLocalFile;
  final String? errorText;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasPicked = pickedPath != null && pickedPath!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: AppColors.oat,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.radius14,
            side: BorderSide(
              color: errorText != null ? AppColors.terra : Colors.transparent,
              width: 1,
            ),
          ),
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: AppRadii.radius14,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 91),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s14,
                ),
                child: Row(
                  children: [
                    if (hasPicked && hasLocalFile)
                      ClipRRect(
                        borderRadius: AppRadii.radius12,
                        child: Image.file(
                          File(pickedPath!),
                          width: 58,
                          height: 58,
                          fit: BoxFit.cover,
                        ),
                      )
                    else if (hasPicked)
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: AppColors.forest,
                          borderRadius: AppRadii.radius12,
                        ),
                        alignment: Alignment.center,
                        child: const AppIcon(
                          AppAssets.iconCheck,
                          size: 24,
                          color: AppColors.paper,
                        ),
                      )
                    else
                      AppNetworkImage(
                        imagePath: existingImagePath,
                        width: 58,
                        height: 58,
                        borderRadius: AppRadii.radius12,
                      ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            hasPicked
                                ? (pickedName ?? 'Replacement photo ready')
                                : 'Product photo',
                            style: AppTypography.bodyStrong(
                              color: AppColors.ink,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            'Choose a new photo to replace it',
                            style: AppTypography.small(color: AppColors.cocoa),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: AppTypography.small(color: AppColors.terra),
          ),
        ],
      ],
    );
  }
}
