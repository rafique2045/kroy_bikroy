import 'package:get/get.dart';

import '../core/widgets/foundation_screens.dart';
import '../features/auth/domain/entities/user_entity.dart';
import '../features/auth/presentation/bindings/auth_binding.dart';
import '../features/auth/presentation/bindings/splash_binding.dart';
import '../features/auth/presentation/screens/check_your_inbox_screen.dart';
import '../features/auth/presentation/screens/create_account_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/buyer/home/presentation/bindings/buyer_home_binding.dart';
import '../features/buyer/home/presentation/screens/buyer_home_screen.dart';
import '../features/buyer/product_detail/presentation/bindings/product_detail_binding.dart';
import '../features/buyer/product_detail/presentation/screens/product_detail_screen.dart';
import '../features/buyer/search/presentation/bindings/shop_search_binding.dart';
import '../features/buyer/search/presentation/screens/shop_search_screen.dart';
import '../features/profile/presentation/bindings/profile_account_binding.dart';
import '../features/profile/presentation/screens/buyer_profile_screens.dart';
import '../features/seller/dashboard/presentation/bindings/seller_account_binding.dart';
import '../features/seller/dashboard/presentation/bindings/seller_dashboard_binding.dart';
import '../features/seller/dashboard/presentation/screens/seller_change_password_screen.dart';
import '../features/seller/dashboard/presentation/screens/seller_dashboard_screen.dart';
import '../features/seller/dashboard/presentation/screens/seller_edit_store_screen.dart';
import '../features/seller/products/presentation/bindings/seller_product_form_binding.dart';
import '../features/seller/products/presentation/bindings/seller_products_binding.dart';
import '../features/seller/products/presentation/screens/create_product_screen.dart';
import '../features/seller/products/presentation/screens/delete_product_confirm_screen.dart';
import '../features/seller/products/presentation/screens/edit_product_screen.dart';
import 'app_routes.dart';
import 'middlewares/auth_middleware.dart';
import 'middlewares/role_middleware.dart';

/// Centralized GetX route table with strict role-based middleware guards.
class AppPages {
  AppPages._();

  static final List<GetMiddleware> _buyerGuards = [
    AuthMiddleware(),
    RoleMiddleware(allowedRoles: const {UserRole.buyer}),
  ];

  static final List<GetMiddleware> _sellerGuards = [
    AuthMiddleware(),
    RoleMiddleware(allowedRoles: const {UserRole.seller}),
  ];

  static final List<GetPage<dynamic>> pages = [
    // Shared Bootstrap & Authentication
    GetPage<void>(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.register,
      page: () => const CreateAccountScreen(),
      binding: AuthBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
      binding: AuthBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.checkInbox,
      page: () => const CheckYourInboxScreen(),
    ),

    // Buyer Experience (`/buyer/*`)
    GetPage<void>(
      name: AppRoutes.buyerHome,
      page: () => const BuyerHomeScreen(),
      binding: BuyerHomeBinding(),
      middlewares: _buyerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.buyerShopSearch,
      page: () => const ShopSearchScreen(),
      binding: ShopSearchBinding(),
      middlewares: _buyerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.buyerShopSort,
      page: () => const FoundationRoutePlaceholder(title: 'Sort listings'),
      middlewares: _buyerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.buyerProductDetail,
      page: () => const ProductDetailScreen(),
      binding: ProductDetailBinding(),
      middlewares: _buyerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.buyerCheckout,
      page: () => const FoundationRoutePlaceholder(title: 'Checkout'),
      middlewares: _buyerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.buyerPaymentOutcome,
      page: () => const FoundationRoutePlaceholder(title: 'Payment status'),
      middlewares: _buyerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.buyerOrderDetail,
      page: () => const FoundationRoutePlaceholder(title: 'Order details'),
      middlewares: _buyerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.buyerEditName,
      page: () => const BuyerEditNameScreen(),
      binding: ProfileAccountBinding(),
      middlewares: _buyerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.buyerChangePassword,
      page: () => const BuyerChangePasswordScreen(),
      binding: ProfileAccountBinding(),
      middlewares: _buyerGuards,
    ),

    // Seller / Admin Experience (`/seller/*`)
    GetPage<void>(
      name: AppRoutes.sellerDashboard,
      page: () => const SellerDashboardScreen(),
      binding: SellerDashboardBinding(),
      middlewares: _sellerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.sellerUserDetail,
      page: () => const FoundationRoutePlaceholder(title: 'User details'),
      middlewares: _sellerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.sellerChangeRole,
      page: () => const FoundationRoutePlaceholder(title: 'Change role'),
      middlewares: _sellerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.sellerConfirmRole,
      page: () => const FoundationRoutePlaceholder(title: 'Confirm role change'),
      middlewares: _sellerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.sellerDeleteConfirm,
      page: () => const FoundationRoutePlaceholder(title: 'Delete account'),
      middlewares: _sellerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.sellerEditName,
      page: () => const SellerEditStoreScreen(),
      binding: SellerAccountBinding(),
      middlewares: _sellerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.sellerChangePassword,
      page: () => const SellerChangePasswordScreen(),
      binding: SellerAccountBinding(),
      middlewares: _sellerGuards,
    ),

    // Seller Products (inventory CRUD)
    GetPage<void>(
      name: AppRoutes.sellerProductsCreate,
      page: () => const CreateProductScreen(),
      binding: SellerProductFormBinding(),
      middlewares: _sellerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.sellerProductsEdit,
      page: () => const EditProductScreen(),
      binding: SellerProductFormBinding(),
      middlewares: _sellerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.sellerProductsDelete,
      page: () => const DeleteProductConfirmScreen(),
      binding: SellerProductFormBinding(),
      middlewares: _sellerGuards,
    ),

    // Seller Products
    GetPage<void>(
      name: AppRoutes.orders,
      page: () => const FoundationRoutePlaceholder(title: 'Orders'),
      middlewares: _sellerGuards,
    ),
    GetPage<void>(
      name: AppRoutes.sell,
      page: () => const FoundationRoutePlaceholder(title: 'sell'),
      middlewares: _sellerGuards,
    ),
  ];
}
