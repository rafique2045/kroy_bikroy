import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/domain/errors/failure.dart';

/// Callback signature allowing controllers to delegate GetX navigation cleanly in tests.
typedef RouteNavigateCallback = void Function(
  String route, {
  Object? arguments,
});

/// Shared reactive validation and submission state helper for Auth form controllers.
abstract class AuthFormController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final Rx<AutovalidateMode> autovalidateMode = AutovalidateMode.disabled.obs;
  final RxBool isLoading = false.obs;
  final RxnString formError = RxnString();
  final RxMap<String, String> fieldErrors = <String, String>{}.obs;

  String? serverFieldError(String fieldName) => fieldErrors[fieldName];

  void onFieldChanged(String fieldName) {
    if (formError.value != null) {
      formError.value = null;
    }
    if (fieldErrors.containsKey(fieldName)) {
      fieldErrors.remove(fieldName);
    }
  }

  /// Validates the mounted [FormState]; returns `true` if valid or if tested headless.
  bool validateAndPrepare() {
    formError.value = null;
    fieldErrors.clear();
    autovalidateMode.value = AutovalidateMode.onUserInteraction;
    final state = formKey.currentState;
    if (state != null && !state.validate()) {
      return false;
    }
    return true;
  }

  void applyFailure(Failure failure) {
    formError.value = failure.message;
    if (failure is ValidationFailure && failure.fieldErrors.isNotEmpty) {
      fieldErrors.assignAll(Map<String, String>.of(failure.fieldErrors));
    }
  }
}
