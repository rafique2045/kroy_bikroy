import 'package:flutter/material.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/widgets/app_icon.dart';
import '../../../../../core/widgets/app_state_views.dart';
import '../../domain/entities/seller_product.dart';

/// Inventory list row matching Figma `Seller / Product row` (`33:142`).
class SellerProductRow extends StatelessWidget {
  const SellerProductRow({
    super.key,
    required this.product,
    required this.onTap,
  });

  final SellerProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final stockSubtitle = product.isOutOfStock
        ? '${Formatters.usd(product.price)} · Out of stock'
        : '${Formatters.usd(product.price)} · ${product.stock} in stock';

    return Material(
      color: AppColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.radius14,
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.radius14,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 76),
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Row(
              children: [
                AppNetworkImage(
                  imagePath: product.imagePath,
                  width: 52,
                  height: 52,
                  borderRadius: AppRadii.radius12,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        product.name,
                        style: AppTypography.h3(color: AppColors.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              stockSubtitle,
                              style: AppTypography.small(color: AppColors.cocoa),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (product.isLowStock || product.isOutOfStock) ...[
                            const SizedBox(width: AppSpacing.s8),
                            _StockStateBadge(isOutOfStock: product.isOutOfStock),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                const AppIcon(
                  AppAssets.iconRight,
                  size: 20,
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

class _StockStateBadge extends StatelessWidget {
  const _StockStateBadge({required this.isOutOfStock});

  final bool isOutOfStock;

  @override
  Widget build(BuildContext context) {
    final bg = isOutOfStock ? AppColors.terra : AppColors.sand;
    final fg = isOutOfStock ? AppColors.paper : AppColors.cocoa;
    final label = isOutOfStock ? 'Out' : 'Low';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.radiusPill,
      ),
      child: Text(
        label,
        style: AppTypography.label(color: fg),
      ),
    );
  }
}
