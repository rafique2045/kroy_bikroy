import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/storage/token_storage.dart';
import '../app_routes.dart';

/// Redirects unauthenticated navigation attempts to [AppRoutes.login].
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<TokenStorage>()) {
      return const RouteSettings(name: AppRoutes.login);
    }
    final token = Get.find<TokenStorage>().cachedAccessToken;
    if (token == null || token.isEmpty) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}
