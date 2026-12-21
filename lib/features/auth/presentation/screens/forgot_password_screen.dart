import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bars.dart';
import '../controllers/forgot_password_controller.dart';
import '../widgets/auth_components.dart';
import '../widgets/auth_scaffold.dart';

/// Password reset request screen matching Figma `Forgot password` (`36:344`).
class ForgotPasswordScreen extends GetView<ForgotPasswordController> {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = controller.isLoading.value;
      final formError = controller.formError.value;
      final emailServerError = controller.fieldErrors['email'];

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
                title: 'Reset your password',
                subtitle: 'Enter your email and we’ll send you a reset link.',
              ),
              const SizedBox(height: 36),
              AppTextField(
                label: 'Email address',
                hintText: 'you@example.com',
                controller: controller.emailController,
                errorText: emailServerError,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                enabled: !isLoading,
                validator: controller.validateEmail,
                onChanged: (_) => controller.onFieldChanged('email'),
                onSubmitted: (_) => controller.submit(),
              ),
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
              label: 'Send reset link',
              isLoading: isLoading,
              onPressed: controller.submit,
            ),
            // Keeps primary CTA aligned at the same baseline as sibling Auth screens.
            const SizedBox(height: 56),
          ],
        ),
      );
    });
  }
}
