import '../../../../core/domain/result.dart';
import '../repositories/auth_repository.dart';

/// Revokes server sessions and clears local encrypted token storage.
class LogoutUseCase {
  const LogoutUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call() {
    return _repository.logout();
  }
}
