import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bars.dart';
import '../controllers/login_controller.dart';
import '../widgets/auth_components.dart';
import '../widgets/auth_scaffold.dart';

/// Log in screen matching Figma `Log in` (`36:272`).
class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = controller.isLoading.value;
      final formError = controller.formError.value;
      final emailServerError = controller.fieldErrors['email'];
      final passwordServerError = controller.fieldErrors['password'];

      return AuthScaffold(
        topBar: const AppBrandTopBar(),
        body: Form(
          key: controller.formKey,
          autovalidateMode: controller.autovalidateMode.value,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthScreenHeading(
                title: 'Welcome back',
                subtitle: 'Log in to shop, sell and manage your orders.',
              ),
              const SizedBox(height: 36),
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
                hintText: 'Enter password',
                controller: controller.passwordController,
                errorText: passwordServerError,
                obscureText: true,
                showObscureToggle: true,
                textInputAction: TextInputAction.done,
                enabled: !isLoading,
                validator: controller.validatePassword,
                onChanged: (_) => controller.onFieldChanged('password'),
                onSubmitted: (_) => controller.submit(),
              ),
              const SizedBox(height: AppSpacing.s12),
              AuthTextLink(
                label: 'Forgot password?',
                enabled: !isLoading,
                onTap: controller.goToForgotPassword,
              ),
              if (formError != null) ...[
                const SizedBox(height: AppSpacing.s12),
                AuthErrorBanner(message: formError),
              ],
            ],
          ),
        ),
        bottomActions: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppPrimaryButton(
              label: 'Log in',
              isLoading: isLoading,
              onPressed: controller.submit,
            ),
            const SizedBox(height: AppSpacing.s12),
            AuthTextLink(
              label: 'New to Bazaarly? Create an account',
              enabled: !isLoading,
              onTap: controller.goToRegister,
            ),
          ],
        ),
      );
    });
  }
}
