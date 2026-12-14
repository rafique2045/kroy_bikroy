import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../routes/app_routes.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import 'auth_form_controller.dart';

/// Manages password reset request state on `Forgot password`.
class ForgotPasswordController extends AuthFormController {
  ForgotPasswordController({
    required ForgotPasswordUseCase forgotPasswordUseCase,
    RouteNavigateCallback? onToNamed,
    VoidCallback? onBackToLogin,
  })  : _forgotPasswordUseCase = forgotPasswordUseCase,
        _onToNamed = onToNamed,
        _onBackToLogin = onBackToLogin;

  final ForgotPasswordUseCase _forgotPasswordUseCase;
  final RouteNavigateCallback? _onToNamed;
  final VoidCallback? _onBackToLogin;

  final TextEditingController emailController = TextEditingController();

  String? validateEmail(String? value) => AppValidators.email(value);

  Future<bool> submit() async {
    if (isLoading.value || !validateAndPrepare()) {
      return false;
    }

    isLoading.value = true;
    final submittedEmail = emailController.text.trim();
    final result = await _forgotPasswordUseCase(email: submittedEmail);
    isLoading.value = false;

    return result.fold(
      onFailure: (failure) {
        applyFailure(failure);
        return false;
      },
      onSuccess: (_) {
        final override = _onToNamed;
        if (override != null) {
          override(AppRoutes.checkInbox, arguments: submittedEmail);
        } else {
          Get.toNamed<void>(AppRoutes.checkInbox, arguments: submittedEmail);
        }
        return true;
      },
    );
  }

  void goToLogin() {
    final override = _onBackToLogin;
    if (override != null) {
      override();
      return;
    }
    if (Get.previousRoute.isNotEmpty) {
      Get.back<void>();
    } else {
      Get.offAllNamed<void>(AppRoutes.login);
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
