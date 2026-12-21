import '../../../../core/domain/result.dart';
import '../entities/auth_session.dart';
import '../entities/auth_tokens.dart';
import '../entities/user_entity.dart';

/// Domain contract for authentication, token lifecycle, and session bootstrap.
abstract class AuthRepository {
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  });

  Future<Result<AuthSession>> register({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.buyer,
    String? adminKey,
  });

  Future<Result<void>> forgotPassword({
    required String email,
  });

  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<Result<AuthTokens>> refreshToken({
    required String refreshToken,
  });

  Future<Result<UserEntity>> getCurrentUser();

  Future<Result<UserEntity>> updateProfileName({required String name});

  Future<Result<AuthTokens>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Result<void>> logout();

  Future<bool> hasStoredSession();

  Future<String?> getStoredRefreshToken();

  Future<UserEntity?> getCachedUser();
}
