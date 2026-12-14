import 'package:equatable/equatable.dart';

import 'auth_tokens.dart';
import 'user_entity.dart';

/// Combined authenticated user profile and JWT token pair.
class AuthSession extends Equatable {
  const AuthSession({
    required this.user,
    required this.tokens,
  });

  final UserEntity user;
  final AuthTokens tokens;

  @override
  List<Object?> get props => [user, tokens];
}
