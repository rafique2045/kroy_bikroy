# Implementation Progress — Bazaarly Mobile App

**Last Updated:** 2026-12-08
**Architecture:** Flutter + Dart + GetX (State, Bindings, Routing) + Dio + Clean Architecture (Feature-First)

---

## Phase Overview

| Phase | Scope | Status |
| :--- | :--- | :--- |
| **Phase 0** | Core Infrastructure, Theme Tokens, Dio Client, Interceptors, Token Storage, Routing | **Completed** |
| **Phase 1** | Authentication (`Splash`, `Log in`, `Create account`, `Forgot password`, `Check your inbox`) | **Completed** |
| **Phase 2** | Role-Based Buyer Home (`features/buyer/home/`) & Seller Dashboard (`features/seller/dashboard/`) | **Completed** |
| **Phase 3** | Shop Search & Product Detail (`Shop · Search`, `Product Detail`) | Pending |
| **Phase 4** | Checkout, Stripe Redirect & Payment Outcome + My Orders & Order Detail | Pending |
| **Phase 5** | Sell Feature (My Listings, Create, Edit, Delete) | Pending |
| **Phase 6** | Full Profile & Account Management (`Edit name`, `Change password`) | Pending |
| **Phase 7** | Admin Users Management (`Users`, `User Detail`, `Change role`, `Confirm`, `Delete`) | Pending |

---

## Phase 0: Foundational Infrastructure (Completed)

- **Entry Point & GetMaterialApp:** `lib/main.dart` (`BazaarlyApp`, hydrates `SecureTokenStorage` before `runApp`).
- **Environment & Endpoints:** `lib/core/config/app_config.dart` (`production` `https://marketplace-api-rouge.vercel.app/api/v1` and `local` override support), `lib/core/config/api_endpoints.dart`.
- **Network Stack:** `lib/core/network/dio_client.dart`, `auth_interceptor.dart` (30s pre-emptive JWT expiry check via `JwtDecoder`, single-flight refresh lock, 401 queued retry), `logging_interceptor.dart`, `api_exception.dart`, `dio_error_mapper.dart`.
- **Envelope & Failure Models:** `api_response_model.dart`, `api_error_response_model.dart`, `pagination_meta_model.dart`, `lib/core/domain/errors/failure.dart`, `lib/core/domain/result.dart`.
- **Secure Storage:** `lib/core/storage/token_storage.dart` (`FlutterSecureStorage` + cached role/tokens), `jwt_decoder.dart`.
- **Design System & Bundled Assets:**
  - `lib/core/theme/app_colors.dart`, `app_radii.dart` (`AppRadii`, `AppSpacing`), `app_typography.dart`, `app_theme.dart`.
  - 19 SVG icons in `assets/icons/`, `assets/images/shop_hero.png`, and bundled `BricolageGrotesque` / `InstrumentSerif` TTF fonts in `assets/fonts/`.
- **Shared Widgets:** `app_icon.dart`, `brand_wordmark.dart`, `account_avatar.dart`, `app_buttons.dart`, `app_text_field.dart`, `status_chip.dart`, `app_filter_chips.dart`, `app_top_bars.dart`, `app_state_views.dart`, `foundation_screens.dart`.
- **Routing & Bindings:** `lib/core/bindings/initial_binding.dart`, `lib/routes/app_routes.dart`, `lib/routes/app_pages.dart`, `lib/routes/middlewares/auth_middleware.dart`, `lib/routes/middlewares/role_middleware.dart`.
- **Platform Network Permissions:** Added `INTERNET` permission in `android/app/src/main/AndroidManifest.xml` and `com.apple.security.network.client` in `macos/Runner/DebugProfile.entitlements` and `macos/Runner/Release.entitlements`.

---

## Phase 1: Authentication Feature (Completed)

### Implemented Files (`lib/features/auth/`)

- **Domain Layer (pure Dart):**
  - `domain/entities/user_entity.dart` (`UserEntity`, `UserRole`)
  - `domain/entities/auth_tokens.dart` (`AuthTokens`)
  - `domain/entities/auth_session.dart` (`AuthSession`)
  - `domain/repositories/auth_repository.dart` (`AuthRepository`)
  - `domain/usecases/login_usecase.dart`
  - `domain/usecases/register_usecase.dart`
  - `domain/usecases/forgot_password_usecase.dart`
  - `domain/usecases/reset_password_usecase.dart`
  - `domain/usecases/refresh_token_usecase.dart`
  - `domain/usecases/bootstrap_session_usecase.dart`
  - `domain/usecases/logout_usecase.dart`
- **Data Layer:**
  - `data/models/requests/login_request_model.dart`
  - `data/models/requests/register_request_model.dart`
  - `data/models/requests/forgot_password_request_model.dart`
  - `data/models/requests/refresh_token_request_model.dart`
  - `data/models/requests/reset_password_request_model.dart`
  - `data/models/user_model.dart`, `auth_tokens_model.dart`, `auth_session_model.dart`
  - `data/datasources/auth_remote_data_source.dart` (`POST /auth/login`, `POST /auth/register`, `POST /auth/forgot-password`, `POST /auth/reset-password`, `POST /auth/refresh-token`, `GET /auth/me`, `POST /auth/logout`)
  - `data/datasources/auth_local_data_source.dart`
  - `data/repositories/auth_repository_impl.dart`
- **Presentation Layer:**
  - `presentation/bindings/auth_dependencies.dart`, `auth_binding.dart`, `splash_binding.dart`
  - `presentation/controllers/auth_form_controller.dart`, `splash_controller.dart`, `login_controller.dart`, `register_controller.dart`, `forgot_password_controller.dart`
  - `presentation/widgets/auth_scaffold.dart`, `auth_components.dart`
  - `presentation/screens/splash_screen.dart`
  - `presentation/screens/login_screen.dart` (Figma `36:272`)
  - `presentation/screens/create_account_screen.dart` (Figma `36:307`)
  - `presentation/screens/forgot_password_screen.dart` (Figma `36:344`)
  - `presentation/screens/check_your_inbox_screen.dart` (Figma `36:370`)

### Verification & Open Notes

- **Tests (`flutter test`):** 40/40 tests pass across `test/widget_test.dart`, `test/core/network/auth_interceptor_test.dart`, `test/features/auth/auth_models_and_datasource_test.dart`, `test/features/auth/auth_usecases_and_controllers_test.dart`, `test/features/auth/auth_screens_widget_test.dart`, and `test/features/auth/auth_user_journeys_test.dart`.
- **Visual Comparison:** Flutter screenshots at `402×874` with bundled `BricolageGrotesque` fonts were visually compared against Figma frames `36:272`, `36:307`, `36:344`, and `36:370`.
- **Unresolved / Design Notes:**
  1. `ResetPasswordUseCase` and `ResetPasswordRequestModel` are implemented for `POST /auth/reset-password`, while a dedicated mobile `Reset password` UI screen does not exist in Figma (`33:34`).
  2. On this machine's Flutter `main` channel (`3.51.0-0.3.pre`), `flutter analyze` crashes due to a missing SDK `analysis_server.dart.snapshot`; `dart analyze` ran cleanly on Phase 0 Dart code (`No issues found!`) and was not re-run after Phase 1/2 due to command permission denial.

---

## Phase 2: Role-Based Buyer Home & Seller Dashboard (Completed)

Separated the earlier shared `lib/features/home/` module into independent Clean Architecture role modules and centralized strict role resolution (`UserRole.buyer` -> `"user"`, `UserRole.seller` -> `"admin"`, `UserRole.unknown` -> rejected).

### Buyer Home (`lib/features/buyer/home/`)
- **Domain:** `ProductEntity`, `ShopSortOption`, `BuyerHomeFeed`, `BuyerHomeRepository`, `GetBuyerHomeFeedUseCase`.
- **Data:** `ProductModel`, `BuyerHomeRemoteDataSourceImpl` (`GET /products/shop`), `BuyerHomeRepositoryImpl`.
- **Presentation:** `BuyerHomeBinding`, `BuyerHomeController`, `BuyerHomeScreen` (Figma `34:5`), `ShopHeroBanner`, `ShopSearchTrigger`, `ShopProductCard`, `ShopSortSheet`.

### Seller / Admin Dashboard (`lib/features/seller/dashboard/`)
- **Domain:** `SellerDashboardSummary`, `SellerDashboardRepository`, `GetSellerDashboardUseCase`.
- **Data:** `SellerDashboardRemoteDataSourceImpl` (`GET /users`), `SellerDashboardRepositoryImpl`.
- **Presentation:** `SellerDashboardBinding`, `SellerDashboardController`, `SellerDashboardScreen` (Figma `36:920`), `SellerKpiCard`, `SellerUserRow`.

### Routing & Verification
- Removed obsolete `lib/features/home/` and `/user-shell` + `/admin-shell`.
- Added `RoleResolver` (`lib/routes/role_resolver.dart`) and parameterized `RoleMiddleware(allowedRoles: ...)` guarding `/buyer/*` (`UserRole.buyer`) and `/seller/*` (`UserRole.seller`), denying `UserRole.unknown`.
- Promoted shared UI shell chrome (`shell_bottom_nav.dart`, `shell_tab_views.dart`) and `ApiResponseModel.parsePaginatedList` to `core/`.
- **Role-Based Registration & Separate Navigation:**
  - `CreateAccountScreen` and `RegisterController` provide a `Buyer` (`role: "user"`) / `Seller` (`role: "admin"`) account selector with a conditional `Admin registration key` field (`adminKey` sent in `RegisterRequestModel` when Seller is chosen, never hardcoded).
  - `BuyerHomeScreen` now displays strictly 3 Buyer tabs (`Shop`, `Orders`, `Profile`) without any `Sell` tab, keeping Buyer and Seller accounts and shells separated after both signup and login.
- **Tests (`flutter test`):** Verified across `test/widget_test.dart`, `test/core/network/auth_interceptor_test.dart`, `test/features/auth/`, `test/features/buyer/home/buyer_home_test.dart`, and `test/features/seller/dashboard/seller_dashboard_test.dart`.
