import 'package:flutter/material.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_icon.dart';
import '../../domain/entities/shop_sort_option.dart';

/// Bottom sheet selector matching Figma `Shop · Sort options` (`37:819`).
class ShopSortSheet extends StatelessWidget {
  const ShopSortSheet({
    super.key,
    required this.selectedSort,
    required this.onSelect,
  });

  final ShopSortOption selectedSort;
  final ValueChanged<ShopSortOption> onSelect;

  static Future<ShopSortOption?> show(
    BuildContext context, {
    required ShopSortOption selectedSort,
  }) {
    return showModalBottomSheet<ShopSortOption>(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => ShopSortSheet(
        selectedSort: selectedSort,
        onSelect: (option) => Navigator.of(sheetContext).pop(option),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.s20,
          AppSpacing.screenHorizontal,
          AppSpacing.s24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sort listings',
              style: AppTypography.h2(color: AppColors.ink),
            ),
            const SizedBox(height: AppSpacing.s16),
            for (final option in ShopSortOption.values) ...[
              _SortOptionRow(
                option: option,
                isSelected: option == selectedSort,
                onTap: () => onSelect(option),
              ),
              if (option != ShopSortOption.values.last)
                const SizedBox(height: AppSpacing.s12),
            ],
          ],
        ),
      ),
    );
  }
}

class _SortOptionRow extends StatelessWidget {
  const _SortOptionRow({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final ShopSortOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.oat,
      borderRadius: AppRadii.radius14,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.radius14,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s14,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                option.label,
                style: AppTypography.bodyStrong(
                  color: isSelected ? AppColors.forest : AppColors.ink,
                ),
              ),
              AppIcon(
                isSelected ? AppAssets.iconCheck : AppAssets.iconRight,
                size: 18,
                color: isSelected ? AppColors.forest : AppColors.cocoa,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
