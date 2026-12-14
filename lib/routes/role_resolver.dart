import '../features/auth/domain/entities/user_entity.dart';
import 'app_routes.dart';

/// Centralized role-to-destination resolver for post-login, splash, and middleware guards.
class RoleResolver {
  RoleResolver._();

  /// Returns the home route for valid roles, or `null` for [UserRole.unknown].
  static String? homeRouteFor(UserRole role) {
    switch (role) {
      case UserRole.buyer:
        return AppRoutes.buyerHome;
      case UserRole.seller:
        return AppRoutes.buyerHome;
      case UserRole.unknown:
        return null;
    }
  }

  static String? homeRouteForRaw(String? rawRole) {
    return homeRouteFor(UserRole.fromString(rawRole));
  }
}
