import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

enum _ButtonVariant { primary, secondary, danger }

class _BasePillButton extends StatelessWidget {
  const _BasePillButton({
    required this.label,
    required this.variant,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
  });

  final String label;
  final _ButtonVariant variant;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final enabled = !isDisabled && !isLoading && onPressed != null;

    final (Color bg, Color fg, BorderSide? border) = switch (variant) {
      _ButtonVariant.primary => (AppColors.forest, AppColors.paper, null),
      _ButtonVariant.secondary => (
          AppColors.paper,
          AppColors.forest,
          const BorderSide(color: AppColors.border, width: 1),
        ),
      _ButtonVariant.danger => (AppColors.terra, AppColors.paper, null),
    };

    return Opacity(
      opacity: isDisabled ? 0.42 : 1.0,
      child: SizedBox(
        width: width ?? double.infinity,
        height: AppSpacing.buttonHeight,
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.radiusPill,
            side: border ?? BorderSide.none,
          ),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: AppRadii.radiusPill,
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(fg),
                      ),
                    )
                  : Text(
                      label,
                      style: AppTypography.button(color: fg),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Forest primary pill CTA button (`33:122`).
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return _BasePillButton(
      label: label,
      variant: _ButtonVariant.primary,
      onPressed: onPressed,
      isLoading: isLoading,
      isDisabled: isDisabled,
      width: width,
    );
  }
}

/// Bordered Paper secondary pill button (`33:124`).
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return _BasePillButton(
      label: label,
      variant: _ButtonVariant.secondary,
      onPressed: onPressed,
      isLoading: isLoading,
      isDisabled: isDisabled,
      width: width,
    );
  }
}

/// Terracotta danger pill button (`33:126`).
class AppDangerButton extends StatelessWidget {
  const AppDangerButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return _BasePillButton(
      label: label,
      variant: _ButtonVariant.danger,
      onPressed: onPressed,
      isLoading: isLoading,
      isDisabled: isDisabled,
      width: width,
    );
  }
}
