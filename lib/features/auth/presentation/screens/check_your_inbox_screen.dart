import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_top_bars.dart';
import '../../../../routes/app_routes.dart';
import '../widgets/auth_components.dart';
import '../widgets/auth_scaffold.dart';

/// Password reset confirmation screen matching Figma `Check your inbox` (`36:370`).
class CheckYourInboxScreen extends StatelessWidget {
  const CheckYourInboxScreen({super.key});

  void _backToLogin() {
    Get.offAllNamed<void>(AppRoutes.login);
  }

  void _tryAnotherEmail() {
    if (Get.previousRoute == AppRoutes.forgotPassword) {
      Get.back<void>();
    } else {
      Get.offNamed<void>(AppRoutes.forgotPassword);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      topBar: AppBackTopBar(
        backLabel: 'Log in',
        onBack: _backToLogin,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: const BoxDecoration(
              color: AppColors.sand,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const AppIcon(
              AppAssets.iconMail,
              size: 26,
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          const AuthScreenHeading(
            title: 'Check your inbox',
            subtitle:
                'If you have an account with that email, a reset link is on its way. The link expires in 15 minutes.',
            spacing: AppSpacing.s16,
          ),
        ],
      ),
      bottomActions: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppPrimaryButton(
            label: 'Back to log in',
            onPressed: _backToLogin,
          ),
          const SizedBox(height: AppSpacing.s12),
          AuthTextLink(
            label: 'Try another email',
            onTap: _tryAnotherEmail,
          ),
        ],
      ),
    );
  }
}
