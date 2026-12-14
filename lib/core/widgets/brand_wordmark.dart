import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

/// Bazaarly monogram + wordmark component (`33:116`).
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            color: AppColors.forest,
            borderRadius: AppRadii.radius12,
          ),
          alignment: Alignment.center,
          child: Text(
            'B',
            style: AppTypography.h2(color: AppColors.paper),
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Text(
          'Bazaarly',
          style: AppTypography.h2(color: AppColors.ink),
        ),
      ],
    );
  }
}
