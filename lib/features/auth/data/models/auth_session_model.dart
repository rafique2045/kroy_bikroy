import '../../domain/entities/auth_session.dart';
import 'auth_tokens_model.dart';
import 'user_model.dart';

/// Data model for `data: { user, accessToken, refreshToken }` auth responses.
class AuthSessionModel {
  const AuthSessionModel({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  final UserModel user;
  final String accessToken;
  final String refreshToken;

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    if (rawUser is! Map<String, dynamic>) {
      throw const FormatException('Missing user object in auth response');
    }
    final accessToken = json['accessToken'] as String? ?? '';
    if (accessToken.trim().isEmpty) {
      throw const FormatException('Missing access token in auth response');
    }
    return AuthSessionModel(
      user: UserModel.fromJson(rawUser),
      accessToken: accessToken,
      refreshToken: json['refreshToken'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }

  AuthSession toEntity() {
    return AuthSession(
      user: user.toEntity(),
      tokens: AuthTokensModel(
        accessToken: accessToken,
        refreshToken: refreshToken,
      ).toEntity(),
    );
  }
}
