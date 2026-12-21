# API Response Models — Bazaarly API

This document records the **actual JSON response structures** observed from the documented `Bazaarly API` endpoints (`https://marketplace-api-rouge.vercel.app/api/v1`) and the exported Postman collection scripts, mapped to **proposed Dart model and entity names** for Clean Architecture.

> **Strict Accuracy Rule:** Only fields directly observed in live JSON responses or explicitly referenced in the Postman collection's JavaScript test/pre-request assertions are listed below. Endpoints whose responses were not saved in the collection and were not mutated in read-only inspection are explicitly flagged in Section 8.

---

## 1. Standard Response Envelope & Pagination

### 1.1 Standard Success Envelope (`ApiResponseModel<T>`)

**Observed JSON (Single Object):**
```json
{
  "success": true,
  "statusCode": 200,
  "message": "Current user",
  "data": { }
}
```

**Observed JSON (Paginated List):**
```json
{
  "success": true,
  "statusCode": 200,
  "message": "Shop products retrieved successfully",
  "meta": {
    "page": 1,
    "limit": 10,
    "total": 12,
    "totalPage": 2
  },
  "data": [ ]
}
```

### 1.2 Proposed Dart Models
- **`ApiResponseModel<T>`** (generic wrapper)
  - `bool success`
  - `int? statusCode` (present on all observed `200` responses; absent on observed `4xx` error responses)
  - `String message`
  - `PaginationMetaModel? meta` (present on paginated list endpoints)
  - `T? data`
- **`PaginationMetaModel`** (Domain entity: **`PaginationMeta`**)
  - `int page`
  - `int limit`
  - `int total`
  - `int totalPage` *(note singular JSON key `"totalPage"`)*

---

## 2. Error Response Structure

### 2.1 Observed Error JSON (`400`, `401`, `403`, `404`)

**`401 Unauthorized` (Missing Token — `GET /orders`):**
```json
{
  "success": false,
  "message": "You are not authorized!",
  "errorMessages": [
    {
      "path": "",
      "message": "You are not authorized!"
    }
  ],
  "errorCode": "UNAUTHORIZED",
  "errorSources": [
    {
      "type": "ApiError",
      "details": "You are not authorized!"
    }
  ]
}
```

**Other Observed `errorCode` Values:**
- `401`: `"INVALID_TOKEN"` (`"Invalid or expired token"`)
- `403`: `"FORBIDDEN"` (`"Forbidden!"`)
- `404`: `"PRODUCT_NOT_FOUND"` (`"Product not found"`)
- `404`: `"ORDER_NOT_FOUND"` (`"Order not found"`)
- `400`: `"WEBHOOK_NOT_CONFIGURED"` (`"Webhook is not configured"`)

### 2.2 Proposed Dart Models
- **`ApiErrorResponseModel`**
  - `bool success` (`false`)
  - `String message`
  - `List<ErrorMessageItemModel> errorMessages`
  - `String? errorCode`
  - `List<ErrorSourceItemModel> errorSources`
- **`ErrorMessageItemModel`**
  - `String path`
  - `String message`
- **`ErrorSourceItemModel`**
  - `String type`
  - `String details`

---

## 3. Auth & User Models

### 3.1 Auth Login Response (`POST /auth/login`)

**Observed JSON:**
```json
{
  "success": true,
  "statusCode": 200,
  "message": "Logged in successfully",
  "data": {
    "user": {
      "id": "6650f0c2a1b2c3d4e5f60703",
      "name": "Carol Both",
      "email": "carol@marketplace.demo",
      "role": "user",
      "createdAt": "2026-11-05T09:21:14.657Z"
    },
    "accessToken": "<JWT>",
    "refreshToken": "<JWT>"
  }
}
```

### 3.2 User Profile & Admin User Item (`GET /auth/me`, `GET /users`, `GET /users/{id}`)

**Observed JSON (`GET /auth/me` & `GET /users/{id}`):**
```json
{
  "id": "6650f0c2a1b2c3d4e5f60701",
  "name": "Seller A",
  "email": "seller@marketplace.demo",
  "role": "user",
  "createdAt": "2026-11-03T09:21:14.657Z"
}
```

### 3.3 Token Pair (`POST /auth/refresh-token`, `PATCH /auth/change-password`)

**Postman Script-Verified `data` Keys:**
- `data.accessToken` (`String`)
- `data.refreshToken` (`String`)
*(Full JSON envelope for these two endpoints was not saved in the collection; `Register` test script also reads `data.user.id` alongside `data.accessToken` and `data.refreshToken`.)*

### 3.4 Proposed Dart Models
- **`AuthSessionModel`** (Domain entity: **`AuthSession`**)
  - `UserModel user`
  - `String accessToken`
  - `String refreshToken`
- **`AuthTokensModel`** (Domain entity: **`AuthTokens`** — for `refresh-token` / `change-password`)
  - `String accessToken`
  - `String refreshToken`
- **`UserModel`** (Domain entity: **`UserEntity`** / **`User`**)
  - `String id` *(JSON key `"id"`, with fallback `json['id'] ?? json['_id']` per Postman pre-request script)*
  - `String name`
  - `String email`
  - `UserRole role` (`"user"` | `"admin"`)
  - `DateTime createdAt` (ISO-8601 UTC string)

---

## 4. Product Models (`Shop` & `Sell`)

### 4.1 Product Object (`GET /products/shop`, `GET /products`, `GET /products/{id}`, `POST /products`)

**Observed JSON:**
```json
{
  "_id": "6b10df989b1cf76d7f4a3c58",
  "name": "Coffee mug",
  "price": 20,
  "stock": 29,
  "image": "/uploads/products/1796267927736-6c4bfb5d3dcfc66bc49538f781bdf942.jpg",
  "user": "6650f0c2a1b2c3d4e5f60701",
  "createdAt": "2026-12-03T03:18:48.499Z",
  "updatedAt": "2026-12-04T16:10:19.713Z"
}
```

**Field Notes:**
- `price` can be integer (`20`) or decimal (`11.25`, `9.99`, `12.5`) → parse as `double` (`(json['price'] as num).toDouble()`).
- `image` is a server-relative path starting with `/uploads/products/...`; prepend `serverUrl` (`https://marketplace-api-rouge.vercel.app`) when rendering.
- `user` is the owner's user ID string (`String`).

### 4.2 Proposed Dart Models
- **`ProductModel`** (Domain entity: **`Product`**)
  - `String id` *(JSON key `"_id"`)*
  - `String name`
  - `double price`
  - `int stock`
  - `String imagePath` *(JSON key `"image"`)*
  - `String userId` *(JSON key `"user"`)*
  - `DateTime createdAt`
  - `DateTime updatedAt`
- **`ProductListResponseModel`** (`meta` + `List<ProductModel>`) — reused for both `Shop` (`GET /products/shop`) and `Sell` (`GET /products`).

---

## 5. Order Models (`Orders` & `Checkout`)

### 5.1 Order Object — All Observed Status Shapes (`GET /orders`, `GET /orders/{id}`)

**`PENDING` Status (with active Stripe URL):**
```json
{
  "_id": "6650f0c2a1b2c3d4e5f60801",
  "user": "6650f0c2a1b2c3d4e5f60702",
  "product": "6650f0c2a1b2c3d4e5f6079b",
  "productName": "Leather notebook",
  "unitPrice": 9.99,
  "quantity": 1,
  "totalAmount": 9.99,
  "currency": "usd",
  "status": "PENDING",
  "checkoutUrl": "https://checkout.stripe.com/c/pay/cs_test_demo_801",
  "checkoutExpiresAt": "2027-12-02T09:21:15.157Z",
  "stripeSessionId": "cs_test_demo_801",
  "stripePaymentIntentId": null,
  "paidAt": null,
  "createdAt": "2026-12-02T09:21:15.157Z",
  "updatedAt": "2026-12-02T09:21:15.162Z"
}
```

**`PAID` Status (Observed):**
```json
{
  "_id": "6650f0c2a1b2c3d4e5f60804",
  "user": "6650f0c2a1b2c3d4e5f60703",
  "product": "6650f0c2a1b2c3d4e5f60799",
  "productName": "Coffee mug",
  "unitPrice": 12.5,
  "quantity": 1,
  "totalAmount": 12.5,
  "currency": "usd",
  "status": "PAID",
  "checkoutUrl": null,
  "checkoutExpiresAt": "2026-11-30T09:51:15.157Z",
  "stripeSessionId": "cs_test_demo_804",
  "stripePaymentIntentId": "pi_demo_804",
  "paidAt": "2026-11-30T09:26:15.157Z",
  "createdAt": "2026-11-30T09:21:15.157Z",
  "updatedAt": "2026-12-02T09:21:15.162Z"
}
```

**`EXPIRED` / `FAILED` Statuses (Observed):**
- `checkoutUrl`: `string` (for recently expired Stripe sessions) OR `null` (for seeded `EXPIRED` / `FAILED` orders)
- `stripePaymentIntentId`: `null`
- `paidAt`: `null`

**Postman-Expected Field Absent on Live Vercel Server:**
- `canResumeCheckout` (`bool?`): Tested in Postman scripts for `POST /orders` and `GET /orders/{id}`, **not returned** by the live Vercel server on `GET /orders/{id}`.

### 5.2 Proposed Dart Models
- **`OrderModel`** (Domain entity: **`OrderEntity`** / **`Order`**)
  - `String id` *(JSON key `"_id"`)*
  - `String userId` *(JSON key `"user"`)*
  - `String productId` *(JSON key `"product"`)*
  - `String productName`
  - `double unitPrice`
  - `int quantity`
  - `double totalAmount`
  - `String currency`
  - `OrderStatus status` (`PENDING` | `PAID` | `EXPIRED` | `FAILED`)
  - `String? checkoutUrl`
  - `DateTime? checkoutExpiresAt`
  - `String? stripeSessionId`
  - `String? stripePaymentIntentId`
  - `DateTime? paidAt`
  - `bool? canResumeCheckout` *(nullable; fallback getter: `canResumeCheckout ?? (status == OrderStatus.pending && checkoutUrl != null && (checkoutExpiresAt?.isAfter(DateTime.now()) ?? false))`)*
  - `DateTime createdAt`
  - `DateTime updatedAt`

---

## 6. Request Payload Models (DTOs)

| Feature | Endpoint | Proposed Dart Request Model | Exact JSON Fields |
| :--- | :--- | :--- | :--- |
| Auth | `POST /auth/register` | `RegisterRequestModel` | `name` (`String`), `email` (`String`), `password` (`String`), `role` (`String`), `adminKey` (`String?`) |
| Auth | `POST /auth/login` | `LoginRequestModel` | `email` (`String`), `password` (`String`) |
| Auth | `POST /auth/refresh-token` | `RefreshTokenRequestModel` | `refreshToken` (`String`) |
| Auth | `POST /auth/forgot-password` | `ForgotPasswordRequestModel` | `email` (`String`) |
| Auth | `POST /auth/reset-password` | `ResetPasswordRequestModel` | `token` (`String`), `newPassword` (`String`) |
| Profile | `PATCH /auth/me` | `UpdateProfileRequestModel` | `name` (`String`) |
| Profile | `PATCH /auth/change-password` | `ChangePasswordRequestModel` | `currentPassword` (`String`), `newPassword` (`String`) |
| Orders | `POST /orders` | `CreateOrderRequestModel` | `productId` (`String`), `quantity` (`int`) |
| Sell | `POST /products` | `CreateProductRequestModel` (`FormData`) | `name` (`String`), `price` (`String`/`num`), `stock` (`String`/`int`), `image` (`MultipartFile`) |
| Sell | `PATCH /products/{id}` | `UpdateProductRequestModel` (`FormData`) | `name` (`String?`), `price` (`num?`), `stock` (`int?`), `image` (`MultipartFile?`) |
| Admin | `PATCH /users/{id}/role` | `UpdateUserRoleRequestModel` | `role` (`String`: `"user"` \| `"admin"`) |

---

## 7. Proposed Clean Architecture File-to-Model Mapping

- `core/network/models/`: `ApiResponseModel<T>`, `PaginationMetaModel`, `ApiErrorResponseModel`, `ErrorMessageItemModel`, `ErrorSourceItemModel`
- `features/auth/data/models/`: `AuthSessionModel`, `AuthTokensModel`, `UserModel`, request models (`LoginRequestModel`, `RegisterRequestModel`, `RefreshTokenRequestModel`, `ForgotPasswordRequestModel`, `ResetPasswordRequestModel`)
- `features/profile/data/models/`: reuses `UserModel` & `AuthTokensModel` + `UpdateProfileRequestModel`, `ChangePasswordRequestModel`
- `features/shop/data/models/`: `ProductModel`
- `features/sell/data/models/`: reuses `ProductModel` + `CreateProductRequestModel`, `UpdateProductRequestModel`
- `features/orders/data/models/`: `OrderModel` + `CreateOrderRequestModel`
- `features/admin/data/models/`: reuses `UserModel` + `UpdateUserRoleRequestModel`

---

## 8. Unverified / Undocumented Response Details

1. **Uninspected Mutating Endpoints (`POST`, `PATCH`, `DELETE`):** Exact `message` strings and `data` shapes for `POST /auth/register`, `POST /auth/refresh-token`, `POST /auth/forgot-password`, `POST /auth/reset-password`, `PATCH /auth/me`, `PATCH /auth/change-password`, `POST /auth/logout`, `POST /orders`, `POST /products`, `PATCH /products/{id}`, `DELETE /products/{id}`, `PATCH /users/{id}/role`, and `DELETE /users/{id}` were not saved in the exported Postman collection and were not called to avoid mutating demo server state.
2. **Validation Error Details (`400` / `422`):** Field-level `errorMessages` (`path` + `message`) on invalid form submissions were not observed because only `401`, `403`, `404`, and webhook `400` were tested read-only.
3. **`canResumeCheckout` Field Drift:** Documented in Postman test assertions on `POST /orders` and `GET /orders/{id}` (`bool`), missing in live `GET /orders/{id}` JSON.
4. **Type Variability on Numbers:** JSON numbers like `20` and `12.5` or `9.99` are serialized as JSON integers when `.00` and floats otherwise; all Dart `price`, `unitPrice`, and `totalAmount` fields must use `(json[...] as num).toDouble()`.
