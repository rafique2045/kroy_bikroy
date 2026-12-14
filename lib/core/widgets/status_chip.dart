import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

enum OrderBadgeStatus { paid, pending, expired, failed }

/// Fixed-color status pill matching `Order status /*` (`33:128`–`33:134`).
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({
    super.key,
    required this.status,
  });

  final OrderBadgeStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color bg, Color fg) = switch (status) {
      OrderBadgeStatus.paid => ('Paid', AppColors.forest, AppColors.paper),
      OrderBadgeStatus.pending => ('Pending', AppColors.sand, AppColors.cocoa),
      OrderBadgeStatus.expired => ('Expired', AppColors.oat, AppColors.ink),
      OrderBadgeStatus.failed => ('Failed', AppColors.terra, AppColors.paper),
    };

    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.radiusPill,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppTypography.label(color: fg),
      ),
    );
  }
}
