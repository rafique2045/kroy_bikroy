/// Request payload for `PATCH /auth/me`.
class UpdateProfileRequestModel {
  const UpdateProfileRequestModel({required this.name});

  final String name;

  Map<String, dynamic> toJson() => {
        'name': name,
      };
}
