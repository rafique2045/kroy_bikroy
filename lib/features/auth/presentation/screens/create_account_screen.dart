import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bars.dart';
import '../../domain/entities/user_entity.dart';
import '../controllers/register_controller.dart';
import '../widgets/auth_components.dart';
import '../widgets/auth_scaffold.dart';

/// Registration screen matching Figma `Create account` (`36:307`).
class CreateAccountScreen extends GetView<RegisterController> {
  const CreateAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = controller.isLoading.value;
      final formError = controller.formError.value;
      final nameServerError = controller.fieldErrors['name'];
      final emailServerError = controller.fieldErrors['email'];
      final passwordServerError = controller.fieldErrors['password'];
      final adminKeyServerError = controller.fieldErrors['adminKey'];
      final selectedRole = controller.selectedRole.value;
      final isSeller = selectedRole == UserRole.seller;

      return AuthScaffold(
        topBar: AppBackTopBar(
          backLabel: 'Log in',
          onBack: isLoading ? null : controller.goToLogin,
        ),
        body: Form(
          key: controller.formKey,
          autovalidateMode: controller.autovalidateMode.value,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthScreenHeading(
                title: 'Create an account',
                subtitle: 'Choose your account type to get started.',
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                'Account type',
                style: AppTypography.label(color: AppColors.ink),
              ),
              const SizedBox(height: AppSpacing.s8),
              Row(
                children: [
                  Expanded(
                    child: _RoleOptionCard(
                      key: const Key('role_option_buyer'),
                      title: 'Buyer',
                      subtitle: 'Browse & buy',
                      iconPath: AppAssets.iconShop,
                      selected: selectedRole == UserRole.buyer,
                      enabled: !isLoading,
                      onTap: () => controller.selectRole(UserRole.buyer),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: _RoleOptionCard(
                      key: const Key('role_option_seller'),
                      title: 'Seller',
                      subtitle: 'Manage store',
                      iconPath: AppAssets.iconGrid,
                      selected: selectedRole == UserRole.seller,
                      enabled: !isLoading,
                      onTap: () => controller.selectRole(UserRole.seller),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s16),
              AppTextField(
                label: 'Full name',
                hintText: 'Your name',
                controller: controller.nameController,
                errorText: nameServerError,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                enabled: !isLoading,
                validator: controller.validateName,
                onChanged: (_) => controller.onFieldChanged('name'),
              ),
              const SizedBox(height: AppSpacing.s12),
              AppTextField(
                label: 'Email address',
                hintText: 'you@example.com',
                controller: controller.emailController,
                errorText: emailServerError,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                enabled: !isLoading,
                validator: controller.validateEmail,
                onChanged: (_) => controller.onFieldChanged('email'),
              ),
              const SizedBox(height: AppSpacing.s12),
              AppTextField(
                label: 'Password',
                hintText: 'At least 6 characters',
                controller: controller.passwordController,
                errorText: passwordServerError,
                obscureText: true,
                showObscureToggle: true,
                textInputAction:
                    isSeller ? TextInputAction.next : TextInputAction.done,
                enabled: !isLoading,
                validator: controller.validatePassword,
                onChanged: (_) => controller.onFieldChanged('password'),
                onSubmitted: isSeller ? null : (_) => controller.submit(),
              ),
              if (isSeller) ...[
                const SizedBox(height: AppSpacing.s12),
                AppTextField(
                  key: const Key('admin_key_field'),
                  label: 'Admin registration key',
                  hintText: 'Enter admin registration key',
                  controller: controller.adminKeyController,
                  errorText: adminKeyServerError,
                  obscureText: true,
                  showObscureToggle: true,
                  textInputAction: TextInputAction.done,
                  enabled: !isLoading,
                  validator: controller.validateAdminKey,
                  onChanged: (_) => controller.onFieldChanged('adminKey'),
                  onSubmitted: (_) => controller.submit(),
                ),
              ],
              if (formError != null) ...[
                const SizedBox(height: AppSpacing.s16),
                AuthErrorBanner(message: formError),
              ],
            ],
          ),
        ),
        bottomActions: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppPrimaryButton(
              label: 'Create account',
              isLoading: isLoading,
              onPressed: controller.submit,
            ),
            const SizedBox(height: AppSpacing.s12),
            AuthTextLink(
              label: 'Already have an account? Log in',
              enabled: !isLoading,
              onTap: controller.goToLogin,
            ),
          ],
        ),
      );
    });
  }
}

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconPath,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String iconPath;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? AppColors.forest : AppColors.border;
    final backgroundColor = selected ? AppColors.oat : AppColors.paper;
    final iconColor = selected ? AppColors.forest : AppColors.cocoa;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: '$title account: $subtitle',
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.radius14,
          side: BorderSide(
            color: borderColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: AppRadii.radius14,
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s8,
            ),
            child: Row(
              children: [
                AppIcon(
                  iconPath,
                  size: 18,
                  color: iconColor,
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTypography.bodyStrong(color: AppColors.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        subtitle,
                        style: AppTypography.small(color: AppColors.cocoa),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const AppIcon(
                    AppAssets.iconCheck,
                    size: 16,
                    color: AppColors.forest,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
