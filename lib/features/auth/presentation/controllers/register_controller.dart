import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../routes/app_routes.dart';
import '../../../../routes/role_resolver.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/register_usecase.dart';
import 'auth_form_controller.dart';

/// Manages form state, validation, and account registration on `Create account`.
class RegisterController extends AuthFormController {
  RegisterController({
    required RegisterUseCase registerUseCase,
    RouteNavigateCallback? onOffAllNamed,
    VoidCallback? onBackToLogin,
  })  : _registerUseCase = registerUseCase,
        _onOffAllNamed = onOffAllNamed,
        _onBackToLogin = onBackToLogin;

  final RegisterUseCase _registerUseCase;
  final RouteNavigateCallback? _onOffAllNamed;
  final VoidCallback? _onBackToLogin;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController adminKeyController = TextEditingController();

  final Rx<UserRole> selectedRole = UserRole.buyer.obs;

  void selectRole(UserRole role) {
    if (role == UserRole.unknown || selectedRole.value == role) {
      return;
    }
    selectedRole.value = role;
    formError.value = null;
    fieldErrors.clear();
    if (role == UserRole.buyer) {
      adminKeyController.clear();
    }
  }

  String? validateName(String? value) =>
      AppValidators.requiredField(value, label: 'Full name');

  String? validateEmail(String? value) => AppValidators.email(value);

  String? validatePassword(String? value) => AppValidators.password(value);

  String? validateAdminKey(String? value) {
    if (selectedRole.value != UserRole.seller) {
      return null;
    }
    return AppValidators.requiredField(
      value,
      label: 'Admin registration key',
    );
  }

  Future<bool> submit() async {
    if (isLoading.value || !validateAndPrepare()) {
      return false;
    }

    isLoading.value = true;
    final role = selectedRole.value;
    final result = await _registerUseCase(
      name: nameController.text,
      email: emailController.text,
      password: passwordController.text,
      role: role,
      adminKey: role == UserRole.seller ? adminKeyController.text : null,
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
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    adminKeyController.dispose();
    super.onClose();
  }
}
