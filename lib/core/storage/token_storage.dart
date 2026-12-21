import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Contract for persisting JWT tokens and lightweight session role metadata.
abstract class TokenStorage {
  String? get cachedAccessToken;
  String? get cachedRefreshToken;
  String? get cachedUserRole;

  Future<void> hydrate();
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<String?> getUserRole();
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    String? userRole,
  });
  Future<void> saveUserRole(String role);
  Future<void> clear();
}

/// Encrypted token storage backed by [FlutterSecureStorage] with in-memory cache.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(),
            );

  static const String _accessTokenKey = 'bazaarly_access_token';
  static const String _refreshTokenKey = 'bazaarly_refresh_token';
  static const String _userRoleKey = 'bazaarly_user_role';

  final FlutterSecureStorage _storage;

  String? _cachedAccessToken;
  String? _cachedRefreshToken;
  String? _cachedUserRole;

  @override
  String? get cachedAccessToken => _cachedAccessToken;

  @override
  String? get cachedRefreshToken => _cachedRefreshToken;

  @override
  String? get cachedUserRole => _cachedUserRole;

  @override
  Future<void> hydrate() async {
    _cachedAccessToken = await _storage.read(key: _accessTokenKey);
    _cachedRefreshToken = await _storage.read(key: _refreshTokenKey);
    _cachedUserRole = await _storage.read(key: _userRoleKey);
  }

  @override
  Future<String?> getAccessToken() async {
    _cachedAccessToken ??= await _storage.read(key: _accessTokenKey);
    return _cachedAccessToken;
  }

  @override
  Future<String?> getRefreshToken() async {
    _cachedRefreshToken ??= await _storage.read(key: _refreshTokenKey);
    return _cachedRefreshToken;
  }

  @override
  Future<String?> getUserRole() async {
    _cachedUserRole ??= await _storage.read(key: _userRoleKey);
    return _cachedUserRole;
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    String? userRole,
  }) async {
    _cachedAccessToken = accessToken;
    _cachedRefreshToken = refreshToken;
    await Future.wait([
      _storage.write(key: _accessTokenKey, value: accessToken),
      _storage.write(key: _refreshTokenKey, value: refreshToken),
      if (userRole != null) saveUserRole(userRole),
    ]);
  }

  @override
  Future<void> saveUserRole(String role) async {
    _cachedUserRole = role;
    await _storage.write(key: _userRoleKey, value: role);
  }

  @override
  Future<void> clear() async {
    _cachedAccessToken = null;
    _cachedRefreshToken = null;
    _cachedUserRole = null;
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _refreshTokenKey),
      _storage.delete(key: _userRoleKey),
    ]);
  }
}
