import '../../../../core/domain/result.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

/// Authenticates an existing user or admin with email and password.
class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthSession>> call({
    required String email,
    required String password,
  }) {
    return _repository.login(
      email: email.trim(),
      password: password,
    );
  }
}
