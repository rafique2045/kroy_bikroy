import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';
import 'app_icon.dart';

/// Descriptor for a single bottom navigation tab item.
class ShellNavItemData {
  const ShellNavItemData({
    required this.label,
    required this.iconPath,
  });

  final String label;
  final String iconPath;
}

/// Shared bottom navigation bar matching Figma `34:64` (4 tabs) and `36:969` (3 tabs).
class ShellBottomNavBar extends StatelessWidget {
  const ShellBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<ShellNavItemData> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.paper,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.s8,
            AppSpacing.screenHorizontal,
            AppSpacing.s8,
          ),
          child: SizedBox(
            height: AppSpacing.bottomNavHeight,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _ShellBottomNavButton(
                      item: items[i],
                      isSelected: i == currentIndex,
                      onTap: () => onTap(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShellBottomNavButton extends StatelessWidget {
  const _ShellBottomNavButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final ShellNavItemData item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fgColor = isSelected ? AppColors.forest : AppColors.cocoa;

    return Material(
      color: isSelected ? AppColors.oat : Colors.transparent,
      borderRadius: AppRadii.radius12,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.radius12,
        child: SizedBox(
          height: AppSpacing.bottomNavHeight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(
                item.iconPath,
                size: 21,
                color: fgColor,
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                item.label,
                style: AppTypography.label(color: fgColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
