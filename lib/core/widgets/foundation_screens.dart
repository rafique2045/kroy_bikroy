import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';
import '../widgets/app_top_bars.dart';
import '../widgets/brand_wordmark.dart';

/// Minimal foundation landing screen used before feature modules are implemented.
class FoundationSplashScreen extends StatelessWidget {
  const FoundationSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.s16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBrandTopBar(),
              const Spacer(),
              const BrandWordmark(),
              const SizedBox(height: AppSpacing.s16),
              Text(
                'Bazaarly',
                style: AppTypography.title(),
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                'Clean Architecture foundation initialized.',
                style: AppTypography.body(),
              ),
              const SizedBox(height: AppSpacing.s16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.s16),
                decoration: BoxDecoration(
                  color: AppColors.oat,
                  borderRadius: AppRadii.radius20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ENVIRONMENT',
                      style: AppTypography.label(color: AppColors.forest),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      AppConfig.environment.name.toUpperCase(),
                      style: AppTypography.bodyStrong(),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      AppConfig.baseUrl,
                      style: AppTypography.small(),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Placeholder view for registered routes prior to feature implementation.
class FoundationRoutePlaceholder extends StatelessWidget {
  const FoundationRoutePlaceholder({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.s16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBackTopBar(backLabel: 'Back'),
              const SizedBox(height: AppSpacing.s24),
              Text(title, style: AppTypography.title()),
              const SizedBox(height: AppSpacing.s8),
              Text(
                'Route registered in AppPages. Feature UI pending next phase.',
                style: AppTypography.body(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
