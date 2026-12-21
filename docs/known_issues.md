# Known Issues & Open Items — Bazaarly Mobile App

**Last Updated:** 2026-12-08

---

## 1. Environment & SDK Tooling

1. **`flutter analyze` SDK Snapshot Crash:**
   - On the workspace's installed Flutter `main` channel (`3.51.0-0.3.pre`, Dart `3.12.0-151.0.dev`), `flutter analyze` exits `1` with:
     `Could not find a command named ".../dart-sdk/bin/snapshots/analysis_server.dart.snapshot"`.
   - `dart analyze` previously passed on Phase 0 (`No issues found!`) and was not re-run in this session due to unsandboxed command permission denial.
   - **Recommendation:** Run `flutter upgrade` or switch to Flutter `stable` in CI/local dev.

---

## 2. Backend API Gaps & Live Server Discrepancies

1. **No Dedicated Admin Dashboard API Endpoint:**
   - Postman has no `/admin/dashboard` or `/statistics` endpoint. `AdminDashboardScreen` (`36:920`) aggregates KPI counts via `GET /users?page=1&limit=10` (`meta.total` -> `"All accounts"`, `data.take(3)` -> `"Recent users"`) and `GET /users?page=1&limit=1&role=admin` (`meta.total` -> `"Admins"`).
2. **Live Deployment Ignores Certain Query Parameters:**
   - `GET /products/shop` on `https://marketplace-api-rouge.vercel.app/api/v1` currently ignores `?sort=`, `?search=`, and `?id=`. `GetShopHomeFeedUseCase` applies deterministic client-side sorting fallback (`newest`, `price_asc`, `price_desc`).
   - Pagination across pages relies on server ordering until `?sort=` is enforced server-side.
3. **Missing `Reset password` Figma Screen:**
   - `POST /auth/reset-password` is implemented in `features/auth/` data & domain layers, but Figma `33:34` stops at `Check your inbox` (`36:370`).

---

## 3. Incomplete Features & Shell Placeholders

1. **Buyer Routes Guarded by Auth + Role (`AppRoutes.buyerHome`):**
   - `BuyerHomeScreen` (`/buyer/home`) enforces `AuthMiddleware` + `RoleMiddleware(allowedRoles: {UserRole.buyer})` per the role-isolation rules (guest browsing is intentionally disabled on `/buyer/*`).
2. **Backend Role Contract Constraint (`"user"` vs `"admin"`):**
   - Postman API accepts only `"user"` and `"admin"` on `user.role`; `"seller"` is rejected by `POST /auth/register`, and `"admin"` registration requires the server `adminKey`. In this app, `UserRole.buyer` maps to `"user"` (`BuyerHomeScreen`, 3-tab Buyer nav: `Shop`, `Orders`, `Profile`), and `UserRole.seller` maps to `"admin"` (`SellerDashboardScreen` showing Figma `Admin dashboard` `36:920`, requiring user-entered `adminKey` on `CreateAccountScreen`).
3. **Pending Sub-screens & Shell Tabs (Phases 3–7):**
   - `/buyer/shop/search`, `/buyer/shop/product`, Buyer `My orders`, Seller `Users` management, `/seller/user-detail`, and full Profile edit routes currently show placeholder views (`ShellSectionPlaceholderView` or `FoundationRoutePlaceholder`) until their respective feature phases are implemented.
   - The `Profile` tab inside `BuyerHomeScreen` and `SellerDashboardScreen` (`ShellProfileSummaryView`) provides signed-in user summary + functional `Log out` (`POST /auth/logout`).

---

## 4. Minor Visual / Test Caveats

1. **Product Thumbnail Rendering in Offline Widget Tests:**
   - In headless `flutter test`, `CachedNetworkImage` displays the `#DDCDBD` Sand rounded-14 placeholder (`AppNetworkImage` error/placeholder state) because external test HTTP fetches are disabled; live image rendering requires network connectivity to `https://marketplace-api-rouge.vercel.app/uploads/products/...`.
2. **Unused Starter Package:**
   - `cupertino_icons` remains in `pubspec.yaml` from initial project scaffolding while the app uses exported Figma SVG assets via `flutter_svg`.
