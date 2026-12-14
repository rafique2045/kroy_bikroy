import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/errors/failure.dart';
import '../../../../core/domain/result.dart';
import '../repositories/auth_repository.dart';

/// Consumes a password reset token and sets a new account password.
class ResetPasswordUseCase {
  const ResetPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call({
    required String token,
    required String newPassword,
  }) async {
    final trimmedToken = token.trim();
    if (trimmedToken.isEmpty) {
      return const Err(
        ValidationFailure(
          message: 'Reset token is required.',
          fieldErrors: {'token': 'Reset token is required.'},
        ),
      );
    }
    if (newPassword.length < BusinessConstants.minPasswordLength) {
      return Err(
        ValidationFailure(
          message:
              'Password must be at least ${BusinessConstants.minPasswordLength} characters.',
          fieldErrors: {
            'newPassword':
                'Use at least ${BusinessConstants.minPasswordLength} characters.',
          },
        ),
      );
    }

    return _repository.resetPassword(
      token: trimmedToken,
      newPassword: newPassword,
    );
  }
}
