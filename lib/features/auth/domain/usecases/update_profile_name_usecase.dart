import '../../../../core/domain/errors/failure.dart';
import '../../../../core/domain/result.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Updates the signed-in user/store display name via `PATCH /auth/me`.
class UpdateProfileNameUseCase {
  const UpdateProfileNameUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UserEntity>> call({required String name}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return const Err(
        ValidationFailure(
          message: 'Store or account name is required.',
          fieldErrors: {'name': 'Store or account name is required.'},
        ),
      );
    }
    return _repository.updateProfileName(name: trimmed);
  }
}
