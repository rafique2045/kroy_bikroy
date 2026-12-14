import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_typography.dart';

/// Page title + subtitle block matching Figma `Screen heading` in Auth screens.
class AuthScreenHeading extends StatelessWidget {
  const AuthScreenHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.spacing = AppSpacing.s8,
  });

  final String title;
  final String subtitle;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.title(color: AppColors.ink),
        ),
        SizedBox(height: spacing),
        Text(
          subtitle,
          style: AppTypography.body(color: AppColors.cocoa),
        ),
      ],
    );
  }
}

/// 44px centered Forest link button matching Figma Auth action links.
class AuthTextLink extends StatelessWidget {
  const AuthTextLink({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      width: double.infinity,
      child: TextButton(
        onPressed: enabled ? onTap : null,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.forest,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.radius12),
        ),
        child: Text(
          label,
          style: AppTypography.bodyStrong(color: AppColors.forest),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// Tone-layered Terra error banner displayed above Auth CTAs on API/auth errors.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: AppColors.oat,
        borderRadius: AppRadii.radius12,
        border: Border.all(color: AppColors.terra.withValues(alpha: 0.5)),
      ),
      child: Text(
        message,
        style: AppTypography.small(color: AppColors.terra),
      ),
    );
  }
}
