import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/app_buttons.dart';
import '../../../../../core/widgets/app_state_views.dart';
import '../../../../../core/widgets/app_top_bars.dart';
import '../../../home/domain/entities/product_entity.dart';

typedef ProductRouteCallback = void Function();

/// Controller for the Buyer Product Detail screen.
///
/// The tapped [ProductEntity] is passed via route arguments from Buyer Home.
/// Checkout/payment endpoints are not part of the current API contract, so
/// `Buy now` surfaces an informational banner instead of a fake purchase.
class ProductDetailController extends GetxController {
  ProductDetailController({ProductRouteCallback? onBack})
      : _onBack = onBack;

  final Rxn<ProductEntity> product = Rxn<ProductEntity>();
  final RxInt quantity = 1.obs;
  final RxBool checkoutNoticeVisible = false.obs;

  final ProductRouteCallback? _onBack;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is ProductEntity) {
      product.value = arg;
    }
  }

  int get maxQuantity {
    final stock = product.value?.stock ?? 0;
    return stock < 1 ? 1 : stock;
  }

  double get totalPrice {
    final p = product.value;
    if (p == null) return 0;
    return p.price * quantity.value;
  }

  void increment() {
    if (quantity.value < maxQuantity) {
      quantity.value += 1;
    }
  }

  void decrement() {
    if (quantity.value > 1) {
      quantity.value -= 1;
    }
  }

  void requestCheckout() {
    final p = product.value;
    if (p == null || !p.isInStock) return;
    checkoutNoticeVisible.value = true;
  }

  void goBack() {
    final override = _onBack;
    if (override != null) {
      override();
      return;
    }
    Get.back<void>();
  }
}

/// Buyer Product Detail screen (`GET /products/:id` payload supplied via
/// navigation arguments from the Shop feed).
class ProductDetailScreen extends GetView<ProductDetailController> {
  const ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Obx(() {
          final product = controller.product.value;

          if (product == null) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
                vertical: AppSpacing.s16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppBackTopBar(
                    backLabel: 'Shop',
                    onBack: controller.goBack,
                  ),
                  const SizedBox(height: AppSpacing.s24),
                  const Spacer(),
                  AppEmptyStateView(
                    iconPath: 'assets/icons/shop.svg',
                    title: 'Product unavailable',
                    description:
                        'We could not load this listing. Please try again from the shop.',
                    actionLabel: 'Back to shop',
                    onAction: controller.goBack,
                  ),
                  const Spacer(),
                ],
              ),
            );
          }

          return CustomScrollView(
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
                        backLabel: 'Shop',
                        onBack: controller.goBack,
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      AppNetworkImage(
                        imagePath: product.imagePath,
                        height: 260,
                        width: double.infinity,
                        borderRadius: AppRadii.radius20,
                      ),
                      const SizedBox(height: AppSpacing.s20),
                      Text(
                        product.name,
                        style: AppTypography.title(color: AppColors.ink),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Row(
                        children: [
                          Text(
                            Formatters.usd(product.price),
                            style: AppTypography.title(
                              color: AppColors.forest,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Text(
                            product.isInStock
                                ? '${product.stock} in stock'
                                : 'Out of stock',
                            style: AppTypography.body(
                              color: product.isInStock
                                  ? AppColors.cocoa
                                  : AppColors.terra,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      if (product.isInStock) ...[
                        Text('Quantity', style: AppTypography.label()),
                        const SizedBox(height: AppSpacing.s8),
                        Row(
                          children: [
                            AppSecondaryButton(
                              label: '-',
                              onPressed: controller.decrement,
                              isDisabled: controller.quantity.value <= 1,
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            SizedBox(
                              width: 48,
                              child: Text(
                                '${controller.quantity.value}',
                                textAlign: TextAlign.center,
                                style: AppTypography.bodyStrong(
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            AppSecondaryButton(
                              label: '+',
                              onPressed: controller.increment,
                              isDisabled: controller.quantity.value >=
                                  controller.maxQuantity,
                            ),
                            const Spacer(),
                            Text(
                              'Total ${Formatters.usd(controller.totalPrice)}',
                              style: AppTypography.bodyStrong(
                                color: AppColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (controller.checkoutNoticeVisible.value) ...[
                        const SizedBox(height: AppSpacing.s16),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.s12),
                          decoration: BoxDecoration(
                            color: AppColors.oat,
                            borderRadius: AppRadii.radius14,
                          ),
                          child: Text(
                            'Checkout and payments are coming soon. '
                            'This listing can be viewed but not purchased yet.',
                            style: AppTypography.small(color: AppColors.cocoa),
                          ),
                        ),
                      ],
                      const Spacer(),
                      const SizedBox(height: AppSpacing.s24),
                      AppPrimaryButton(
                        label: product.isInStock ? 'Buy now' : 'Out of stock',
                        isDisabled: !product.isInStock,
                        onPressed: controller.requestCheckout,
                      ),
                      const SizedBox(height: AppSpacing.s24),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
