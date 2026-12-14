import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../routes/app_routes.dart';
import '../../../../routes/role_resolver.dart';
import '../../domain/usecases/login_usecase.dart';
import 'auth_form_controller.dart';

/// Manages form state, validation, and authentication on the `Log in` screen.
class LoginController extends AuthFormController {
  LoginController({
    required LoginUseCase loginUseCase,
    RouteNavigateCallback? onOffAllNamed,
    RouteNavigateCallback? onToNamed,
  })  : _loginUseCase = loginUseCase,
        _onOffAllNamed = onOffAllNamed,
        _onToNamed = onToNamed;

  final LoginUseCase _loginUseCase;
  final RouteNavigateCallback? _onOffAllNamed;
  final RouteNavigateCallback? _onToNamed;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? validateEmail(String? value) => AppValidators.email(value);

  String? validatePassword(String? value) =>
      AppValidators.requiredField(value, label: 'Password');

  Future<bool> submit() async {
    if (isLoading.value || !validateAndPrepare()) {
      return false;
    }

    isLoading.value = true;
    final result = await _loginUseCase(
      email: emailController.text,
      password: passwordController.text,
    );
    isLoading.value = false;

    return result.fold(
      onFailure: (failure) {
        applyFailure(failure);
        return false;
      },
      onSuccess: (session) {
        final targetRoute = RoleResolver.homeRouteFor(session.user.role);
        if (targetRoute == null) {
          formError.value =
              'Account role is missing or unrecognized. Access denied.';
          return false;
        }
        final override = _onOffAllNamed;
        if (override != null) {
          override(targetRoute);
        } else {
          Get.offAllNamed<void>(targetRoute);
        }
        return true;
      },
    );
  }

  void goToForgotPassword() {
    final override = _onToNamed;
    if (override != null) {
      override(AppRoutes.forgotPassword);
      return;
    }
    Get.toNamed<void>(AppRoutes.forgotPassword);
  }

  void goToRegister() {
    final override = _onToNamed;
    if (override != null) {
      override(AppRoutes.register);
      return;
    }
    Get.toNamed<void>(AppRoutes.register);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
