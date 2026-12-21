/// JSON request body for `POST /auth/reset-password`.
class ResetPasswordRequestModel {
  const ResetPasswordRequestModel({
    required this.token,
    required this.newPassword,
  });

  final String token;
  final String newPassword;

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'newPassword': newPassword,
    };
  }
}
