import '../../../../core/domain/errors/failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/exceptions/dio_error_mapper.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_tokens.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/requests/change_password_request_model.dart';
import '../models/requests/forgot_password_request_model.dart';
import '../models/requests/login_request_model.dart';
import '../models/requests/refresh_token_request_model.dart';
import '../models/requests/register_request_model.dart';
import '../models/requests/reset_password_request_model.dart';
import '../models/requests/update_profile_request_model.dart';

/// Concrete [AuthRepository] coordinating remote API requests and secure token persistence.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    return _guard(() async {
      final session = await _remoteDataSource.login(
        LoginRequestModel(email: email, password: password),
      );
      final entity = session.toEntity();
      if (!entity.user.hasValidRole) {
        await _localDataSource.clearSession();
        throw const ForbiddenFailure(
          message: 'Account role is missing or unrecognized. Access denied.',
          errorCode: 'INVALID_ROLE',
        );
      }
      await _localDataSource.saveSession(session);
      return entity;
    });
  }

  @override
  Future<Result<AuthSession>> register({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.buyer,
    String? adminKey,
  }) async {
    return _guard(() async {
      if (role == UserRole.unknown) {
        throw const ForbiddenFailure(
          message: 'Account role is missing or unrecognized. Access denied.',
          errorCode: 'INVALID_ROLE',
        );
      }
      final session = await _remoteDataSource.register(
        RegisterRequestModel(
          name: name,
          email: email,
          password: password,
          role: role.apiValue,
          adminKey: adminKey,
        ),
      );
      final entity = session.toEntity();
      if (!entity.user.hasValidRole) {
        await _localDataSource.clearSession();
        throw const ForbiddenFailure(
          message: 'Account role is missing or unrecognized. Access denied.',
          errorCode: 'INVALID_ROLE',
        );
      }
      await _localDataSource.saveSession(session);
      return entity;
    });
  }

  @override
  Future<Result<void>> forgotPassword({required String email}) {
    return _guard(() {
      return _remoteDataSource.forgotPassword(
        ForgotPasswordRequestModel(email: email),
      );
    });
  }

  @override
  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
  }) {
    return _guard(() {
      return _remoteDataSource.resetPassword(
        ResetPasswordRequestModel(token: token, newPassword: newPassword),
      );
    });
  }

  @override
  Future<Result<AuthTokens>> refreshToken({
    required String refreshToken,
  }) {
    return _guard(() async {
      final tokens = await _remoteDataSource.refreshToken(
        RefreshTokenRequestModel(refreshToken: refreshToken),
      );
      await _localDataSource.saveTokens(tokens);
      return tokens.toEntity();
    });
  }

  @override
  Future<Result<UserEntity>> getCurrentUser() async {
    try {
      final user = await _remoteDataSource.getCurrentUser();
      final entity = user.toEntity();
      if (!entity.hasValidRole) {
        await _localDataSource.clearSession();
        return const Err(
          ForbiddenFailure(
            message: 'Account role is missing or unrecognized. Access denied.',
            errorCode: 'INVALID_ROLE',
          ),
        );
      }
      await _localDataSource.saveUser(user);
      return Success(entity);
    } catch (error) {
      final failure = DioErrorMapper.map(error);
      if (failure is UnauthorizedFailure) {
        await _localDataSource.clearSession();
      }
      return Err(failure);
    }
  }

  @override
  Future<Result<UserEntity>> updateProfileName({required String name}) {
    return _guard(() async {
      final user = await _remoteDataSource.updateProfileName(
        UpdateProfileRequestModel(name: name),
      );
      final entity = user.toEntity();
      if (!entity.hasValidRole) {
        await _localDataSource.clearSession();
        throw const ForbiddenFailure(
          message: 'Account role is missing or unrecognized. Access denied.',
          errorCode: 'INVALID_ROLE',
        );
      }
      await _localDataSource.saveUser(user);
      return entity;
    });
  }

  @override
  Future<Result<AuthTokens>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _guard(() async {
      final tokens = await _remoteDataSource.changePassword(
        ChangePasswordRequestModel(
          currentPassword: currentPassword,
          newPassword: newPassword,
        ),
      );
      await _localDataSource.saveTokens(tokens);
      return tokens.toEntity();
    });
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _remoteDataSource.logout();
      return const Success<void>(null);
    } catch (error) {
      final failure = DioErrorMapper.map(error);
      if (failure is UnauthorizedFailure) {
        return const Success<void>(null);
      }
      return Err(failure);
    } finally {
      await _localDataSource.clearSession();
    }
  }

  @override
  Future<bool> hasStoredSession() => _localDataSource.hasStoredSession();

  @override
  Future<String?> getStoredRefreshToken() => _localDataSource.getRefreshToken();

  @override
  Future<UserEntity?> getCachedUser() async => _localDataSource.getCachedUser();

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      final data = await action();
      return Success(data);
    } catch (error) {
      return Err(DioErrorMapper.map(error));
    }
  }
}
