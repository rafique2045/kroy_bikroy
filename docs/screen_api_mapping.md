# Screen-to-API Mapping & Implementation Dependency Map — Bazaarly

- **Design Source:** [figma_design_analysis.md](file:///Users/bdcalling/development/flutter_project/multivendor_ecom/docs/figma_design_analysis.md) (`03 — Bazaarly App`, node `33:34`, 57 Figma frames → 27 logical screens/views)
- **API Inventory Source:** [postman_api_inventory.md](file:///Users/bdcalling/development/flutter_project/multivendor_ecom/docs/postman_api_inventory.md) (`Bazaarly API`, 20 unique operations)
- **Models Source:** [api_response_models.md](file:///Users/bdcalling/development/flutter_project/multivendor_ecom/docs/api_response_models.md)
- **Architecture Target:** Flutter + GetX (State, Bindings, Routing) + Clean Architecture (Feature-first) + Dio

---

## 1. Complete Screen-to-API Mapping

---

### Feature A: Auth & Onboarding (`features/auth`)

#### A1. Log in
- **Figma Frame Reference:** `Log in` (`36:272`), `01 Login` (`5:152`)
- **UI Components:** `Status bar`, `Top bar` (`Brand / Wordmark`), `Screen heading` ("Welcome back"), `Form / Text input` ×2 (Email, Password), text link ("Forgot password?"), `Button / primary` ("Log in"), text link ("New to Bazaarly? Create an account").
- **User Interactions:** Enter email/password; tap "Log in"; tap "Forgot password?"; tap "New to Bazaarly? Create an account".
- **Required API Endpoints & Methods:** `POST /auth/login`
- **Request Model:** `LoginRequestModel` (`email`, `password`)
- **Response Model:** `ApiResponseModel<AuthSessionModel>` (`user`, `accessToken`, `refreshToken`)
- **Loading State:** *(Not in Figma)* Disable "Log in" button and show inline spinner while request is in flight.
- **Success State:** Persist `accessToken` + `refreshToken` + `UserModel`; route based on `user.role` (`"user"` → Shop tab; `"admin"` → Admin Dashboard tab).
- **Error State:** *(Not in Figma — use `BRAND — 04` input error border `#B5532F` + snackbar/banner)* Handle `400`/`401` (`ApiErrorResponseModel.message` / `errorMessages`) and network errors.
- **Empty State:** N/A (form screen; disable or validate empty fields client-side).
- **Navigation Behavior:** Public entry screen; pushes `Forgot password` or `Create account`; replaces stack (`Get.offAllNamed`) on successful login.

#### A2. Create account
- **Figma Frame Reference:** `Create account` (`36:307`), `01 Register` (`5:178`) *(extended with role selector per architectural separation)*
- **UI Components:** `Top bar` (`Back` → Log in), `Screen heading` ("Create an account", "Choose your account type to get started."), `Account type` selector (`Buyer` / `Seller`), `Form / Text input` ×3 (`Full name`, `Email address`, `Password` min 6 chars) plus conditional `Admin registration key` input when `Seller` is selected, `Button / primary` ("Create account"), text link ("Already have an account? Log in").
- **User Interactions:** Select `Buyer` (`UserRole.buyer` → `"user"`) or `Seller` (`UserRole.seller` → `"admin"`); fill name, email, password (and `Admin registration key` when Seller is selected); tap "Create account"; tap back or "Already have an account? Log in".
- **Required API Endpoints & Methods:** `POST /auth/register`
- **Request Model:** `RegisterRequestModel` (`name`, `email`, `password`, `role: "user" | "admin"`, optional `adminKey`)
- **Response Model:** `ApiResponseModel<AuthSessionModel>` (`user`, `accessToken`, `refreshToken`)
- **Loading State:** *(Not in Figma)* Disable CTA, role selector, and inputs; show spinner during submission.
- **Success State:** Save returned tokens, role, & `user`; route `UserRole.buyer` (`"user"`) to `/buyer/home` (`BuyerHomeScreen`, 3-tab Buyer nav) or `UserRole.seller` (`"admin"`) to `/seller/dashboard` (`SellerDashboardScreen`) via `Get.offAllNamed` (`RoleResolver.homeRouteFor`).
- **Error State:** *(Not in Figma)* Client-side validation (name required, valid email, password ≥ 6 chars, non-empty `adminKey` when Seller selected); server `400`/`403` errors (`ApiErrorResponseModel`, e.g., duplicate email or invalid `adminKey`) and `INVALID_ROLE` denial.
- **Empty State:** N/A (form screen).
- **Navigation Behavior:** Back / "Already have an account?" returns to `Log in`; success replaces navigation stack to the registered role's dedicated home route (`/buyer/home` or `/seller/dashboard`).

#### A3. Forgot password
- **Figma Frame Reference:** `Forgot password` (`36:344`), `01 Forgot Password` (`5:213`)
- **UI Components:** `Top bar` (`Back` → Log in), `Screen heading` ("Reset your password"), `Form / Text input` (Email), `Button / primary` ("Send reset link").
- **User Interactions:** Enter email; tap "Send reset link"; tap Back.
- **Required API Endpoints & Methods:** `POST /auth/forgot-password`
- **Request Model:** `ForgotPasswordRequestModel` (`email`)
- **Response Model:** `ApiResponseModel<dynamic>` (API always returns `200 OK` without leaking account existence).
- **Loading State:** *(Not in Figma)* Disable "Send reset link" and show spinner.
- **Success State:** Navigate to `Check your inbox` (`36:370`), passing the entered email locally.
- **Error State:** *(Not in Figma)* Client-side email format check; network/server error banner.
- **Empty State:** N/A (form screen).
- **Navigation Behavior:** Pushes/replaces with `Check your inbox` on `200`; Back returns to `Log in`.

#### A4. Check your inbox
- **Figma Frame Reference:** `Check your inbox` (`36:370`)
- **UI Components:** `Top bar` (`Back` → Log in), circular `62×62` `Status icon` (`Icon / mail`), `Screen heading` ("Check your inbox", 15-min expiry notice), `Button / primary` ("Back to log in"), text link ("Try another email").
- **User Interactions:** Tap "Back to log in" or Back; tap "Try another email".
- **Required API Endpoints & Methods:** **None (local state only)**. *(Note: Deep-link target `POST /auth/reset-password` has no Figma screen — see Section 2.5 & 2.6).*
- **Request / Response Models:** None.
- **Loading / Error / Empty States:** None (static confirmation view).
- **Navigation Behavior:** "Back to log in" / Back pops to `Log in`; "Try another email" returns to `Forgot password`.

---

### Feature B: Shop & Product Discovery (`features/shop`)

#### B1. Shop (Home)
- **Figma Frame Reference:** `Shop` (`34:5`), `02 Shop Home` (`5:239`)
- **UI Components:** `Top bar` (`Brand / Wordmark` + `Account / Avatar`), `Marketplace hero` (`Photo hero` + 38% `#294438` overlay + copy), `Search products` tappable search bar (`34:29`), `Catalog controls` ("Latest listings" + `Sort` dropdown trigger `Newest`), 2-column grid of `Shop / Product card` (`33:136`), 4-tab `Bottom navigation` (`Shop` active).
- **User Interactions:** Pull-to-refresh / paginate; tap `Account / Avatar`; tap `Search products` bar; tap `Sort` (`Newest`); tap any `Shop / Product card`; switch bottom nav tabs.
- **Required API Endpoints & Methods:**
  1. `GET /products/shop?page=&limit=&sort=` *(Public — returns in-stock listings)*
  2. `GET {{serverUrl}}/uploads/products/...` *(via image loader for each `ProductModel.imagePath`)*
  3. *(Conditional if authenticated)* `GET /auth/me` (or cached `UserModel` from login) to populate `Account / Avatar` initial.
- **Request Models:** Query parameters (`page`, `limit`, `sort`).
- **Response Models:** `ApiResponseModel<List<ProductModel>>` + `PaginationMetaModel`.
- **Loading State:** *(Not in Figma)* Grid shimmer/skeleton cards on initial load; bottom loader on pagination.
- **Success State:** Renders 2-column grid of in-stock products (`stock > 0`), sorted by `newest` (or chosen sort).
- **Error State:** *(Not in Figma)* Error banner/retry button if `GET /products/shop` fails; image placeholder (`Color/sand`) on failed image load.
- **Empty State:** *(Not in Figma)* Empty catalog message if `data` is empty.
- **Navigation Behavior:** Root tab 0 of `BuyerHomeScreen` (`/buyer/home`, `[AuthMiddleware(), RoleMiddleware(allowedRoles: {UserRole.buyer})]`). Search bar pushes `/buyer/shop/search`; Sort trigger opens `ShopSortSheet` (with client-side sort fallback); Product card pushes `/buyer/shop/product`; Avatar switches to `Profile` tab (supports `LogoutUseCase`). *(Implemented in `lib/features/buyer/home/`).*

#### B2. Shop · Search
- **Figma Frame Reference:** `Shop · Search results` (`34:85`), `Shop · No matches` (`34:136`)
- **UI Components:** `Top bar` (`Back` → Shop), `Screen heading` ("Search"), active `Search products` input field, result count text (`"1 result for \"ceramic\""`), 2-column `Shop / Product card` grid OR `Search empty state` (`62×62` search circle, "No products found", `Button / secondary` "Clear search"), 4-tab `Bottom navigation`.
- **User Interactions:** Type search query (debounced or submit); tap "Clear search"; tap a product card; tap Back.
- **Required API Endpoints & Methods:**
  - `GET /products/shop?page=1&limit=10&search=<query>` + `GET {{serverUrl}}{{product.image}}`
  - *(Note: Because live Vercel server currently ignores `search`, implement client-side substring filtering fallback over fetched shop products if server returns unfiltered items.)*
- **Request Models:** Query parameters (`page`, `limit`, `search`).
- **Response Models:** `ApiResponseModel<List<ProductModel>>` + `PaginationMetaModel`.
- **Loading State:** *(Not in Figma)* Search results skeleton/spinner while querying.
- **Success State (`34:85`):** Displays `"<N> result(s) for \"<query>\""` and matching 2-column product grid.
- **Error State:** *(Not in Figma)* Inline retry card on network failure.
- **Empty State (`34:136`):** Explicitly designed `"No products found"` + `"Clear search"` CTA which clears input and restores all listings.
- **Navigation Behavior:** Product card pushes `Product Detail`; Back returns to `Shop`.

#### B3. Shop · Sort Options & Sorted Catalog
- **Figma Frame Reference:** `Shop · Sort options` (`37:819`), `Shop · Price low to high` (`37:671`), `Shop · Price high to low` (`37:745`)
- **UI Components:**
  - Picker (`37:819`): `Top bar` (`Back` → Shop), `Screen heading` ("Sort listings"), 3 option cards (`Newest`, `Price: low to high`, `Price: high to low`) with trailing `Icon / check` (active) or `Icon / right` (inactive), `Bottom navigation`.
  - Sorted view (`37:671`, `37:745`): `Top bar` (`Back` + `Account / Avatar`), `Search products`, `Sort catalog` ("All listings" + active sort label), 2-column product grid, `Bottom navigation`.
- **User Interactions:** Tap a sort option row; tap Back.
- **Required API Endpoints & Methods:**
  - Picker (`37:819`): **Local state only** (updates selected sort option).
  - Sorted Catalog (`37:671`, `37:745`): `GET /products/shop?page=1&limit=10&sort=<newest|price_asc|price_desc>` + `GET {{serverUrl}}{{product.image}}` *(with client-side sort fallback when Vercel ignores `sort`)*.
- **Request / Response Models:** Query `sort`; `ApiResponseModel<List<ProductModel>>`.
- **Loading / Error / Empty States:** Same as `Shop` (`B1`).
- **Navigation Behavior:** Selecting an option returns to `Shop` (or opens sorted catalog view) and triggers reload/re-sort.

#### B4. Product Detail
- **Figma Frame Reference:** `Coffee mug · 1 item` (`34:189`), `Coffee mug · 2 items` (`34:236`), `Ceramic vase` (`34:283`), `Wireless headphones` (`37:877`), `Desk lamp` (`37:918`), `02 Product Detail` (`5:297`)
- **UI Components:** `Top bar` (`Back` → Shop + `Account / Avatar`), hero product photo (`354×352`, `r=20`), product name (`34px` Bold), price (`22px` Bold Forest), stock pill (`"<N> in stock"`), divider, `Quantity control` stepper (`-`, qty, `+`), Stripe security notice (`Icon / lock` + `"Pay securely with Stripe"`), sticky `Purchase actions` bottom bar (`Total · USD` + calculated total + `Button / primary` `"Continue to checkout"`).
- **User Interactions:** Tap `-` / `+` to adjust quantity (`1 .. min(stock, 100)`); tap `"Continue to checkout"`; tap Back; tap Avatar.
- **Required API Endpoints & Methods:**
  - `GET /products/shop?id={{productId}}` + `GET {{serverUrl}}{{product.image}}` *(Public lookup for latest stock/price; note: live Vercel ignores `?id=`, so pass `ProductModel` via GetX route arguments AND filter `data` by `_id` when refreshing from `/products/shop`! **Do NOT call `GET /products/{id}`**, which is owner-only and returns `404` for buyers.)*
- **Request Models:** Query `id` (`productId`).
- **Response Models:** `ApiResponseModel<List<ProductModel>>`.
- **Loading State:** *(Not in Figma)* Shimmer/loader if opened via deep link without route args; button guard while checking stock.
- **Success State:** Displays product photo, price, stock badge, stepper (`1..min(stock, 100)`), live total (`unitPrice × quantity`).
- **Error State:** *(Not in Figma)* Unavailable/removed product notice if `id` lookup returns empty list or product is out of stock (`stock == 0`).
- **Empty State:** Product unavailable / sold out fallback.
- **Navigation Behavior:** `"Continue to checkout"` requires authentication (if unauthenticated, prompt/redirect to `Log in`; otherwise pushes `Checkout` with `ProductModel` + selected `quantity`).

---

### Feature C: Checkout & Payment (`features/orders` / `features/checkout`)

#### C1. Checkout (Order Review & Creation)
- **Figma Frame Reference:** `Checkout · 1 item` (`34:372`), `Checkout · 2 items` (`34:330`), `Checkout · Ceramic vase` (`34:414`), `Checkout · Wireless headphones` (`37:959`), `Checkout · Desk lamp` (`37:1001`), `02 Order Created — Checkout` (`5:334`)
- **UI Components:** `Top bar` (`Back` → Product), `Screen heading` ("Checkout" + reservation notice), `Order summary` card (`Item`, `Unit price`, `Quantity`, `Total`), `Payment window` card (`Icon / clock` + "Complete your payment within 30 minutes."), `Button / primary` ("Pay with Stripe"), `Button / secondary` ("Back to orders").
- **User Interactions:** Tap `"Pay with Stripe"`; tap `"Back to orders"`; tap Back.
- **Required API Endpoints & Methods:** `POST /orders` *(Bearer Token required)* → creates `PENDING` order and returns Stripe `checkoutUrl`.
- **Request Model:** `CreateOrderRequestModel` (`productId`, `quantity`).
- **Response Model:** `ApiResponseModel<OrderModel>` (`_id`, `status: "PENDING"`, `checkoutUrl`, `checkoutExpiresAt`, `totalAmount`, etc.).
- **Loading State:** *(Not in Figma)* Disable "Pay with Stripe" with loading indicator while `POST /orders` creates Stripe session.
- **Success State:** Opens returned `checkoutUrl` (external browser / custom tab / WebView) and transitions in-app route to `Payment · Confirming` (`34:830`).
- **Error State:** *(Not in Figma)* Handle `401` (session expired → refresh/re-login), `400`/`404` (insufficient stock / product unavailable), and failure to launch `checkoutUrl`.
- **Empty State:** N/A.
- **Navigation Behavior:** Launches Stripe Checkout URL; `"Back to orders"` navigates to `My orders` tab; Back pops to `Product Detail`.

#### C2. Payment Outcome (`Confirming`, `Paid`, `Cancelled`, `Failed`)
- **Figma Frame Reference:** `Payment · Confirming` (`34:830`), `Payment · Paid` (`34:858`), `Payment · Cancelled` (`34:885`), `Payment · Failed` (`34:912`), `02 Payment Success + Cancel` (`5:475`)
- **UI Components:** `Top bar` (`Back` → My orders), `Payment state` centered block (`62×62` `Status icon` with Clock/Check/Close + `34px` title + description), `Button / primary` ("Go to orders"), `Button / secondary` ("Back to shop").
- **User Interactions:** Return from Stripe checkout / app resume; tap "Go to orders"; tap "Back to shop"; tap Back.
- **Required API Endpoints & Methods:**
  - `GET /orders/{{orderId}}` *(Bearer Token — polled / re-fetched on app resume to verify whether Stripe webhook moved status from `PENDING` → `PAID`, `FAILED`, or `EXPIRED`)*
  - *(Figma `5:123` also notes public backend callback URLs `GET /payments/success` and `GET /payments/cancel` — these are Stripe redirect landing endpoints handled by web/deep-link return, absent from Postman collection).*
- **Request Models:** Path parameter `orderId`.
- **Response Models:** `ApiResponseModel<OrderModel>`.
- **Loading State (`34:830`):** Explicitly designed `"Confirming payment"` screen (`Icon / clock`, *"Your order will update once Stripe confirms the payment."*).
- **Success State (`34:858`):** `"Payment received"` (`Icon / check`) when `order.status == "PAID"`.
- **Error / Cancelled States:** `"Payment cancelled"` (`34:885`) when user returns via Stripe cancel URL (`status == "PENDING"` / `"EXPIRED"`), and `"Payment not completed"` (`34:912`) when `status == "FAILED"`.
- **Empty State:** N/A.
- **Navigation Behavior:** `"Go to orders"` / Back switches to `Orders` tab (`My orders`); `"Back to shop"` switches to `Shop` tab (`Get.offAllNamed` to User Shell).

---

### Feature D: Orders (`features/orders`)

#### D1. My orders
- **Figma Frame Reference:** `My orders` (`34:456`), `My orders · Pending filter` (`34:532`), `My orders · Paid` (`37:1043`), `My orders · Expired` (`37:1100`), `02 My Orders` (`5:380`)
- **UI Components:** `Top bar` (`Brand / Wordmark` + `Account / Avatar`), `Screen heading` ("My orders"), `Order filters` pill row (`All`, `Pending`, `Paid`, `Expired`), list of `Orders / Order row` (`33:148`) + `Order status / *` badge (`33:128–134`), 4-tab `Bottom navigation` (`Orders` active).
- **User Interactions:** Tap status filter pills; pull-to-refresh / paginate; tap an order row; tap Avatar; switch bottom nav tabs.
- **Required API Endpoints & Methods:**
  - `GET /orders?page=&limit=&status=` *(Bearer Token — note: live Vercel server ignores `status`, so apply client-side status filtering fallback; also note `Failed` has no filter chip in Figma despite appearing in `All`)*.
- **Request Models:** Query parameters (`page`, `limit`, `status`).
- **Response Models:** `ApiResponseModel<List<OrderModel>>` + `PaginationMetaModel`.
- **Loading State:** *(Not in Figma)* List skeleton cards during initial load / filter refresh.
- **Success State:** Renders paginated list of user's orders with status chips (`Paid`, `Pending`, `Expired`, `Failed`).
- **Error State:** *(Not in Figma)* Retry banner on `401`/network error.
- **Empty State:** *(Not in Figma)* Empty orders message when user has 0 orders or 0 orders match selected status filter.
- **Navigation Behavior:** Root tab 1 of User Shell. Tapping an order pushes `Order details` (`OrderModel` / `orderId`).

#### D2. Order details
- **Figma Frame Reference:** `Order · Paid` (`34:590`), `Order · Pending` (`34:646`), `Order · Expired` (`34:707`), `Order · Failed` (`34:768`), `02 Order Detail` (`5:426`)
- **UI Components:** `Top bar` (`Back` → My orders), `Screen heading` ("Order details"), `Order heading` (`Order #<shortId>` + `Order status` badge), `Order summary` card (`Product`, `Quantity`, `Total`, `Placed`), conditional `Payment status / instructions` card (for `Pending`, `Expired`, `Failed`), conditional CTA (`"Resume checkout"` for `Pending` when `canResumeCheckout`; `"Back to shop"` for `Expired` / `Failed`; none for `Paid`), 4-tab `Bottom navigation`.
- **User Interactions:** Tap `"Resume checkout"` (opens `order.checkoutUrl`); tap `"Back to shop"`; tap Back.
- **Required API Endpoints & Methods:** `GET /orders/{{orderId}}` *(Bearer Token, owner only)*.
- **Request Models:** Path parameter `orderId`.
- **Response Models:** `ApiResponseModel<OrderModel>`.
- **Loading State:** *(Not in Figma)* Skeleton/spinner when fetching latest order state.
- **Success State:** Renders 4 status variants (`PAID`, `PENDING`, `EXPIRED`, `FAILED`). Computes `canResumeCheckout` fallback if omitted by live API (`status == PENDING && checkoutUrl != null && checkoutExpiresAt > now`).
- **Error State:** *(Not in Figma)* Handle `404 ORDER_NOT_FOUND` or network errors; fallback if `checkoutUrl` cannot be launched.
- **Empty State:** N/A.
- **Navigation Behavior:** `"Resume checkout"` launches `checkoutUrl` (then `Payment · Confirming`); `"Back to shop"` jumps to `Shop` tab; Back pops to `My orders`.

---

### Feature E: Sell / Seller Inventory (`features/sell`)

#### E1. Sell (Seller Hub)
- **Figma Frame Reference:** `Sell` (`36:585`), `03 Seller Dashboard` (`5:517`)
- **UI Components:** `Top bar` (`Brand / Wordmark` + `Account / Avatar`), `Screen heading` ("Sell"), `Button / primary` ("Create a listing"), `Button / secondary` ("View my listings"), divider, `Inventory` 2 KPI cards (`In stock` count, `Low stock` count), `Recent listings` list of `Seller / Product row` (`33:142`), 4-tab `Bottom navigation` (`Sell` active).
- **User Interactions:** Tap "Create a listing"; tap "View my listings"; tap `In stock` or `Low stock` KPI card; tap a recent listing row; tap Avatar.
- **Required API Endpoints & Methods:** *(Multiple APIs)*
  1. `GET /products?page=1&limit=10` (for `Recent listings` & total count; and if live server ignores `inventory`, compute `In stock` (`stock > 0`) and `Low stock` (`1 <= stock <= 10`) from full owned products or via `inventory=available` & `inventory=low` `meta.total` per Postman `My listings` note).
  2. `GET /products?page=1&limit=1&inventory=available` *(documented for `meta.total` "In stock" count)*
  3. `GET /products?page=1&limit=1&inventory=low` *(documented for `meta.total` "Low stock" count)*
  4. `GET {{serverUrl}}{{product.image}}` *(thumbnails)*
- **Request Models:** Query parameters (`page`, `limit`, `inventory`).
- **Response Models:** `ApiResponseModel<List<ProductModel>>` + `PaginationMetaModel`.
- **Loading State:** *(Not in Figma)* Shimmer placeholders for KPI cards and recent listing rows.
- **Success State:** Displays `In stock` & `Low stock` counts + recent seller listings.
- **Error State:** *(Not in Figma)* Error banner with retry.
- **Empty State:** *(Not in Figma)* `0` counts + empty prompt to create first listing when seller has 0 products.
- **Navigation Behavior:** Root tab 2 of User Shell. `"Create a listing"` pushes `Create a listing`; `"View my listings"` / KPI cards push `My listings` (pre-filtered if Low stock tapped); tapping a product row pushes `Edit listing`.

#### E2. My listings
- **Figma Frame Reference:** `My listings` (`36:664`), `My listings · Low stock` (`36:733`), `My listings · Published` (`45:962`), `03 My Products` (`5:574`)
- **UI Components:** `Top bar` (`Back` → Sell + `Account / Avatar`), `Screen heading` ("My listings"), `Inventory filter` pills (`All`, `Low stock`), `Owned listings` list of `Seller / Product row` (`33:142`), `Button / primary` ("Create a listing"), 4-tab `Bottom navigation` (`Sell` active).
- **User Interactions:** Toggle `All` / `Low stock` filter pills; tap product row; tap "Create a listing"; tap Back; paginate.
- **Required API Endpoints & Methods:** `GET /products?page=&limit=&inventory=` *(Bearer Token, owner's products)* + `GET {{serverUrl}}{{product.image}}`. *(Note: Live Vercel ignores `inventory=low`, so apply client-side `1 <= stock <= 10` filter fallback.)*
- **Request Models:** Query parameters (`page`, `limit`, `inventory`).
- **Response Models:** `ApiResponseModel<List<ProductModel>>` + `PaginationMetaModel`.
- **Loading / Error / Empty States:** *(Not in Figma)* List skeleton, retry banner, and empty listings / no low-stock items state.
- **Navigation Behavior:** Product row pushes `Edit listing`; `"Create a listing"` pushes `Create a listing`; Back pops to `Sell`.

#### E3. Create a listing
- **Figma Frame Reference:** `Create a listing` (`36:789`), `Create a listing · Ready to publish` (`45:935`), `03 Add Product` (`5:631`)
- **UI Components:** `Top bar` (`Back`), `Screen heading` ("Create a listing"), `Form / Text input` ×3 (`Product name`, `Price (USD)`, `Stock quantity`), `Upload product photo` card (`Icon / upload`, "Choose a photo", "JPG, PNG, WebP or GIF · up to 2 MB"), `Button / primary` ("Publish listing"), `Button / secondary` ("Cancel").
- **User Interactions:** Enter name/price/stock; pick product photo from gallery/camera; tap "Publish listing"; tap "Cancel" / Back.
- **Required API Endpoints & Methods:** `POST /products` *(Bearer Token, `multipart/form-data`)*.
- **Request Model:** `CreateProductRequestModel` (`name`, `price`, `stock`, `image` file).
- **Response Model:** `ApiResponseModel<ProductModel>` (`201 Created`).
- **Loading State:** *(Not in Figma)* Upload progress / spinner on "Publish listing".
- **Disabled State (`36:789`):** Explicitly designed (`opacity: 0.42` on "Publish listing") until all required fields + image are valid (`45:935`).
- **Success State:** Refreshes `Sell` / `My listings` and navigates to `My listings · Published` (`45:962`).
- **Error State:** *(Not in Figma)* File size (>2 MB) / type validation, negative price/stock validation (`BRAND — 04` `#B5532F` error state), and server upload errors.
- **Empty State:** N/A (form).
- **Navigation Behavior:** Success replaces/pops back to `My listings`; "Cancel" / Back pops.

#### E4. Edit listing
- **Figma Frame Reference:** `Edit listing · Coffee mug` (`36:833`), `Edit listing · Desk lamp` (`36:876`), `Edit listing · Ceramic vase` (`46:1074`), `03 Edit Product + Delete Confirm` (`5:663`)
- **UI Components:** `Top bar` (`Back` → My listings), `Screen heading` ("Edit product"), `Form / Text input` ×3 (`Product name`, `Price (USD)`, `Stock quantity`), `Current product photo` card (`58×58` thumbnail + "Choose a new photo to replace it"), `Button / primary` ("Save changes"), `Button / secondary` ("Delete product").
- **User Interactions:** Modify name/price/stock; optionally pick replacement photo; tap "Save changes"; tap "Delete product"; tap Back.
- **Required API Endpoints & Methods:**
  1. `GET /products/{{productId}}` *(Bearer Token, owner only — fetch fresh product details if not passed or to verify latest stock)*
  2. `GET {{serverUrl}}{{product.image}}` *(current thumbnail)*
  3. `PATCH /products/{{productId}}` *(Bearer Token, `multipart/form-data` — send modified fields and optional `image`)*
- **Request Model:** `UpdateProductRequestModel` (`name?`, `price?`, `stock?`, `image?`).
- **Response Model:** `ApiResponseModel<ProductModel>`.
- **Loading / Error / Empty States:** *(Not in Figma)* Loading state when fetching/saving; validation errors (`#B5532F` border); `404 PRODUCT_NOT_FOUND` handling.
- **Success State:** Updates local listing state in `Sell` / `My listings` and pops back.
- **Navigation Behavior:** `"Delete product"` pushes `Delete product confirmation`; `"Save changes"` pops back to `My listings`.

#### E5. Delete product confirmation
- **Figma Frame Reference:** `Delete product confirmation` (`36:1221`), `Delete desk lamp confirmation` (`36:1248`), `Delete listing · Ceramic vase` (`46:1101`)
- **UI Components:** `Top bar` (`Back`), centered `62×62` `Status icon` (`Icon / close`), title ("Delete this product?"), warning copy (product removed from shop; existing orders keep item), `Button / danger` ("Delete product"), `Button / secondary` ("Go back").
- **User Interactions:** Tap "Delete product" (destructive); tap "Go back" / Back.
- **Required API Endpoints & Methods:** `DELETE /products/{{productId}}` *(Bearer Token, owner only)*.
- **Request Models:** Path parameter `productId`.
- **Response Models:** `ApiResponseModel<dynamic>` (`200 OK`).
- **Loading / Error / Empty States:** *(Not in Figma)* Disable buttons + spinner during `DELETE`; snackbar/dialog if delete fails (`404`/network).
- **Success State:** Removes product from `My listings` & `Sell` controllers and navigates back to `My listings`.
- **Navigation Behavior:** "Go back" / Back pops to `Edit listing`; success pops back to `My listings` (2 levels).

---

### Feature F: Profile & Account Settings (`features/profile`)

#### F1. Profile (User Account)
- **Figma Frame Reference:** `Profile` (`36:398`)
- **UI Components:** `Top bar` (`Brand / Wordmark`), `Screen heading` ("Your account"), `Account details` card (`Account / Avatar` + Name + Email), `Account settings` rows (`Edit name`, `Change password`, `Sell on Bazaarly`), `Button / secondary` ("Log out"), 4-tab `Bottom navigation` (`Profile` active).
- **User Interactions:** Tap "Edit name"; tap "Change password"; tap "Sell on Bazaarly"; tap "Log out"; switch bottom nav tabs.
- **Required API Endpoints & Methods:**
  1. `GET /auth/me` *(Bearer Token — refresh user profile)*
  2. `POST /auth/logout` *(Bearer Token — when tapping "Log out"; revokes all tokens on every device)*
- **Request Models:** None.
- **Response Models:** `ApiResponseModel<UserModel>` (`GET /auth/me`); `ApiResponseModel<dynamic>` (`POST /auth/logout`).
- **Loading / Error / Empty States:** *(Not in Figma)* Profile skeleton while loading; spinner during logout; even if logout API fails due to expired token, clear local tokens.
- **Success State:** Displays user name, email, avatar initial; logout clears secure storage and redirects to `Log in`.
- **Navigation Behavior:** Root tab 3 of User Shell. `"Edit name"` pushes `Edit name`; `"Change password"` pushes `Change password`; `"Sell on Bazaarly"` switches to `Sell` tab; `"Log out"` clears session and `Get.offAllNamed('/login')`.

#### F2. Edit name
- **Figma Frame Reference:** `Edit name` (`36:463`), `Admin profile · Edit name` (`46:1120`)
- **UI Components:** `Top bar` (`Back` → Account), `Screen heading` ("Edit your name"), `Form / Text input` (`Full name`), `Button / primary` ("Save changes").
- **User Interactions:** Edit name text; tap "Save changes"; tap Back.
- **Required API Endpoints & Methods:** `PATCH /auth/me` *(Bearer Token)*.
- **Request Model:** `UpdateProfileRequestModel` (`name`).
- **Response Model:** `ApiResponseModel<UserModel>` (expected updated user).
- **Loading / Error / Empty States:** *(Not in Figma)* Disable button + spinner while saving; disable/validate empty or unchanged name; show API error.
- **Success State:** Updates stored `UserModel` in auth/profile controller and pops back to `Profile` / `Admin profile`.
- **Navigation Behavior:** Pops back on save or Back tap.

#### F3. Change password
- **Figma Frame Reference:** `Change password` (`36:489`), `Admin profile · Change password` (`46:1137`)
- **UI Components:** `Top bar` (`Back` → Account), `Screen heading` ("Change password", min 6 chars), `Form / Text input` ×2 (`Current password`, `New password`), `Button / primary` ("Save password").
- **User Interactions:** Enter current & new password; tap "Save password"; tap Back.
- **Required API Endpoints & Methods:** `PATCH /auth/change-password` *(Bearer Token)*.
- **Request Model:** `ChangePasswordRequestModel` (`currentPassword`, `newPassword`).
- **Response Model:** `ApiResponseModel<AuthTokensModel>` (`accessToken`, `refreshToken` — old tokens are revoked globally!).
- **Loading / Error / Empty States:** *(Not in Figma)* Spinner during save; validation (`newPassword.length >= 6`); `400`/`401` wrong current password error.
- **Success State:** **Must overwrite stored `accessToken` and `refreshToken` with the newly returned pair** so the session stays authenticated, then pop back with confirmation toast.
- **Navigation Behavior:** Pops back to `Profile` / `Admin profile`.

---

### Feature G: Admin User Management (`features/admin`)

#### G1. Admin dashboard
- **Figma Frame Reference:** `Admin dashboard` (`36:920`), `04 Admin Dashboard` (`5:708`)
- **UI Components:** `Top bar` (`Brand / Wordmark` + `Account / Avatar`), `Screen heading` ("Admin dashboard"), `Account metrics` 2 KPI cards (`All accounts`, `Admins`), `User section` header ("Recent users" + `"View all"` link), 3 `Admin / User row` items (`33:151`), 3-tab `Bottom navigation` (`Dashboard`, `Users`, `Profile`).
- **User Interactions:** Tap `"View all"`; tap a recent user row; tap Avatar; switch Admin bottom nav tabs.
- **Required API Endpoints & Methods:** *(Multiple APIs, Admin Bearer Token required)*
  1. `GET /users?page=1&limit=10` (provides `meta.total` for `All accounts` + `data` for `Recent users`)
  2. `GET /users?page=1&limit=1&role=admin` (provides `meta.total` for `Admins` KPI card — verified working on live Vercel server!)
- **Request Models:** Query parameters (`page`, `limit`, `role`).
- **Response Models:** `ApiResponseModel<List<UserModel>>` + `PaginationMetaModel`.
- **Loading / Error / Empty States:** *(Not in Figma)* Shimmer for KPI cards + rows; `403` guard if non-admin; retry banner.
- **Navigation Behavior:** Root tab 0 of `SellerDashboardScreen` (`/seller/dashboard`, `[AuthMiddleware(), RoleMiddleware(allowedRoles: {UserRole.seller})]`). `"View all"` switches to `Users` tab; tapping a user row pushes `/seller/user-detail`; Avatar switches to `Profile` tab (supports `LogoutUseCase`). *(Implemented in `lib/features/seller/dashboard/` using `GET /users` + `GET /users?role=admin`).*

#### G2. Users
- **Figma Frame Reference:** `Users` (`36:989`), `Users · Admin filter` (`36:1056`), `04 Users` (`5:767`)
- **UI Components:** `Top bar` (`Brand / Wordmark` + `Account / Avatar`), `Screen heading` ("Users"), `Search` bar ("Search by name or email"), `Role filters` pills (`All`, `Admins`), `User list` of `Admin / User row` (`33:151`), 3-tab `Bottom navigation` (`Users` active).
- **User Interactions:** Type search query; toggle `All` / `Admins` filter chips; tap user row; paginate; switch tabs.
- **Required API Endpoints & Methods:** `GET /users?page=&limit=&role=&search=` *(Admin Bearer Token — note: live Vercel supports `role=admin`, ignores `search`, so apply client-side name/email search fallback)*.
- **Request Models:** Query parameters (`page`, `limit`, `role`, `search`).
- **Response Models:** `ApiResponseModel<List<UserModel>>` + `PaginationMetaModel`.
- **Loading / Error / Empty States:** *(Not in Figma)* List skeleton, retry banner, empty search/filter state.
- **Navigation Behavior:** Root tab 1 of Admin Shell. Tapping a user row pushes `User details`.

#### G3. User details
- **Figma Frame Reference:** `User details` (`36:1113`), `04 User Detail — Role Change + Delete` (`5:830`)
- **UI Components:** `Top bar` (`Back` → Users), `Screen heading` ("User details"), `User profile` card (`Account / Avatar`, Name, Email), `Account data` card (`Role`, `Joined`), `Button / primary` ("Change role"), `Button / secondary` ("Delete account"), 3-tab `Bottom navigation` (`Users` active).
- **User Interactions:** Tap "Change role"; tap "Delete account"; tap Back.
- **Required API Endpoints & Methods:** `GET /users/{{userId}}` *(Admin Bearer Token)*.
- **Request Models:** Path parameter `userId`.
- **Response Models:** `ApiResponseModel<UserModel>`.
- **Loading / Error / Empty States:** *(Not in Figma)* Loading state if fetched fresh; `404`/network error handling; self-guard UI (disable or warn when viewing own admin account, since API returns `400` on self-role-change or self-delete).
- **Navigation Behavior:** `"Change role"` pushes `Change account role`; `"Delete account"` pushes `Delete account confirmation`; Back pops to `Users`.

#### G4. Change account role
- **Figma Frame Reference:** `Change account role` (`36:1167`)
- **UI Components:** `Top bar` (`Back` → User details), `Screen heading` ("Change role", target user name), `Available roles` option rows (`User` / `Admin` with `Icon / check` on selected vs `Icon / right`), `Button / primary` ("Continue").
- **User Interactions:** Select `User` or `Admin`; tap "Continue"; tap Back.
- **Required API Endpoints & Methods:** **None (local state only)** — holds selected target role before confirmation screen.
- **Request / Response Models:** None.
- **Navigation Behavior:** `"Continue"` pushes `Confirm account role change` with `user` + `selectedRole`; Back pops to `User details`.

#### G5. Confirm account role change
- **Figma Frame Reference:** `Confirm account role change` (`36:1275`)
- **UI Components:** `Top bar` (`Back` → Change role), `Screen heading` ("Grant admin access?" / role change summary), `Button / primary` ("Confirm role change"), `Button / secondary` ("Go back").
- **User Interactions:** Tap "Confirm role change"; tap "Go back" / Back.
- **Required API Endpoints & Methods:** `PATCH /users/{{userId}}/role` *(Admin Bearer Token)*.
- **Request Model:** `UpdateUserRoleRequestModel` (`role`: `"admin"` | `"user"`).
- **Response Model:** `ApiResponseModel<UserModel>` (`200 OK`).
- **Loading / Error / Empty States:** *(Not in Figma)* Spinner during `PATCH`; handle `400` ("cannot change your own role") / `403` / `404`.
- **Success State:** Updates user role in `Users` / `Admin dashboard` / `User details` and pops back to `User details` (or `Users`).
- **Navigation Behavior:** Success pops back to `User details`; "Go back" pops to `Change account role`.

#### G6. Delete account confirmation
- **Figma Frame Reference:** `Delete account confirmation` (`36:1299`)
- **UI Components:** `Top bar` (`Back`), centered `62×62` `Status icon` (`Icon / close`), title ("Delete this account?"), warning copy (tasks & products removed; orders kept), `Button / danger` ("Delete account"), `Button / secondary` ("Go back").
- **User Interactions:** Tap "Delete account"; tap "Go back" / Back.
- **Required API Endpoints & Methods:** `DELETE /users/{{userId}}` *(Admin Bearer Token)*.
- **Request Models:** Path parameter `userId`.
- **Response Models:** `ApiResponseModel<dynamic>` (`200 OK`).
- **Loading / Error / Empty States:** *(Not in Figma)* Spinner during `DELETE`; handle `400` ("cannot delete yourself") / `403` / `404`.
- **Success State:** Removes user from `Users` & updates `Admin dashboard` counts; pops back to `Users`.
- **Navigation Behavior:** Success pops back to `Users` (2 levels); "Go back" pops to `User details`.

#### G7. Admin profile
- **Figma Frame Reference:** `Admin profile` (`36:520`), `Admin profile · Edit name` (`46:1120`), `Admin profile · Change password` (`46:1137`)
- **UI Components:** Same as `Profile` (`36:398`), except 3rd settings row is `"Admin workspace"` ("Manage user accounts") and bottom nav is the 3-tab Admin bar (`Dashboard`, `Users`, `Profile` active).
- **User Interactions & APIs:** Same as `F1` (`GET /auth/me`, `POST /auth/logout`), `F2` (`PATCH /auth/me`), and `F3` (`PATCH /auth/change-password`).
- **Navigation Behavior:** `"Admin workspace"` switches to `Dashboard` tab; `"Edit name"` / `"Change password"` push shared profile edit screens; `"Log out"` clears session and goes to `Log in`.

---

## 2. Cross-Cutting Correlation Analysis

### 2.1 Screens Requiring Multiple APIs
1. **`Shop` (`34:5`) & `Shop · Search` (`34:85`) & `Product Detail` (`34:189`):** `GET /products/shop` + `GET {{serverUrl}}/uploads/products/...` (images) + optional `GET /auth/me` (if logged-in avatar not yet cached).
2. **`Sell` (`36:585`):** `GET /products` (recent listings) + `GET /products?inventory=available` (`In stock` `meta.total`) + `GET /products?inventory=low` (`Low stock` `meta.total`) + `GET {{serverUrl}}/uploads/products/...`.
3. **`Edit listing` (`36:833`):** `GET /products/{id}` (fresh listing data) + `GET {{serverUrl}}/uploads/products/...` (current photo) + `PATCH /products/{id}` (save updates).
4. **`Profile` (`36:398`) & `Admin profile` (`36:520`):** `GET /auth/me` (view/refresh) + `POST /auth/logout` (sign out).
5. **`Admin dashboard` (`36:920`):** `GET /users?page=1&limit=10` (`All accounts` total + recent users) + `GET /users?page=1&limit=1&role=admin` (`Admins` total).

### 2.2 APIs Shared Across Multiple Screens
| Endpoint | Consuming Screens |
| :--- | :--- |
| `GET /products/shop` | `Shop`, `Shop · Search results`, `Shop · No matches`, `Shop · Price low/high`, `Product Detail` |
| `GET {{serverUrl}}/uploads/products/...` | `Shop`, `Shop · Search`, `Shop · Sorted`, `Product Detail`, `Sell`, `My listings`, `Edit listing` |
| `GET /auth/me` | App startup/splash session check, `Profile`, `Admin profile`, `Shop` (avatar) |
| `PATCH /auth/me` | `Edit name`, `Admin profile · Edit name` |
| `PATCH /auth/change-password` | `Change password`, `Admin profile · Change password` |
| `POST /auth/logout` | `Profile`, `Admin profile` |
| `POST /auth/refresh-token` | Global Dio auth interceptor (triggered transparently before/on `401` from any authenticated screen) |
| `GET /products` | `Sell`, `My listings`, `My listings · Low stock`, `My listings · Published` |
| `GET /orders/{id}` | `Payment · Confirming/Paid/Cancelled/Failed`, `Order · Paid/Pending/Expired/Failed` |
| `GET /users` | `Admin dashboard`, `Users`, `Users · Admin filter` |

### 2.3 Screens Requiring Local State Only (No Direct API Call)
1. **`Check your inbox` (`36:370`)** — Static confirmation screen after `Forgot password`.
2. **`Shop · Sort options` (`37:819`)** — Local selection picker; updates Shop sort state and triggers `Shop` fetch/sort on return.
3. **`Change account role` (`36:1167`)** — Local selection picker before pushing `Confirm account role change`.

### 2.4 Screens Requiring Authentication (`Authorization: Bearer <token>`)
- **Public (`noauth`):** `Log in`, `Create account`, `Forgot password`, `Check your inbox`, `Shop`, `Shop · Search`, `Shop · Sort options`, `Product Detail` *(note: tapping `"Continue to checkout"` requires auth)*.
- **Authenticated (`role == "user"` or `"admin"`):** `Checkout`, `Payment Outcome`, `My orders`, `Order details`, `Sell`, `My listings`, `Create a listing`, `Edit listing`, `Delete product confirmation`, `Profile`, `Edit name`, `Change password`.
- **Admin Only (`role == "admin"`):** `Admin dashboard`, `Users`, `User details`, `Change account role`, `Confirm account role change`, `Delete account confirmation`, `Admin profile` (+ Edit name / Change password).

### 2.5 Missing Backend Endpoints
1. **Live Server Query Filter Gaps (`marketplace-api-rouge.vercel.app`):** Backend currently ignores `search`, `sort`, `id` on `GET /products/shop`; `status` on `GET /orders`; `inventory` on `GET /products`; and `search` on `GET /users` (requires client-side fallback filtering/sorting if targeting this deployment).
2. **`canResumeCheckout` Missing in Live `GET /orders/{id}`:** Must be computed client-side as fallback.
3. **Figma-Referenced Endpoints Absent from Postman Collection:**
   - `GET /payments/success` and `GET /payments/cancel` (deep-link/redirect behavior for mobile Stripe return is not defined in Postman).
   - `Tasks*` mentioned in Figma `00 API Map + Handoff` (`5:144`) has no screens and no Postman requests.
   - Proposed PDF p.7–8 items (`GET /seller/orders`, strict seller role registration) are intentionally not implemented.
4. **Admin Registration Key Exposure:** `POST /auth/register` with `role: "admin"` requires a server-side `adminKey` (now requested from the user via `CreateAccountScreen` when `Seller` is selected, without hardcoding any secret in the app; Figma has no admin registration UI).

### 2.6 Missing Design Specifications
1. **No `Reset password` Screen:** `POST /auth/reset-password` exists in Postman, but Figma stops at `Check your inbox` (`36:370`) without a token/new-password entry screen (needed if email links deep-link into the app rather than a web page).
2. **No Splash / Session Bootstrap & Role Routing Screen:** Needed while checking stored `accessToken` / `refreshToken` and calling `GET /auth/me` on app launch.
3. **No Guest vs. Authenticated Entry Rule:** `Shop` (`34:5`) is public in API, but Figma shows a logged-in avatar `"J"`; behavior when an unauthenticated user browses `Shop` and taps `Orders`, `Sell`, `Profile`, or `"Continue to checkout"` is undesigned.
4. **Missing Loading, Empty & Error States:** No skeletons/spinners for lists/buttons, no empty states for `Shop` (0 products), `My orders`, `My listings`, or `Users`, no `0 in stock` / out-of-stock state, no network/API error banners or retry screens, and no self-protection UI for Admin self-delete/self-role-change (`400` in API).
5. **Minor UI Inconsistencies:** `Icon / eye` unused on password fields; `Failed` filter chip missing on `My orders`; `AccountAvatar` blends into `Color/oat` card background on `Profile` and `User details`; static quantity row on 2 Product Detail frames vs. stepper on others.

---

## 3. Implementation Dependency Map

### 3.1 Dependency Graph

```mermaid
flowchart TD
    Core["0. Core Infrastructure\n(Theme Tokens, Dio Client, Auth Interceptor,\nToken Storage, Env Config, ApiResponse/Error Models)"]
    Auth["1. Auth Feature\n(Login, Register, Forgot/Reset Password,\nSession Bootstrap + Role Routing)"]
    Shell["2. Role Shells & Navigation\n(User 4-Tab Shell + Admin 3-Tab Shell + GetX Routes)"]
    Profile["3. Profile Feature\n(GET/PATCH /auth/me, Change Password, Logout)"]
    Shop["4. Shop Feature\n(GET /products/shop, Search, Sort, Product Detail)"]
    Sell["5. Sell Feature\n(Sell Hub, My Listings, Create/Edit/Delete Product + Image Upload)"]
    Orders["6. Checkout & Orders Feature\n(POST /orders, Stripe Launch/Return, My Orders, Order Details)"]
    Admin["7. Admin Feature\n(Dashboard KPIs, Users List, User Details, Role Change, Delete User)"]

    Core --> Auth
    Auth --> Shell
    Shell --> Profile
    Shell --> Shop
    Shell --> Admin
    Shop --> Orders
    Sell --> Shop
    Profile --> Auth
```

### 3.2 Phased Implementation Order & Dependencies

| Phase | Module / Layer | Depends On | Deliverables / Unblocks |
| :--- | :--- | :--- | :--- |
| **Phase 0** | `core/` (Foundation) | None | Design tokens (`AppColors`, `AppTextStyles`, `AppSpacing`, `AppRadii`), `pubspec.yaml` (`get`, `dio`, `flutter_secure_storage`, `image_picker`, `url_launcher`, `flutter_svg`, `google_fonts`/bundled fonts), `DioClient` + `AuthInterceptor` (pre-emptive 30s JWT refresh & `401` retry queue), `ApiResponseModel<T>`, `PaginationMetaModel`, `ApiErrorResponseModel`, shared widgets (`PrimaryButton`, `SecondaryButton`, `DangerButton`, `AppTextField`, `StatusChip`, `AccountAvatar`, `BrandWordmark`). |
| **Phase 1** | `features/auth/` + `routes/` | Phase 0 | `UserModel`, `AuthSessionModel`, `AuthTokensModel`, `AuthRepository`, `AuthController`, `AuthBinding`, `Log in`, `Create account`, `Forgot password`, `Check your inbox`, session bootstrapper, role-based navigation guard (`user` vs `admin`). |
| **Phase 2** | Separated Role Homes (`features/buyer/home/` & `features/seller/dashboard/`) | Phase 1 | **(Implemented)** Separated `BuyerHomeScreen` (`/buyer/home`, Figma `34:5`, `GET /products/shop`, `ShopSortSheet`) and `SellerDashboardScreen` (`/seller/dashboard`, Figma `36:920`, `GET /users`), centralized `UserRole` (`buyer`/`seller`/`unknown`) & `RoleResolver`, strict `RoleMiddleware(allowedRoles)`, shared `LogoutUseCase`. |
| **Phase 3** | `features/profile/` | Phase 1, Phase 2 | Shared `ProfileController` / `ProfileRepository` powering `Profile`, `Admin profile`, `Edit name`, `Change password` (with token pair rotation), and `Logout` (global revocation + redirect). |
| **Phase 4** | `features/shop/` | Phase 0, Phase 2 | `ProductModel`, `ShopRepository`, `ShopController`, `Shop`, `Shop · Search` (with client-side fallback), `Shop · Sort`, `Product Detail` (with quantity stepper). Unblocks `Orders` & verifies `Sell` visibility. |
| **Phase 5** | `features/orders/` (Checkout + Orders) | Phase 1, Phase 4 | `OrderModel`, `OrdersRepository`, `CheckoutController`, `OrdersController`, `Checkout`, external Stripe `checkoutUrl` launcher + app-lifecycle/deep-link return to `Payment Outcome` (`Confirming` / `Paid` / `Cancelled` / `Failed`), `My orders` (with client-side filter fallback), `Order details` (`Resume checkout` fallback). |
| **Phase 6** | `features/sell/` | Phase 1, Phase 2, Phase 4 | `SellRepository` (multipart `FormData` upload), `SellController`, `Sell` hub (KPIs), `My listings` (with `Low stock` fallback), `Create a listing`, `Edit listing`, `Delete product confirmation`. Syncs changes back to `ShopController` on mutations. |
| **Phase 7** | `features/admin/` | Phase 1, Phase 2, Phase 3 | `AdminRepository`, `AdminController`, `Admin dashboard` (2-call KPI totals), `Users` (role filter + search fallback), `User details`, `Change account role`, `Confirm account role change`, `Delete account confirmation` (with self-action guard). |
