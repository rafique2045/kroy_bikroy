import '../../../../core/domain/errors/failure.dart';
import '../../../../core/domain/result.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Resolves initial authentication state by validating stored credentials against `/auth/me`.
class BootstrapSessionUseCase {
  const BootstrapSessionUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UserEntity?>> call() async {
    final hasSession = await _repository.hasStoredSession();
    if (!hasSession) {
      return const Success<UserEntity?>(null);
    }

    final result = await _repository.getCurrentUser();
    return switch (result) {
      Success<UserEntity>(:final data) => Success<UserEntity?>(data),
      Err<UserEntity>(:final failure) => switch (failure) {
          UnauthorizedFailure() => const Success<UserEntity?>(null),
          _ => Err<UserEntity?>(failure),
        },
    };
  }
}
