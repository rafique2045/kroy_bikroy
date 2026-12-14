import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';
import 'account_avatar.dart';
import 'app_buttons.dart';
import 'app_state_views.dart';
import 'app_top_bars.dart';

/// Shared placeholder tab for role shell sections not yet implemented.
class ShellSectionPlaceholderView extends StatelessWidget {
  const ShellSectionPlaceholderView({
    super.key,
    required this.iconPath,
    required this.title,
    required this.description,
    required this.avatarInitial,
    required this.onAvatarTap,
  });

  final String iconPath;
  final String title;
  final String description;
  final String avatarInitial;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
        ),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.s12),
            AppBrandTopBar(
              avatarInitial: avatarInitial,
              onAvatarTap: onAvatarTap,
            ),
            Expanded(
              child: AppEmptyStateView(
                iconPath: iconPath,
                title: title,
                description: description,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared account summary and logout view used inside role shell Profile tabs.
class ShellProfileSummaryView extends StatelessWidget {
  const ShellProfileSummaryView({
    super.key,
    required this.avatarInitial,
    required this.displayName,
    this.email,
    required this.isLoggingOut,
    required this.onLogout,
  });

  final String avatarInitial;
  final String displayName;
  final String? email;
  final bool isLoggingOut;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.s12),
            AppBrandTopBar(avatarInitial: avatarInitial),
            const SizedBox(height: 24),
            Text(
              'Profile',
              style: AppTypography.title(color: AppColors.ink),
            ),
            const SizedBox(height: AppSpacing.s16),
            Container(
              padding: const EdgeInsets.all(AppSpacing.s16),
              decoration: BoxDecoration(
                color: AppColors.oat,
                borderRadius: AppRadii.radius20,
              ),
              child: Row(
                children: [
                  AccountAvatar(initial: avatarInitial),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: AppTypography.h3(color: AppColors.ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (email != null && email!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            email!,
                            style: AppTypography.small(color: AppColors.cocoa),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            AppSecondaryButton(
              label: 'Log out',
              isLoading: isLoggingOut,
              onPressed: onLogout,
            ),
            const SizedBox(height: AppSpacing.s24),
          ],
        ),
      ),
    );
  }
}
