import 'package:multivendor_ecom/core/storage/token_storage.dart';
import 'package:multivendor_ecom/features/auth/data/models/auth_session_model.dart';
import 'package:multivendor_ecom/features/auth/data/models/user_model.dart';
import 'package:multivendor_ecom/features/auth/domain/entities/auth_session.dart';
import 'package:multivendor_ecom/features/auth/domain/entities/auth_tokens.dart';
import 'package:multivendor_ecom/features/auth/domain/entities/user_entity.dart';

class TestInMemoryTokenStorage implements TokenStorage {
  TestInMemoryTokenStorage({
    String? accessToken,
    String? refreshToken,
    String? userRole,
  })  : _access = accessToken,
        _refresh = refreshToken,
        _role = userRole;

  String? _access;
  String? _refresh;
  String? _role;
  int clearCalls = 0;

  @override
  String? get cachedAccessToken => _access;

  @override
  String? get cachedRefreshToken => _refresh;

  @override
  String? get cachedUserRole => _role;

  @override
  Future<void> clear() async {
    clearCalls++;
    _access = null;
    _refresh = null;
    _role = null;
  }

  @override
  Future<String?> getAccessToken() async => _access;

  @override
  Future<String?> getRefreshToken() async => _refresh;

  @override
  Future<String?> getUserRole() async => _role;

  @override
  Future<void> hydrate() async {}

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    String? userRole,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
    if (userRole != null) _role = userRole;
  }

  @override
  Future<void> saveUserRole(String role) async {
    _role = role;
  }
}

Map<String, dynamic> sampleUserJson({
  String id = '6650f0c2a1b2c3d4e5f60703',
  String name = 'Carol Both',
  String email = 'carol@marketplace.demo',
  String role = 'user',
}) {
  return {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'createdAt': '2026-11-05T09:21:14.657Z',
  };
}

Map<String, dynamic> sampleLoginEnvelope({
  String role = 'user',
  String accessToken = 'access-jwt-123',
  String refreshToken = 'refresh-jwt-123',
}) {
  return {
    'success': true,
    'statusCode': 200,
    'message': 'Logged in successfully',
    'data': {
      'user': sampleUserJson(role: role),
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    },
  };
}

AuthSession sampleSession({UserRole role = UserRole.buyer}) {
  return AuthSession(
    user: UserModel.fromJson(sampleUserJson(role: role.apiValue)).toEntity(),
    tokens: const AuthTokens(
      accessToken: 'access-jwt-123',
      refreshToken: 'refresh-jwt-123',
    ),
  );
}

AuthSessionModel sampleSessionModel({UserRole role = UserRole.buyer}) {
  return AuthSessionModel(
    user: UserModel.fromJson(sampleUserJson(role: role.apiValue)),
    accessToken: 'access-jwt-123',
    refreshToken: 'refresh-jwt-123',
  );
}
