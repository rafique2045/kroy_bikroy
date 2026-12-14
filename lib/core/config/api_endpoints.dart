/// Typed endpoint paths matching the documented Bazaarly Postman collection.
class ApiEndpoints {
  ApiEndpoints._();

  // Auth & Account
  static const String authRegister = '/auth/register';
  static const String authLogin = '/auth/login';
  static const String authRefreshToken = '/auth/refresh-token';
  static const String authForgotPassword = '/auth/forgot-password';
  static const String authResetPassword = '/auth/reset-password';
  static const String authMe = '/auth/me';
  static const String authChangePassword = '/auth/change-password';
  static const String authLogout = '/auth/logout';

  // Shop & Products
  static const String productsShop = '/products/shop';
  static const String products = '/products';
  static String productById(String id) => '/products/$id';

  // Orders & Payments
  static const String orders = '/orders';
  static String orderById(String id) => '/orders/$id';
  static const String paymentsWebhook = '/payments/webhook';

  // Admin Users
  static const String users = '/users';
  static String userById(String id) => '/users/$id';
  static String userRole(String id) => '/users/$id/role';

  /// Public endpoints that do not require an Authorization header.
  static const Set<String> publicPaths = {
    authRegister,
    authLogin,
    authRefreshToken,
    authForgotPassword,
    authResetPassword,
    productsShop,
    paymentsWebhook,
  };
}
