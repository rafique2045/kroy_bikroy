/// JSON request body for `POST /auth/refresh-token`.
class RefreshTokenRequestModel {
  const RefreshTokenRequestModel({
    required this.refreshToken,
  });

  final String refreshToken;

  Map<String, dynamic> toJson() {
    return {
      'refreshToken': refreshToken,
    };
  }
}
