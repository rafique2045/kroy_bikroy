import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/errors/failure.dart';
import '../../../../core/domain/result.dart';
import '../entities/auth_session.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Registers a new Buyer (`"user"`) or Seller/Admin (`"admin"`) account.
class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthSession>> call({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.buyer,
    String? adminKey,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    final trimmedKey = adminKey?.trim();

    if (role == UserRole.unknown) {
      return const Err(
        ValidationFailure(
          message: 'Select a valid account role.',
          fieldErrors: {'role': 'Select a valid account role.'},
        ),
      );
    }

    if (trimmedName.isEmpty) {
      return const Err(
        ValidationFailure(
          message: 'Full name is required.',
          fieldErrors: {'name': 'Full name is required.'},
        ),
      );
    }

    if (password.length < BusinessConstants.minPasswordLength) {
      return Err(
        ValidationFailure(
          message:
              'Password must be at least ${BusinessConstants.minPasswordLength} characters.',
          fieldErrors: {
            'password':
                'Use at least ${BusinessConstants.minPasswordLength} characters.',
          },
        ),
      );
    }

    if (role == UserRole.seller && (trimmedKey == null || trimmedKey.isEmpty)) {
      return const Err(
        ValidationFailure(
          message: 'Admin registration key is required for Seller accounts.',
          fieldErrors: {
            'adminKey': 'Admin registration key is required.',
          },
        ),
      );
    }

    return _repository.register(
      name: trimmedName,
      email: trimmedEmail,
      password: password,
      role: role,
      adminKey: role == UserRole.seller ? trimmedKey : null,
    );
  }
}
