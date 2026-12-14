/// Centralized GetX named route constants for Bazaarly.
class AppRoutes {
  AppRoutes._();

  // Bootstrap & Auth
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String checkInbox = '/check-inbox';

  // Buyer App (`/buyer/*`)
  static const String buyerHome = '/buyer/home';
  static const String buyerShopSearch = '/buyer/shop/search';
  static const String buyerShopSort = '/buyer/shop/sort';
  static const String buyerProductDetail = '/buyer/shop/product';
  static const String buyerCheckout = '/buyer/checkout';
  static const String buyerPaymentOutcome = '/buyer/payment-outcome';
  static const String buyerOrderDetail = '/buyer/orders/detail';
  static const String buyerEditName = '/buyer/profile/edit-name';
  static const String buyerChangePassword = '/buyer/profile/change-password';

  // Seller / Admin App (`/seller/*`)
  static const String sellerDashboard = '/seller/dashboard';
  static const String sellerUserDetail = '/seller/user-detail';
  static const String sellerChangeRole = '/seller/change-role';
  static const String sellerConfirmRole = '/seller/confirm-role';
  static const String sellerDeleteConfirm = '/seller/delete-confirm';
  static const String sellerEditName = '/seller/profile/edit-name';
  static const String sellerChangePassword = '/seller/profile/change-password';
  static const String sellerProductsCreate = '/seller/sellerProductsCreate';
  static const String sellerProductsEdit = '/seller/sellerProductsEdit';
  static const String sellerProductsDelete = '/seller/sellerProductsDelete';
  static const String orders = '/seller/orders';
  static const String sell = '/seller/orders';



}
