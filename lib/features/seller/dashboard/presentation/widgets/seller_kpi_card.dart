import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';

/// Flat tone-layered KPI summary card matching Figma `Account metrics` (`36:942` / `36:946`).
class SellerKpiCard extends StatelessWidget {
  const SellerKpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.sublabel,
  });

  final String label;
  final int value;
  final String sublabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.oat,
        borderRadius: AppRadii.radius20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.small(color: AppColors.cocoa),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            value.toString(),
            style: AppTypography.title(color: AppColors.forest),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            sublabel,
            style: AppTypography.small(color: AppColors.cocoa),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
