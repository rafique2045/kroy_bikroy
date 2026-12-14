import 'package:equatable/equatable.dart';

/// Access and refresh JWT token pair issued by the Bazaarly API.
class AuthTokens extends Equatable {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
  });

  final String accessToken;
  final String refreshToken;

  @override
  List<Object?> get props => [accessToken, refreshToken];
}
