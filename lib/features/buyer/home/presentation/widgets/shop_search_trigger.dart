import 'package:flutter/material.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_icon.dart';

/// Tappable search trigger bar matching Figma `Search products` (`34:29`).
class ShopSearchTrigger extends StatelessWidget {
  const ShopSearchTrigger({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.oat,
      borderRadius: AppRadii.radius12,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.radius12,
        child: SizedBox(
          height: 48,
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            child: Row(
              children: [
                const AppIcon(
                  AppAssets.iconSearch,
                  size: 19,
                  color: AppColors.ink,
                ),
                const SizedBox(width: AppSpacing.s8),
                Text(
                  'Search products',
                  style: AppTypography.body(color: AppColors.cocoa),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
