import '../../../../core/domain/errors/failure.dart';
import '../../../../core/domain/result.dart';
import '../entities/auth_tokens.dart';
import '../repositories/auth_repository.dart';

/// Exchanges the stored refresh token for a rotated access/refresh token pair.
class RefreshTokenUseCase {
  const RefreshTokenUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthTokens>> call({String? refreshToken}) async {
    final token = refreshToken ?? await _repository.getStoredRefreshToken();
    if (token == null || token.isEmpty) {
      return const Err(UnauthorizedFailure());
    }
    return _repository.refreshToken(refreshToken: token);
  }
}
