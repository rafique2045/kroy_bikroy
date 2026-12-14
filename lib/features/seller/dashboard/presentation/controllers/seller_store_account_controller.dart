import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/domain/errors/failure.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../auth/domain/entities/user_entity.dart';
import '../../../../auth/domain/repositories/auth_repository.dart';
import '../../../../auth/domain/usecases/change_password_usecase.dart';
import '../../../../auth/domain/usecases/update_profile_name_usecase.dart';

typedef SellerAccountBackCallback = void Function({dynamic result});

/// Manages Seller Store / Account profile editing (`PATCH /auth/me`) and password rotation (`PATCH /auth/change-password`).
class SellerStoreAccountController extends GetxController {
  SellerStoreAccountController({
    required AuthRepository authRepository,
    required UpdateProfileNameUseCase updateProfileNameUseCase,
    required ChangePasswordUseCase changePasswordUseCase,
    SellerAccountBackCallback? onBack,
  })  : _authRepository = authRepository,
        _updateProfileNameUseCase = updateProfileNameUseCase,
        _changePasswordUseCase = changePasswordUseCase,
        _onBack = onBack;

  final AuthRepository _authRepository;
  final UpdateProfileNameUseCase _updateProfileNameUseCase;
  final ChangePasswordUseCase _changePasswordUseCase;
  final SellerAccountBackCallback? _onBack;

  final GlobalKey<FormState> nameFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> passwordFormKey = GlobalKey<FormState>();

  final TextEditingController storeNameController = TextEditingController();
  final TextEditingController currentPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();

  final Rx<AutovalidateMode> autovalidateMode = AutovalidateMode.disabled.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString formError = RxnString();
  final RxnString successMessage = RxnString();
  final RxMap<String, String> fieldErrors = <String, String>{}.obs;
  final Rxn<UserEntity> currentUser = Rxn<UserEntity>();

  @override
  void onInit() {
    super.onInit();
    _loadCurrentName();
  }

  Future<void> _loadCurrentName() async {
    final arg = Get.arguments;
    if (arg is UserEntity) {
      currentUser.value = arg;
      storeNameController.text = arg.name;
      return;
    }

    final cached = await _authRepository.getCachedUser();
    if (cached != null) {
      currentUser.value = cached;
      storeNameController.text = cached.name;
      return;
    }

    final res = await _authRepository.getCurrentUser();
    res.fold(
      onFailure: (_) {},
      onSuccess: (user) {
        currentUser.value = user;
        storeNameController.text = user.name;
      },
    );
  }

  void onFieldChanged(String fieldName) {
    if (formError.value != null) formError.value = null;
    if (successMessage.value != null) successMessage.value = null;
    if (fieldErrors.containsKey(fieldName)) {
      fieldErrors.remove(fieldName);
    }
  }

  String? validateStoreName(String? value) =>
      AppValidators.requiredField(value, label: 'Store or account name');

  String? validateCurrentPassword(String? value) =>
      AppValidators.requiredField(value, label: 'Current password');

  String? validateNewPassword(String? value) => AppValidators.password(value);

  Future<bool> saveStoreName() async {
    if (isSubmitting.value) return false;
    formError.value = null;
    successMessage.value = null;
    fieldErrors.clear();
    autovalidateMode.value = AutovalidateMode.onUserInteraction;

    final state = nameFormKey.currentState;
    if (state != null && !state.validate()) {
      return false;
    }

    isSubmitting.value = true;
    final result = await _updateProfileNameUseCase(name: storeNameController.text);
    isSubmitting.value = false;

    return result.fold(
      onFailure: (failure) {
        _applyFailure(failure);
        return false;
      },
      onSuccess: (updatedUser) {
        currentUser.value = updatedUser;
        _goBack(result: updatedUser);
        return true;
      },
    );
  }

  Future<bool> savePassword() async {
    if (isSubmitting.value) return false;
    formError.value = null;
    successMessage.value = null;
    fieldErrors.clear();
    autovalidateMode.value = AutovalidateMode.onUserInteraction;

    final state = passwordFormKey.currentState;
    if (state != null && !state.validate()) {
      return false;
    }

    isSubmitting.value = true;
    final result = await _changePasswordUseCase(
      currentPassword: currentPasswordController.text,
      newPassword: newPasswordController.text,
    );
    isSubmitting.value = false;

    return result.fold(
      onFailure: (failure) {
        _applyFailure(failure);
        return false;
      },
      onSuccess: (_) {
        _goBack(result: true);
        return true;
      },
    );
  }

  void goBack() => _goBack();

  void _applyFailure(Failure failure) {
    formError.value = failure.message;
    if (failure is ValidationFailure && failure.fieldErrors.isNotEmpty) {
      fieldErrors.assignAll(Map<String, String>.of(failure.fieldErrors));
    }
  }

  void _goBack({dynamic result}) {
    final override = _onBack;
    if (override != null) {
      override(result: result);
      return;
    }
    Get.back<dynamic>(result: result);
  }

  @override
  void onClose() {
    storeNameController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    super.onClose();
  }
}
