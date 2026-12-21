/// JSON request body for `POST /auth/register` (`role = "user"` or `"admin"`).
class RegisterRequestModel {
  const RegisterRequestModel({
    required this.name,
    required this.email,
    required this.password,
    this.role = 'user',
    this.adminKey,
  });

  final String name;
  final String email;
  final String password;
  final String role;
  final String? adminKey;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      if (adminKey != null && adminKey!.isNotEmpty) 'adminKey': adminKey,
    };
  }
}
