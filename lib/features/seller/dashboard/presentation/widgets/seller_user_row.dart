import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_radii.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../auth/domain/entities/user_entity.dart';

/// User summary list item matching Figma `Admin / User row` (`33:151`).
class SellerUserRow extends StatelessWidget {
  const SellerUserRow({
    super.key,
    required this.user,
    required this.onTap,
  });

  final UserEntity user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final roleLabel = switch (user.role) {
      UserRole.seller => 'Admin',
      UserRole.buyer => 'User',
      UserRole.unknown => 'Unknown',
    };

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
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s14,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  child: Text(
                    user.initial,
                    style: AppTypography.bodyStrong(color: AppColors.forest),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        user.name,
                        style: AppTypography.h3(color: AppColors.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        user.email,
                        style: AppTypography.small(color: AppColors.cocoa),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Text(
                  roleLabel,
                  style: AppTypography.label(color: AppColors.forest),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
