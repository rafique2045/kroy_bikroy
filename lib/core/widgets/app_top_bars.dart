import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'account_avatar.dart';
import 'app_icon.dart';
import 'brand_wordmark.dart';

/// Top bar with Bazaarly wordmark and optional trailing account avatar.
class AppBrandTopBar extends StatelessWidget {
  const AppBrandTopBar({
    super.key,
    this.avatarInitial,
    this.onAvatarTap,
  });

  final String? avatarInitial;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const BrandWordmark(),
          if (avatarInitial != null)
            AccountAvatar(
              initial: avatarInitial!,
              onTap: onAvatarTap,
            ),
        ],
      ),
    );
  }
}

/// Top bar with back arrow, parent screen label, and optional trailing avatar.
class AppBackTopBar extends StatelessWidget {
  const AppBackTopBar({
    super.key,
    required this.backLabel,
    this.onBack,
    this.avatarInitial,
    this.onAvatarTap,
  });

  final String backLabel;
  final VoidCallback? onBack;
  final String? avatarInitial;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppIcon(
                  AppAssets.iconArrow,
                  size: 21,
                  color: AppColors.ink,
                ),
                const SizedBox(width: 12),
                Text(
                  backLabel,
                  style: AppTypography.h3(color: AppColors.ink),
                ),
              ],
            ),
          ),
          if (avatarInitial != null)
            AccountAvatar(
              initial: avatarInitial!,
              onTap: onAvatarTap,
            ),
        ],
      ),
    );
  }
}
