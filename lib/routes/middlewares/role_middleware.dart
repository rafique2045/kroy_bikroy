import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/storage/token_storage.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../app_routes.dart';
import '../role_resolver.dart';

/// Enforces role-based access control on Buyer and Seller route groups.
class RoleMiddleware extends GetMiddleware {
  RoleMiddleware({required this.allowedRoles});

  final Set<UserRole> allowedRoles;

  @override
  int? get priority => 2;

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<TokenStorage>()) {
      return const RouteSettings(name: AppRoutes.login);
    }

    final storage = Get.find<TokenStorage>();
    final token = storage.cachedAccessToken;
    if (token == null || token.isEmpty) {
      return const RouteSettings(name: AppRoutes.login);
    }

    final role = UserRole.fromString(storage.cachedUserRole);
    if (role == UserRole.unknown) {
      storage.clear();
      return const RouteSettings(name: AppRoutes.login);
    }

    if (!allowedRoles.contains(role)) {
      final homeRoute = RoleResolver.homeRouteFor(role) ?? AppRoutes.login;
      return RouteSettings(name: homeRoute);
    }

    return null;
  }
}
