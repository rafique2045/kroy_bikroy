import '../../../../core/domain/result.dart';
import '../repositories/auth_repository.dart';

/// Requests a 15-minute password reset link for the provided email address.
class ForgotPasswordUseCase {
  const ForgotPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call({required String email}) {
    return _repository.forgotPassword(email: email.trim());
  }
}
