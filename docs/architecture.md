# Flutter Clean Architecture Design — Bazaarly

- **Project:** `multivendor_ecom` (`Bazaarly`)
- **Stack:** Flutter, Dart (`^3.12.0`), GetX (State, Bindings, Routing), Dio (HTTP & Multipart), Clean Architecture (Feature-first)
- **References:**
  - [figma_design_analysis.md](file:///Users/bdcalling/development/flutter_project/multivendor_ecom/docs/figma_design_analysis.md)
  - [postman_api_inventory.md](file:///Users/bdcalling/development/flutter_project/multivendor_ecom/docs/postman_api_inventory.md)
  - [api_response_models.md](file:///Users/bdcalling/development/flutter_project/multivendor_ecom/docs/api_response_models.md)
  - [screen_api_mapping.md](file:///Users/bdcalling/development/flutter_project/multivendor_ecom/docs/screen_api_mapping.md)

---

## 1. Architectural Principles & Strict Rules

1. **Clean Architecture Dependency Rule:** Source code dependencies point **strictly inward**:
   - `Presentation` → `Domain`
   - `Data` → `Domain`
   - `Domain` → **Pure Dart only** (no `package:flutter`, no `package:get`, no `package:dio`).
2. **GetX Controller Isolation:**
   - GetX controllers depend **only on Domain Use Cases** (injected via GetX `Bindings`).
   - Controllers **never** import `Dio`, `ApiClient`, `DataSource`, or `RepositoryImpl`.
   - Business rules (e.g., `canResumeCheckout` fallback, `lowStock` threshold `1..10`, `quantity` clamp `1..min(stock, 100)`, `self` admin-action guard, `2 MB` photo limit) live in **Domain Use Cases / Entities / Validators**, not inside widgets or Dio interceptors.
3. **Feature-First Organization:** Each product area (`auth`, `shop`, `orders`, `sell`, `profile`, `admin`, plus `shell`) owns its own `data/`, `domain/`, and `presentation/` layers. Cross-feature shared infrastructure lives in `core/` and `routes/`.
4. **Result Error Pattern (Dart 3 Sealed Types):** Repositories and use cases return `Future<Result<T>>` (`Success<T>` | `FailureResult<T>` containing a typed `Failure`), eliminating uncaught exceptions in controllers.

---

## 2. Complete Proposed Folder Structure

```text
multivendor_ecom/
├── assets/
│   ├── fonts/
│   │   ├── BricolageGrotesque-Regular.ttf
│   │   ├── BricolageGrotesque-Medium.ttf
│   │   ├── BricolageGrotesque-SemiBold.ttf
│   │   ├── BricolageGrotesque-Bold.ttf
│   │   └── InstrumentSerif-Italic.ttf
│   ├── icons/                          # 19 app SVG icons exported from Figma 33:35
│   │   ├── arrow.svg
│   │   ├── check.svg
│   │   ├── clock.svg
│   │   ├── close.svg
│   │   ├── down.svg
│   │   ├── eye.svg
│   │   ├── grid.svg
│   │   ├── lock.svg
│   │   ├── mail.svg
│   │   ├── minus.svg
│   │   ├── orders.svg
│   │   ├── plus.svg
│   │   ├── profile.svg
│   │   ├── right.svg
│   │   ├── search.svg
│   │   ├── sell.svg
│   │   ├── shop.svg
│   │   ├── upload.svg
│   │   └── users.svg
│   └── images/
│       └── shop_hero.png               # Static hero banner image (Figma 35:276)
├── docs/
│   ├── figma_design_analysis.md
│   ├── postman_api_inventory.md
│   ├── api_response_models.md
│   ├── screen_api_mapping.md
│   └── architecture.md
├── lib/
│   ├── main.dart                       # App bootstrap, InitialBinding, GetMaterialApp
│   ├── core/
│   │   ├── config/
│   │   │   ├── app_config.dart         # baseUrl, serverUrl, timeouts, pagination defaults
│   │   │   └── api_endpoints.dart      # Typed endpoint path constants
│   │   ├── constants/
│   │   │   ├── app_assets.dart         # Asset path constants (SVGs, images)
│   │   │   └── business_constants.dart # maxOrderQty=100, lowStockMax=10, maxImageBytes=2MB
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── pagination_meta.dart
│   │   │   │   └── paginated_result.dart
│   │   │   ├── errors/
│   │   │   │   └── failure.dart        # Sealed Failure hierarchy (Network, Auth, Forbidden, NotFound, Validation, Server)
│   │   │   └── result.dart             # Pure Dart 3 sealed Result<T> (Success / Err)
│   │   ├── network/
│   │   │   ├── dio_client.dart         # Configured Dio instance + request helpers
│   │   │   ├── exceptions/
│   │   │   │   ├── api_exception.dart  # Parsed server errorCode/errorMessages/statusCode
│   │   │   │   └── dio_error_mapper.dart # Maps DioException -> ApiException -> Failure
│   │   │   ├── interceptors/
│   │   │   │   ├── auth_interceptor.dart # Bearer header, 30s pre-emptive JWT check, queued refresh on 401
│   │   │   │   └── logging_interceptor.dart # Debug-only sanitized request/response logs
│   │   │   └── models/
│   │   │       ├── api_error_response_model.dart
│   │   │       ├── api_response_model.dart
│   │   │       └── pagination_meta_model.dart
│   │   ├── storage/
│   │   │   ├── token_storage.dart      # Abstract contract + FlutterSecureStorage impl (access/refresh tokens, cached role)
│   │   │   └── jwt_decoder.dart        # Pure Dart base64 JWT exp decoder (used for 30s expiry check)
│   │   ├── theme/
│   │   │   ├── app_colors.dart         # Paper, Oat, Sand, Forest, Ink, Cocoa, Border, Terra, Olive
│   │   │   ├── app_radii.dart          # 12, 14, 16, 20, 32, 99
│   │   │   ├── app_spacing.dart        # 4, 8, 12, 14, 16, 20, 24, 32
│   │   │   ├── app_typography.dart     # Bricolage Grotesque + Instrument Serif styles
│   │   │   └── app_theme.dart          # Material ThemeData (elevation: 0, no shadows)
│   │   ├── utils/
│   │   │   ├── currency_formatter.dart # USD 2-decimal formatting ($12.50)
│   │   │   ├── date_formatter.dart     # Order & joined dates (3 Dec 2026)
│   │   │   ├── image_url_resolver.dart # Joins serverUrl + relative /uploads/products/...
│   │   │   └── validators.dart         # Pure Dart email, password (>=6), price (>=0), stock (>=0)
│   │   └── widgets/
│   │       ├── account_avatar.dart
│   │       ├── app_back_top_bar.dart
│   │       ├── app_brand_top_bar.dart
│   │       ├── app_buttons.dart        # PrimaryButton, SecondaryButton, DangerButton (52px pill)
│   │       ├── app_filter_chips.dart
│   │       ├── app_network_image.dart
│   │       ├── app_status_screen.dart  # Centered 62px icon + title + subtitle + CTAs
│   │       ├── app_text_field.dart     # 78px Form / Text input + #B5532F error state
│   │       ├── brand_wordmark.dart
│   │       ├── empty_state_view.dart
│   │       ├── error_state_view.dart
│   │       ├── loading_shimmer.dart
│   │       └── status_chip.dart        # Paid, Pending, Expired, Failed chips
│   ├── routes/
│   │   ├── app_routes.dart             # Role-scoped route constants (/buyer/*, /seller/*)
│   │   ├── app_pages.dart              # GetPage definitions + Bindings + Auth/Role middlewares
│   │   ├── role_resolver.dart          # Centralized UserRole -> destination home route resolver
│   │   └── middlewares/
│   │       ├── auth_middleware.dart    # Redirects unauthenticated users to /login
│   │       └── role_middleware.dart    # Parameterized RoleMiddleware(allowedRoles) guard
│   └── features/
│       ├── auth/
│       │   ├── data/
│       │   │   ├── datasources/
│       │   │   │   ├── auth_remote_data_source.dart
│       │   │   │   └── auth_local_data_source.dart
│       │   │   ├── models/
│       │   │   │   ├── auth_session_model.dart
│       │   │   │   ├── auth_tokens_model.dart
│       │   │   │   ├── user_model.dart
│       │   │   │   └── requests/
│       │   │   │       ├── forgot_password_request_model.dart
│       │   │   │       ├── login_request_model.dart
│       │   │   │       ├── refresh_token_request_model.dart
│       │   │   │       ├── register_request_model.dart
│       │   │   │       └── reset_password_request_model.dart
│       │   │   └── repositories/
│       │   │       └── auth_repository_impl.dart
│       │   ├── domain/
│       │   │   ├── entities/
│       │   │   │   ├── auth_session.dart
│       │   │   │   ├── auth_tokens.dart
│       │   │   │   └── user_entity.dart        # UserRole enum (buyer="user", seller="admin", unknown)
│       │   │   ├── repositories/
│       │   │   │   └── auth_repository.dart
│       │   │   └── usecases/
│       │   │       ├── bootstrap_session_usecase.dart
│       │   │       ├── forgot_password_usecase.dart
│       │   │       ├── login_usecase.dart
│       │   │       ├── logout_usecase.dart
│       │   │       ├── refresh_token_usecase.dart
│       │   │       ├── register_usecase.dart
│       │   │       └── reset_password_usecase.dart
│       │   └── presentation/
│       │       ├── bindings/
│       │       │   ├── auth_binding.dart
│       │       │   └── splash_binding.dart
│       │       ├── controllers/
│       │       │   ├── forgot_password_controller.dart
│       │       │   ├── login_controller.dart
│       │       │   ├── register_controller.dart
│       │       │   └── splash_controller.dart
│       │       └── screens/
│       │           ├── check_your_inbox_screen.dart
│       │           ├── create_account_screen.dart
│       │           ├── forgot_password_screen.dart
│       │           ├── login_screen.dart
│       │           └── splash_screen.dart
│       ├── buyer/
│       │   └── home/                       # Buyer Home experience (Figma 34:5, GET /products/shop)
│       │       ├── data/
│       │       │   ├── datasources/buyer_home_remote_data_source.dart
│       │       │   ├── models/product_model.dart
│       │       │   └── repositories/buyer_home_repository_impl.dart
│       │       ├── domain/
│       │       │   ├── entities/{buyer_home_feed.dart, product_entity.dart, shop_sort_option.dart}
│       │       │   ├── repositories/buyer_home_repository.dart
│       │       │   └── usecases/get_buyer_home_feed_usecase.dart
│       │       └── presentation/
│       │           ├── bindings/buyer_home_binding.dart
│       │           ├── controllers/buyer_home_controller.dart
│       │           ├── screens/buyer_home_screen.dart
│       │           └── widgets/{shop_hero_banner.dart, shop_product_card.dart, shop_search_trigger.dart, shop_sort_sheet.dart}
│       ├── seller/
│       │   └── dashboard/                  # Seller/Admin Dashboard (Figma 36:920, GET /users)
│       │       ├── data/
│       │       │   ├── datasources/seller_dashboard_remote_data_source.dart
│       │       │   └── repositories/seller_dashboard_repository_impl.dart
│       │       ├── domain/
│       │       │   ├── entities/seller_dashboard_summary.dart
│       │       │   ├── repositories/seller_dashboard_repository.dart
│       │       │   └── usecases/get_seller_dashboard_usecase.dart
│       │       └── presentation/
│       │           ├── bindings/seller_dashboard_binding.dart
│       │           ├── controllers/seller_dashboard_controller.dart
│       │           ├── screens/seller_dashboard_screen.dart
│       │           └── widgets/{seller_kpi_card.dart, seller_user_row.dart}
│       ├── shop/
│       │   ├── data/
│       │   │   ├── datasources/
│       │   │   │   └── shop_remote_data_source.dart
│       │   │   ├── models/
│       │   │   │   └── product_model.dart          # Shared/canonical ProductModel (also used by sell)
│       │   │   └── repositories/
│       │   │       └── shop_repository_impl.dart
│       │   ├── domain/
│       │   │   ├── entities/
│       │   │   │   ├── product.dart
│       │   │   │   └── shop_sort_option.dart       # newest, priceAsc, priceDesc
│       │   │   ├── repositories/
│       │   │   │   └── shop_repository.dart
│       │   │   └── usecases/
│       │   │       ├── get_shop_product_detail_usecase.dart
│       │   │       └── get_shop_products_usecase.dart # Includes client-side search/sort fallback rules
│       │   └── presentation/
│       │       ├── bindings/
│       │       │   ├── product_detail_binding.dart
│       │       │   ├── shop_binding.dart
│       │       │   └── shop_search_binding.dart
│       │       ├── controllers/
│       │       │   ├── product_detail_controller.dart
│       │       │   ├── shop_controller.dart
│       │       │   └── shop_search_controller.dart
│       │       ├── screens/
│       │       │   ├── product_detail_screen.dart
│       │       │   ├── shop_screen.dart
│       │       │   ├── shop_search_screen.dart
│       │       │   └── shop_sort_options_screen.dart
│       │       └── widgets/
│       │           ├── purchase_bottom_bar.dart
│       │           ├── quantity_stepper.dart
│       │           ├── shop_hero_banner.dart
│       │           └── shop_product_card.dart
│       ├── orders/
│       │   ├── data/
│       │   │   ├── datasources/
│       │   │   │   └── orders_remote_data_source.dart
│       │   │   ├── models/
│       │   │   │   ├── order_model.dart
│       │   │   │   └── requests/
│       │   │   │       └── create_order_request_model.dart
│       │   │   └── repositories/
│       │   │       └── orders_repository_impl.dart
│       │   ├── domain/
│       │   │   ├── entities/
│       │   │   │   └── order_entity.dart           # OrderStatus enum + canResumeCheckout business rule
│       │   │   ├── repositories/
│       │   │   │   └── orders_repository.dart
│       │   │   └── usecases/
│       │   │       ├── create_order_usecase.dart
│       │   │       ├── get_my_orders_usecase.dart  # Includes status filter fallback
│       │   │       └── get_order_detail_usecase.dart
│       │   └── presentation/
│       │       ├── bindings/
│       │       │   ├── checkout_binding.dart
│       │       │   ├── order_detail_binding.dart
│       │       │   ├── orders_binding.dart
│       │       │   └── payment_outcome_binding.dart
│       │       ├── controllers/
│       │       │   ├── checkout_controller.dart
│       │       │   ├── order_detail_controller.dart
│       │       │   ├── orders_controller.dart
│       │       │   └── payment_outcome_controller.dart
│       │       ├── screens/
│       │       │   ├── checkout_screen.dart
│       │       │   ├── my_orders_screen.dart
│       │       │   ├── order_detail_screen.dart
│       │       │   └── payment_outcome_screen.dart
│       │       └── widgets/
│       │           ├── order_list_row.dart
│       │           ├── order_summary_card.dart
│       │           └── payment_window_banner.dart
│       ├── sell/
│       │   ├── data/
│       │   │   ├── datasources/
│       │   │   │   └── sell_remote_data_source.dart
│       │   │   ├── models/
│       │   │   │   └── requests/
│       │   │   │       ├── create_product_request_model.dart
│       │   │   │       └── update_product_request_model.dart
│       │   │   └── repositories/
│       │   │       └── sell_repository_impl.dart
│       │   ├── domain/
│       │   │   ├── entities/
│       │   │   │   └── seller_inventory_summary.dart # inStockCount, lowStockCount, recentProducts
│       │   │   ├── repositories/
│       │   │   │   └── sell_repository.dart
│       │   │   └── usecases/
│       │   │       ├── create_listing_usecase.dart # Enforces <= 2 MB + allowed MIME + positive price/stock
│       │   │       ├── delete_listing_usecase.dart
│       │       │       ├── get_my_listing_detail_usecase.dart
│       │   │       ├── get_my_listings_usecase.dart # Includes low-stock (1..10) filter fallback
│       │   │       ├── get_seller_inventory_summary_usecase.dart
│       │   │       └── update_listing_usecase.dart
│       │   └── presentation/
│       │       ├── bindings/
│       │       │   ├── create_listing_binding.dart
│       │       │   ├── edit_listing_binding.dart
│       │       │   ├── my_listings_binding.dart
│       │       │   └── sell_binding.dart
│       │       ├── controllers/
│       │       │   ├── create_listing_controller.dart
│       │       │   ├── edit_listing_controller.dart
│       │       │   ├── my_listings_controller.dart
│       │       │   └── sell_controller.dart
│       │       ├── screens/
│       │       │   ├── create_listing_screen.dart
│       │       │   ├── delete_product_confirm_screen.dart
│       │       │   ├── edit_listing_screen.dart
│       │       │   ├── my_listings_screen.dart
│       │       │   └── sell_screen.dart
│       │       └── widgets/
│       │           ├── inventory_kpi_card.dart
│       │           ├── product_photo_picker_card.dart
│       │           └── seller_product_row.dart
│       ├── profile/
│       │   ├── data/
│       │   │   ├── datasources/
│       │   │   │   └── profile_remote_data_source.dart
│       │   │   ├── models/
│       │   │   │   └── requests/
│       │   │   │       ├── change_password_request_model.dart
│       │   │   │       └── update_profile_request_model.dart
│       │   │   └── repositories/
│       │   │       └── profile_repository_impl.dart
│       │   ├── domain/
│       │   │   ├── repositories/
│       │   │   │   └── profile_repository.dart
│       │   │   └── usecases/
│       │   │       ├── change_password_usecase.dart
│       │   │       ├── get_current_profile_usecase.dart
│       │   │       └── update_profile_name_usecase.dart
│       │   └── presentation/
│       │       ├── bindings/
│       │       │   ├── change_password_binding.dart
│       │       │   ├── edit_name_binding.dart
│       │       │   └── profile_binding.dart
│       │       ├── controllers/
│       │       │   ├── change_password_controller.dart
│       │       │   ├── edit_name_controller.dart
│       │       │   └── profile_controller.dart     # Shared by User Profile & Admin Profile
│       │       ├── screens/
│       │       │   ├── change_password_screen.dart
│       │       │   ├── edit_name_screen.dart
│       │       │   └── profile_screen.dart         # Parameterized or checks role for 3rd row ("Sell" vs "Admin workspace")
│       │       └── widgets/
│       │           ├── account_details_card.dart
│       │           └── profile_action_row.dart
│       └── admin/
│           ├── data/
│           │   ├── datasources/
│           │   │   └── admin_remote_data_source.dart
│           │   ├── models/
│           │   │   └── requests/
│           │   │       └── update_user_role_request_model.dart
│           │   └── repositories/
│           │       └── admin_repository_impl.dart
│           ├── domain/
│           │   ├── entities/
│           │   │   └── admin_dashboard_summary.dart # totalUsers, totalAdmins, recentUsers
│           │   ├── repositories/
│           │   │   └── admin_repository.dart
│           │   └── usecases/
│           │       ├── change_user_role_usecase.dart # Blocks self-role-change before API call
│           │       ├── delete_user_usecase.dart      # Blocks self-delete before API call
│           │       ├── get_admin_dashboard_usecase.dart
│           │       ├── get_user_detail_usecase.dart
│           │       └── get_users_usecase.dart        # Includes client-side search fallback
│           └── presentation/
│               ├── bindings/
│               │   ├── admin_dashboard_binding.dart
│               │   ├── admin_user_detail_binding.dart
│               │   └── admin_users_binding.dart
│               ├── controllers/
│               │   ├── admin_dashboard_controller.dart
│               │   ├── admin_user_detail_controller.dart
│               │   └── admin_users_controller.dart
│               ├── screens/
│               │   ├── admin_dashboard_screen.dart
│               │   ├── admin_users_screen.dart
│               │   ├── change_account_role_screen.dart
│               │   ├── confirm_role_change_screen.dart
│               │   ├── delete_account_confirm_screen.dart
│               │   └── user_detail_screen.dart
│               └── widgets/
│                   ├── admin_kpi_card.dart
│                   ├── admin_user_row.dart
│                   └── role_option_card.dart
└── test/
    ├── core/
    └── features/
```

---

## 3. Layer Responsibilities & Dependency Relationships

### 3.1 Clean Architecture Flow Diagram

```mermaid
flowchart LR
    subgraph Presentation["Presentation Layer (Flutter + GetX)"]
        Screen["Screens & Widgets"]
        Ctrl["GetxController\n(Rx State)"]
        Bind["Bindings\n(Get.lazyPut / Get.put)"]
        Bind --> Ctrl
        Screen --> Ctrl
    end

    subgraph Domain["Domain Layer (Pure Dart — No Flutter/GetX/Dio)"]
        UC["UseCases\n(Business Rules)"]
        RepoAbs["Abstract Repositories"]
        Ent["Entities & Result<T>/Failure"]
        UC --> RepoAbs
        UC --> Ent
        RepoAbs --> Ent
    end

    subgraph Data["Data Layer (Dio + SecureStorage + JSON)"]
        RepoImpl["RepositoryImpl\n(Model -> Entity Mapping)"]
        RDS["RemoteDataSource\n(DioClient)"]
        LDS["LocalDataSource\n(TokenStorage)"]
        DTO["Request & Response Models"]
        RepoImpl --> RDS
        RepoImpl --> LDS
        RepoImpl --> DTO
    end

    Ctrl --> UC
    Bind --> RepoImpl
    Bind --> RDS
    Data -. implements .-> RepoAbs
```

### 3.2 Layer Contracts

1. **Presentation Layer:**
   - **Screens & Widgets:** Stateless/GetView widgets observing controller `Rx` fields via `Obx(...)` and delegating events to controller methods.
   - **Controllers (`GetxController`):** Hold reactive UI state (`RxBool isLoading`, `Rxn<Failure> error`, `RxList<Product> products`, etc.), validate UI input triggers, invoke Use Cases, and execute GetX navigation (`Get.toNamed`, `Get.offAllNamed`, `Get.back`).
   - **Bindings (`Bindings`):** Wire dependencies per route (`Get.lazyPut`) while core singletons (`TokenStorage`, `DioClient`, `AuthRepository`, current session state) are registered once in `InitialBinding` (`permanent: true`).
2. **Domain Layer (Pure Dart):**
   - **Entities:** Immutable classes (`UserEntity`, `Product`, `OrderEntity`, `AuthSession`, `AuthTokens`, `PaginationMeta`, `AdminDashboardSummary`, `SellerInventorySummary`).
   - **Business Rules Inside Domain:**
     - `OrderEntity.canResume`: `canResumeCheckout ?? (status == OrderStatus.pending && checkoutUrl != null && (checkoutExpiresAt?.isAfter(DateTime.now()) ?? false))`
     - `Product.isLowStock`: `stock >= 1 && stock <= 10`
     - `ProductDetail` quantity bounds: `1 .. min(product.stock, 100)`
     - `CreateListingUseCase`: enforces non-empty name, `price >= 0`, `stock >= 0`, image size `<= 2 MB`, allowed extensions (`jpg`, `jpeg`, `png`, `webp`, `gif`)
     - `ChangeUserRoleUseCase` / `DeleteUserUseCase`: checks `targetUserId != currentUserId` and returns `ValidationFailure` locally before hitting API
     - Client-side fallback filtering/sorting inside `GetShopProductsUseCase`, `GetMyOrdersUseCase`, `GetMyListingsUseCase`, `GetUsersUseCase` when server query params are ignored
   - **Abstract Repositories:** Pure Dart interfaces returning `Future<Result<T>>`.
3. **Data Layer:**
   - **Remote Data Sources:** Construct request paths, query params, JSON bodies, or Dio `FormData` (`MultipartFile.fromFile`) and parse `ApiResponseModel<T>` via `DioClient`.
   - **Local Data Sources:** Persist/read `accessToken`, `refreshToken`, and cached `UserModel` JSON in `FlutterSecureStorage`.
   - **Request & Response Models:** `fromJson` / `toJson` / `toFormData()` + `toEntity()` mapper methods.
   - **Repository Implementations:** Catch `ApiException` / `DioException`, convert via `DioErrorMapper` into domain `Failure` subclasses, and map models to domain entities.

---

## 4. Core Modules Specification

### 4.1 Network Configuration & `DioClient`
- **`AppConfig`:** Holds `baseUrl` (`https://marketplace-api-rouge.vercel.app/api/v1` — configurable via `--dart-define`), `serverUrl` (`https://marketplace-api-rouge.vercel.app`), `connectTimeout: 15s`, `receiveTimeout: 20s`, `defaultPageSize: 10`.
- **`DioClient`:** Single `Dio` instance configured with `BaseOptions(baseUrl: AppConfig.baseUrl, headers: {'Accept': 'application/json'})` plus `AuthInterceptor` and `LoggingInterceptor`. Exposes typed `get`, `post`, `patch`, `delete`, and `postMultipart` / `patchMultipart` methods.

### 4.2 Interceptors & Token Handling (`AuthInterceptor`)
Matches the Postman pre-request & auth lifecycle rules exactly:
1. **Public Route Whitelist:** Skips auth header/refresh on `/auth/login`, `/auth/register`, `/auth/refresh-token`, `/auth/forgot-password`, `/auth/reset-password`, and `/products/shop`.
2. **Pre-emptive 30s Refresh:** On protected requests, `JwtDecoder.isExpiringSoon(accessToken, threshold: Duration(seconds: 30))` checks `exp`. If expired/expiring within 30s, calls `POST /auth/refresh-token` (using a separate bare `Dio` instance to avoid interceptor recursion) and saves the rotated `accessToken` + `refreshToken` pair.
3. **Single-Flight Concurrency Lock:** Uses a `Completer<bool>?` mutex so simultaneous requests triggering refresh share **one** `/auth/refresh-token` call instead of invalidating rotated refresh tokens.
4. **Reactive `401` Recovery:** If a protected request still receives `401` (`INVALID_TOKEN` / `UNAUTHORIZED`), attempts one refresh + retry; if refresh fails (e.g., global logout or password reset), clears `TokenStorage` and navigates to `AppRoutes.login` (`Get.offAllNamed`).
5. **Password Change Sync:** `ChangePasswordUseCase` returns new `AuthTokens`, which `ProfileRepositoryImpl` immediately writes to `TokenStorage` so subsequent requests stay authenticated.

### 4.3 Error Handling
- **Data Layer (`ApiException` + `DioErrorMapper`):** Parses `ApiErrorResponseModel` (`message`, `errorCode`, `errorMessages`, `errorSources`) and maps HTTP status codes (`400` → `ValidationFailure`, `401` → `UnauthorizedFailure`, `403` → `ForbiddenFailure`, `404` → `NotFoundFailure`, `>=500` → `ServerFailure`, timeouts/no connection → `NetworkFailure`).
- **Presentation Layer:** Controllers inspect `Result` failure type to display field-level errors (`#B5532F` input border + helper text), inline retry views, or GetX snackbars.

### 4.4 Design System (`core/theme/`)
Implements `03 — Bazaarly App` (`33:34`) tokens with zero drop shadows (`elevation: 0` globally):
- **Palette:** `paper` (`#F7F1E8`), `oat` (`#EEE5D8`), `sand` (`#DDCDBD`), `forest` (`#294438`), `ink` (`#131513`), `cocoa` (`#5B3A29`), `border` (`#D9D2C8`), `terra` (`#B5532F`), `olive` (`#7D8465`).
- **Typography:** `Bricolage Grotesque` (weights 400/600/700; `34/22/17/15/13/12 px`) + `Instrument Serif` Italic (`40 px` hero accent).
- **Spacing & Radii:** 8 pt grid (`8`, `16`, `24`, `32`, plus `4`, `12`, `14`, `20`); Radii `12`, `14`, `16`, `20`, `32`, `99` (pill).

### 4.5 Navigation & Role-Based GetX Routing (`routes/`)
- **Route Map:**
  - `/splash` (session bootstrap & centralized `RoleResolver` routing)
  - `/login`, `/register`, `/forgot-password`, `/check-inbox`
  - **Buyer Routes (`/buyer/*`, `allowedRoles: {UserRole.buyer}`):**
    - `/buyer/home` (`BuyerHomeScreen` — `Shop`, `Orders`, `Sell`, `Profile` tabs)
    - `/buyer/shop/search`, `/buyer/shop/sort`, `/buyer/shop/product`
    - `/buyer/checkout`, `/buyer/payment-outcome`, `/buyer/orders/detail`
    - `/buyer/profile/edit-name`, `/buyer/profile/change-password`
  - **Seller / Admin Routes (`/seller/*`, `allowedRoles: {UserRole.seller}`):**
    - `/seller/dashboard` (`SellerDashboardScreen` — `Dashboard`, `Users`, `Profile` tabs)
    - `/seller/user-detail`, `/seller/change-role`, `/seller/confirm-role`, `/seller/delete-confirm`
    - `/seller/profile/edit-name`, `/seller/profile/change-password`
- **Route Guards:**
  - `AuthMiddleware`: redirects unauthenticated navigation to `/login`.
  - `RoleMiddleware(allowedRoles: ...)`: ensures `/buyer/*` only opens for `UserRole.buyer` (`"user"`) and `/seller/*` only opens for `UserRole.seller` (`"admin"`). `UserRole.unknown` or missing roles wipe stored tokens and redirect to `/login`.
- **Entry Behavior:** Launches at `/splash`, calls `BootstrapSessionUseCase` (`GET /auth/me`), rejects invalid/unknown roles with access denial, and resolves valid users via `RoleResolver.homeRouteFor` to `/buyer/home` (`"user"`) or `/seller/dashboard` (`"admin"`).

---

## 5. Required Packages (`pubspec.yaml`)

| Package | Category | Purpose |
| :--- | :--- | :--- |
| `get` | State / DI / Routing | GetX reactive state (`Rx`), `Bindings`, `GetPage`, `GetMiddleware` |
| `dio` | Networking | HTTP client, interceptors, `FormData` / `MultipartFile` uploads |
| `flutter_secure_storage` | Security / Storage | Encrypted storage for JWT `accessToken`, `refreshToken`, and session user |
| `equatable` | Pure Dart Value Objects | Clean equality on Domain entities and `Failure` classes (zero Flutter/GetX dep) |
| `flutter_svg` | Assets / Icons | Rendering the 19 Figma SVG icons (`assets/icons/*.svg`) |
| `cached_network_image` | Networking / Images | Caching product images from `{{serverUrl}}/uploads/products/...` with Sand placeholder |
| `image_picker` | Device Media | Picking product photos on `Create a listing` & `Edit listing` |
| `url_launcher` | Payments | Launching Stripe `checkoutUrl` safely |
| `google_fonts` | Typography (or bundled TTFs) | Loading `Bricolage Grotesque` & `Instrument Serif` (prefer bundled `.ttf` in `assets/fonts/` for offline reliability) |
| `intl` | Formatting | Clean date (`3 Dec 2026`) and USD currency (`$12.50`) formatting |
| `mocktail` *(dev_dependency)* | Testing | Mocking Use Cases and Repositories in unit/controller tests |
