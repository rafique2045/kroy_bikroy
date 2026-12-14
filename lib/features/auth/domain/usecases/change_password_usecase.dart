import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/errors/failure.dart';
import '../../../../core/domain/result.dart';
import '../entities/auth_tokens.dart';
import '../repositories/auth_repository.dart';

/// Changes the signed-in account password via `PATCH /auth/change-password`.
class ChangePasswordUseCase {
  const ChangePasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthTokens>> call({
    required String currentPassword,
    required String newPassword,
  }) async {
    final fieldErrors = <String, String>{};
    if (currentPassword.isEmpty) {
      fieldErrors['currentPassword'] = 'Current password is required.';
    }
    if (newPassword.length < BusinessConstants.minPasswordLength) {
      fieldErrors['newPassword'] =
          'Use at least ${BusinessConstants.minPasswordLength} characters.';
    }
    if (fieldErrors.isNotEmpty) {
      return Err(
        ValidationFailure(
          message: fieldErrors.values.first,
          fieldErrors: fieldErrors,
        ),
      );
    }
    return _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }
}
