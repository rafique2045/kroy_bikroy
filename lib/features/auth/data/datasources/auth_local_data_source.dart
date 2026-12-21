import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user_entity.dart';
import '../models/auth_session_model.dart';
import '../models/auth_tokens_model.dart';
import '../models/user_model.dart';

/// Contract for local persistence of session tokens and current user profile cache.
abstract class AuthLocalDataSource {
  Future<void> saveSession(AuthSessionModel session);
  Future<void> saveTokens(AuthTokensModel tokens);
  Future<void> saveUser(UserModel user);
  Future<bool> hasStoredSession();
  Future<String?> getRefreshToken();
  UserEntity? getCachedUser();
  Future<void> clearSession();
}

/// Implementation backed by [TokenStorage] with in-memory user cache.
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._tokenStorage);

  final TokenStorage _tokenStorage;
  UserEntity? _cachedUser;

  @override
  Future<void> saveSession(AuthSessionModel session) async {
    _cachedUser = session.user.toEntity();
    await _tokenStorage.saveTokens(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      userRole: session.user.role.apiValue,
    );
  }

  @override
  Future<void> saveTokens(AuthTokensModel tokens) {
    return _tokenStorage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
      userRole: _cachedUser?.role.apiValue ?? _tokenStorage.cachedUserRole,
    );
  }

  @override
  Future<void> saveUser(UserModel user) async {
    _cachedUser = user.toEntity();
    await _tokenStorage.saveUserRole(user.role.apiValue);
  }

  @override
  Future<bool> hasStoredSession() async {
    final accessToken = await _tokenStorage.getAccessToken();
    final refreshToken = await _tokenStorage.getRefreshToken();
    return (accessToken != null && accessToken.isNotEmpty) ||
        (refreshToken != null && refreshToken.isNotEmpty);
  }

  @override
  Future<String?> getRefreshToken() {
    return _tokenStorage.getRefreshToken();
  }

  @override
  UserEntity? getCachedUser() => _cachedUser;

  @override
  Future<void> clearSession() async {
    _cachedUser = null;
    await _tokenStorage.clear();
  }
}
