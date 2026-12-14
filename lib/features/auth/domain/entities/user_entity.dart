import 'package:equatable/equatable.dart';

/// Centralized, type-safe account roles mapped strictly to backend `"role"` values.
enum UserRole {
  /// Standard marketplace customer account (`backend: "user"` -> Buyer Home).
  buyer('user'),

  /// Privileged dashboard / management account (`backend: "admin"` -> Seller Dashboard).
  seller('admin'),

  /// Missing, null, or unrecognized role; denied all privileged and home routes.
  unknown('');

  const UserRole(this.apiValue);

  final String apiValue;

  static UserRole fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'user':
        return UserRole.buyer;
      case 'admin':
        return UserRole.seller;
      default:
        return UserRole.unknown;
    }
  }
}

/// Pure domain representation of an authenticated or directory user.
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final DateTime createdAt;

  bool get isBuyer => role == UserRole.buyer;
  bool get isSeller => role == UserRole.seller;
  bool get hasValidRole => role != UserRole.unknown;

  /// Single uppercase initial displayed inside Figma `Account / Avatar`.
  String get initial {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) {
      return trimmed[0].toUpperCase();
    }
    final emailTrimmed = email.trim();
    if (emailTrimmed.isNotEmpty) {
      return emailTrimmed[0].toUpperCase();
    }
    return 'B';
  }

  @override
  List<Object?> get props => [id, name, email, role, createdAt];
}
