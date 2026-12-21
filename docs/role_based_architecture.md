# Role-Based Architecture — Bazaarly Mobile App

**Last Updated:** 2026-12-08

---

## 1. Existing Problems Identified Prior to Correction

1. **Mixed Shared Home Module (`lib/features/home/`):**
   - Buyer (`ShopHomeScreen`, `GET /products/shop`) and Seller/Admin (`AdminDashboardScreen`, `GET /users`) previously lived inside a single `features/home/` folder, sharing `HomeRemoteDataSource`, `HomeRepositoryImpl`, `HomeDependencies`, and `BaseShellController`.
2. **Unsafe Default Role Fallback (`UserRole.fromString`):**
   - Unknown, `null`, or missing backend `"role"` values previously defaulted silently to standard `UserRole.user`, allowing malformed/invalid sessions into Buyer routes instead of denying access.
3. **Duplicated Role Branching & Unsymmetric Guards:**
   - `SplashController`, `LoginController`, and `RegisterController` each duplicated role checks without rejecting unknown roles.
   - `RoleMiddleware` only guarded `/admin*` (redirecting any non-admin—including missing/unknown roles—to `/user-shell`), while `/user-shell` lacked a role guard blocking Seller/Admin or unknown roles from entering Buyer-only routes.

---

## 2. Backend Role Contract & Centralized Role Resolution

- **Observed Backend Field (`Postman` + Live API):** `data.user.role` in `POST /auth/login`, `POST /auth/register`, `GET /auth/me`, and `/users` returns strictly `"user"` or `"admin"` (Postman documentation confirms `"seller"` is not accepted on registration).
- **Type-Safe Domain Enum (`UserRole` in `lib/features/auth/domain/entities/user_entity.dart`):**
  - `UserRole.buyer` (`apiValue: 'user'`) -> Buyer application (`/buyer/home`)
  - `UserRole.seller` (`apiValue: 'admin'`) -> Seller/Admin dashboard (`/seller/dashboard`)
  - `UserRole.unknown` (`apiValue: ''`) -> Any missing, empty, or unrecognized string
- **Validation & Security Rules:**
  - `AuthSessionModel.fromJson` throws `FormatException` if `user` or `accessToken` is missing/empty.
  - `AuthRepositoryImpl` (`login`, `register`, `getCurrentUser`) rejects `!user.hasValidRole`, wipes `TokenStorage`, and returns `ForbiddenFailure` (`INVALID_ROLE`).
  - `RoleResolver` (`lib/routes/role_resolver.dart`) maps `UserRole.buyer -> AppRoutes.buyerHome`, `UserRole.seller -> AppRoutes.sellerDashboard`, and `UserRole.unknown -> null`.
  - `BootstrapSessionUseCase` re-verifies identity via `GET /auth/me` on startup rather than trusting cached storage blindly.

---

## 3. Separated Role Feature Modules

| Module | Path | Controller & Binding | DataSource & API | Figma Frame |
| :--- | :--- | :--- | :--- | :--- |
| **Shared Auth** | `lib/features/auth/` | `LoginController`, `RegisterController`, `SplashController`, `ForgotPasswordController` (`AuthBinding`, `SplashBinding`) | `AuthRemoteDataSourceImpl` (`/auth/*`) | `36:272`, `36:307`, `36:344`, `36:370` |
| **Buyer Home** | `lib/features/buyer/home/` | `BuyerHomeController` (`BuyerHomeBinding`) | `BuyerHomeRemoteDataSourceImpl` (`GET /products/shop`) | `Shop` (`34:5`) |
| **Seller Dashboard** | `lib/features/seller/dashboard/` | `SellerDashboardController` (`SellerDashboardBinding`) | `SellerDashboardRemoteDataSourceImpl` (`GET /users`, `GET /users?role=admin`) | `Admin dashboard` (`36:920`) |

Shared pure UI primitives (`ShellBottomNavBar`, `ShellSectionPlaceholderView`, `ShellProfileSummaryView`) and `ApiResponseModel.parsePaginatedList` live in `lib/core/` with zero cross-feature imports between `buyer/` and `seller/`.

---

- **Registration Role Contract:** `POST /auth/register` accepts `"user"` (Buyer) or `"admin"` + `adminKey` (Seller/Admin); `RegisterRequestModel` sends `role` (`"user"` or `"admin"`) and includes `adminKey` when registering as Seller. `CreateAccountScreen` provides an **Account type** selector (`Buyer` / `Seller`) and conditionally requires an **Admin registration key** input when `Seller` is selected (never hardcoded client-side).
- **Separate Navigation Shells:** `BuyerHomeScreen` (`/buyer/home`) exposes 3 Buyer tabs (`Shop`, `Orders`, `Profile`) without any `Sell` tab, while `SellerDashboardScreen` (`/seller/dashboard`) exposes Seller/Admin tabs (`Dashboard`, `Users`, `Profile`).
- **Route Groups (`lib/routes/app_pages.dart`):**

| Route Group | Required Middleware | Buyer (`"user"`) | Seller (`"admin"`) | Unauthenticated / Unknown |
| :--- | :--- | :--- | :--- | :--- |
| `/splash`, `/login`, `/register`, `/forgot-password`, `/check-inbox` | Public | Allowed | Allowed | Allowed |
| `/buyer/*` (`/buyer/home`, `/buyer/shop/*`, `/buyer/checkout`, `/buyer/orders/*`, `/buyer/profile/*`) | `AuthMiddleware`, `RoleMiddleware({UserRole.buyer})` | **Allowed** | Redirect -> `/seller/dashboard` | Wipe invalid role & Redirect -> `/login` |
| `/seller/*` (`/seller/dashboard`, `/seller/user-detail`, `/seller/change-role`, `/seller/profile/*`) | `AuthMiddleware`, `RoleMiddleware({UserRole.seller})` | Redirect -> `/buyer/home` | **Allowed** | Wipe invalid role & Redirect -> `/login` |
