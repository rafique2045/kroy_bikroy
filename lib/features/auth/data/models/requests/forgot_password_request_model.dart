/// JSON request body for `POST /auth/forgot-password`.
class ForgotPasswordRequestModel {
  const ForgotPasswordRequestModel({
    required this.email,
  });

  final String email;

  Map<String, dynamic> toJson() {
    return {
      'email': email,
    };
  }
}
