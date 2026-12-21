# Postman API Inventory — Bazaarly API

- **Collection Name:** `Bazaarly API` (`_postman_id`: `5b0d3b1e-8f0a-4c52-9a52-0a00e000ace0`, Schema v2.1.0)
- **Documenter Web URL:** `https://documenter.getpostman.com/view/45891456/2sBYPwYXhx` (**HTTP 404** — unavailable; analyzed from the exported Postman collection JSON + verified live read-only responses)
- **Base API URL (`baseUrl`):** `https://marketplace-api-rouge.vercel.app/api/v1`
- **Server Root URL (`serverUrl`):** `https://marketplace-api-rouge.vercel.app`
- **Total Postman Requests Inspected:** 35 requests across 4 top-level folders (`Account`, `User app`, `Admin`, `API utilities`) covering **20 unique method+path endpoints** (plus 1 cleanup route in a test script).

---

## 1. Global Conventions & Cross-Cutting Requirements

### 1.1 Standard Headers
- **JSON Requests:** `Content-Type: application/json` (set automatically by Postman `raw` JSON body mode or explicit header).
- **Multipart File Uploads:** `Content-Type: multipart/form-data; boundary=...` (handled by Dio `FormData` for `POST /products` and `PATCH /products/{id}`).
- **Authenticated Requests:** `Authorization: Bearer <accessToken>`.
- **Stripe Webhook (Backend-only):** `Stripe-Signature: <signature>` + `Content-Type: application/json`.

### 1.2 Authentication & Token Handling Requirements
- **Auth Scheme:** JWT Bearer Access Token + Refresh Token.
- **Access Token Lifetime:** **15 minutes** (documented in collection pre-request script and `Login` description).
- **Pre-emptive Expiry Check (from Postman pre-request script):** Decodes JWT payload (`exp * 1000 < Date.now() + 30000`) and refreshes **30 seconds before expiry**.
- **Token Rotation:** `POST /auth/refresh-token` exchanges `refreshToken` for a **new `accessToken` + `refreshToken` pair**.
- **Global Revocation:**
  - `POST /auth/logout` revokes **all tokens across every device** for the user.
  - `PATCH /auth/change-password` revokes all old tokens and returns a **new `accessToken` + `refreshToken` pair**.
  - `POST /auth/reset-password` consumes the 15-minute reset token and **signs out all existing sessions**.
- **Invalid/Revoked Token Response:** HTTP `401` (`errorCode: "INVALID_TOKEN"`). Missing token returns HTTP `401` (`errorCode: "UNAUTHORIZED"`).
- **Roles:**
  - Live roles are **`user`** and **`admin`** only (`seller` is rejected).
  - A `user` account acts as both **Buyer** (`Shop`, `Orders`) and **Seller** (`Sell`), sharing one JWT (`userToken`).
  - Admin endpoints (`/users/*`) require `role == "admin"`; regular users receive HTTP `403` (`errorCode: "FORBIDDEN"`).
  - Ownership-protected endpoints (`GET /products/{id}`, `PATCH /products/{id}`, `DELETE /products/{id}`, `GET /orders/{id}`) return HTTP `404` (`PRODUCT_NOT_FOUND` / `ORDER_NOT_FOUND`), **not `403`**, when accessed by a non-owner.

### 1.3 Pagination Requirements
Paginated list endpoints (`GET /products/shop`, `GET /products`, `GET /orders`, `GET /users`) share the following pattern:
- **Query Params:** `page` (default `1` in collection), `limit` (default `10` in collection).
- **Response `meta` Object (observed live):**
  ```json
  {
    "page": 1,
    "limit": 10,
    "total": 12,
    "totalPage": 2
  }
  ```
  > Note the singular field name **`totalPage`** (not `totalPages`).

### 1.4 File Upload Requirements
- Used on `POST /products` (required `image` field) and `PATCH /products/{id}` (optional `image` field).
- Transport: `multipart/form-data`.
- Field name: `image` (file), alongside text fields `name`, `price`, `stock`.
- Accepted formats & limit (from Figma `36:822` + collection pre-request script): JPG, PNG, WebP, or GIF, up to 2 MB (collection pre-request script tests with `image/gif`; seeded files are `.png`, `.jpg`, `.webp`).
- Stored path returned in `data.image` as a server-relative path matching `/^\/uploads\/products\//` (must be prefixed with `serverUrl`, e.g., `https://marketplace-api-rouge.vercel.app/uploads/products/...`).

---

## 2. Feature-Grouped Endpoint Inventory

---

### Feature 1: Auth & Account (`Account` & `User app > Profile`)

#### 1.1 Register User / Admin
- **Endpoint URL:** `{{baseUrl}}/auth/register`
- **HTTP Method:** `POST`
- **Headers:** `Content-Type: application/json`
- **Auth:** `noauth` (Public)
- **Path / Query Params:** None
- **Request Body:**
  - Normal user (`role: "user"`):
    ```json
    {
      "name": "Student One",
      "email": "student1733376000@example.com",
      "password": "Example123",
      "role": "user"
    }
    ```
  - Admin (`role: "admin"` — requires `adminKey` matching server `ADMIN_REGISTRATION_KEY`):
    ```json
    {
      "name": "Admin Two",
      "email": "admin1733376000@example.com",
      "password": "Admin@12345",
      "role": "admin",
      "adminKey": "{{adminKey}}"
    }
    ```
- **Response Structure (`201 Created`):**
  - `success` (bool), `statusCode` (int), `message` (string), `data`: `{ user: { id, name, email, role, createdAt }, accessToken, refreshToken }` (exact payload inferred from `Register` test script accessing `body.data.accessToken`, `body.data.refreshToken`, `d.user.id` and `Login` response).
- **Success Example:** Not saved in collection; `201` confirmed by Postman test (`body.data.accessToken`, `body.data.refreshToken`, `body.data.user.id`).
- **Error Examples:** Wrong/missing `adminKey` when registering as `admin` returns **`403 Forbidden`** (per collection description). Exact error JSON structure follows standard envelope (`success: false`, `message`, `errorMessages`, `errorCode`, `errorSources`).

#### 1.2 Login
- **Endpoint URL:** `{{baseUrl}}/auth/login`
- **HTTP Method:** `POST`
- **Headers:** `Content-Type: application/json`
- **Auth:** `noauth` (Public)
- **Path / Query Params:** None
- **Request Body:**
  ```json
  {
    "email": "carol@marketplace.demo",
    "password": "Demo@12345"
  }
  ```
- **Success Response Example (`200 OK`, observed live):**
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
- **Error Examples:** Not saved in collection or tested destructively (standard `400`/`401` error envelope expected on invalid credentials).

#### 1.3 Refresh Token
- **Endpoint URL:** `{{baseUrl}}/auth/refresh-token`
- **HTTP Method:** `POST`
- **Headers:** `Content-Type: application/json`
- **Auth:** `noauth` (uses `refreshToken` in body)
- **Path / Query Params:** None
- **Request Body:**
  ```json
  {
    "refreshToken": "{{refreshToken}}"
  }
  ```
- **Response Structure (`200 OK`, from Postman test script):**
  - `success: true`, `data: { accessToken, refreshToken }` (whether `statusCode`, `message`, or `user` are also returned is not shown in the collection).
- **Error Examples:** Not saved in collection.

#### 1.4 Forgot Password
- **Endpoint URL:** `{{baseUrl}}/auth/forgot-password`
- **HTTP Method:** `POST`
- **Headers:** `Content-Type: application/json`
- **Auth:** `noauth` (Public)
- **Path / Query Params:** None
- **Request Body:**
  ```json
  {
    "email": "no-account@example.com"
  }
  ```
- **Response Structure (`200 OK`):** Always returns HTTP `200` regardless of whether email exists; sends a 15-minute one-time reset link if registered. Exact JSON body not saved in collection.
- **Error Examples:** Not saved in collection.

#### 1.5 Reset Password
- **Endpoint URL:** `{{baseUrl}}/auth/reset-password`
- **HTTP Method:** `POST`
- **Headers:** `Content-Type: application/json`
- **Auth:** `noauth` (uses reset `token` in body)
- **Path / Query Params:** None
- **Request Body:**
  ```json
  {
    "token": "<resetPasswordToken>",
    "newPassword": "<resetNewPassword>"
  }
  ```
- **Response Structure:** Returns `200 OK` JSON on success (consumes token and revokes existing sessions); returns **`400 Bad Request`** JSON when token/password are missing or invalid (per Postman test script). Exact JSON bodies not saved in collection.

#### 1.6 Get Current Profile (`View profile` / `View admin profile` / `Get me`)
- **Endpoint URL:** `{{baseUrl}}/auth/me`
- **HTTP Method:** `GET`
- **Headers:** `Authorization: Bearer <accessToken>`
- **Auth:** Bearer Token (`user` or `admin`)
- **Path / Query / Body:** None
- **Success Response Example (`200 OK`, observed live):**
  ```json
  {
    "success": true,
    "statusCode": 200,
    "message": "Current user",
    "data": {
      "id": "6650f0c2a1b2c3d4e5f60703",
      "name": "Carol Both",
      "email": "carol@marketplace.demo",
      "role": "user",
      "createdAt": "2026-11-05T09:21:14.657Z"
    }
  }
  ```
- **Error Response Example (`401 Unauthorized`, observed live with invalid token):**
  ```json
  {
    "success": false,
    "message": "Invalid or expired token",
    "errorMessages": [{ "path": "", "message": "Invalid or expired token" }],
    "errorCode": "INVALID_TOKEN",
    "errorSources": [{ "type": "ApiError", "details": "Invalid or expired token" }]
  }
  ```

#### 1.7 Edit Profile Name (`Update me (name)`)
- **Endpoint URL:** `{{baseUrl}}/auth/me`
- **HTTP Method:** `PATCH`
- **Headers:** `Authorization: Bearer <accessToken>`, `Content-Type: application/json`
- **Auth:** Bearer Token (`user` or `admin`)
- **Path / Query Params:** None
- **Request Body:**
  ```json
  {
    "name": "Carol Both"
  }
  ```
- **Response Structure (`200 OK`):** Standard envelope; exact updated `data` fields not saved in collection (expected updated user object).

#### 1.8 Change Password
- **Endpoint URL:** `{{baseUrl}}/auth/change-password`
- **HTTP Method:** `PATCH`
- **Headers:** `Authorization: Bearer <accessToken>`, `Content-Type: application/json`
- **Auth:** Bearer Token (`user` or `admin`)
- **Path / Query Params:** None
- **Request Body:**
  ```json
  {
    "currentPassword": "{{registeredPassword}}",
    "newPassword": "NewSecret123"
  }
  ```
- **Response Structure (`200 OK`, from Postman test script):** Revokes all old tokens and returns `data.accessToken` + `data.refreshToken` (exact full body not saved in collection).

#### 1.9 Logout (Revokes All Tokens)
- **Endpoint URL:** `{{baseUrl}}/auth/logout`
- **HTTP Method:** `POST`
- **Headers:** `Authorization: Bearer <accessToken>`
- **Auth:** Bearer Token
- **Path / Query / Body:** None
- **Response Structure (`200 OK`):** Revokes all tokens on every device. Exact JSON body not saved in collection.

---

### Feature 2: Shop & Public Catalog (`User app > Shop`)

#### 2.1 Browse, Search, Sort, or Fetch Single Shop Listing
- **Endpoint URL:** `{{baseUrl}}/products/shop`
- **HTTP Method:** `GET`
- **Headers:** None required
- **Auth:** `noauth` (Public)
- **Path Params:** None
- **Query Params (documented in collection):**
  - `page` (int, example `1`)
  - `limit` (int, example `10`)
  - `search` (string, optional — case-insensitive product name substring, up to 100 chars)
  - `sort` (string, optional — `newest` [default], `price_asc`, or `price_desc`)
  - `id` (string, optional — 24-char hex product `_id`; documented to return 1 in-stock listing or empty array `[]`)
- **Success Response Example (`200 OK`, observed live):**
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
    "data": [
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
    ]
  }
  ```
- **Inconsistency Alert:** Live Vercel server currently ignores `search`, `sort`, and `id` query parameters and returns the full paginated list (`total: 12`). See Section 4.

#### 2.2 Fetch Product Image (Static File)
- **Endpoint URL:** `{{serverUrl}}/uploads/products/{{imageFilename}}` (or `{{serverUrl}}{{product.image}}`)
- **HTTP Method:** `GET`
- **Headers:** None required
- **Auth:** `noauth` (Public)
- **Path Params:** `imageFilename` (filename from `product.image`)
- **Query / Body:** None
- **Success Response (`200 OK`, observed live):** Binary image bytes (`Content-Type: image/png` / `image/jpeg` / `image/webp` / `image/gif`).

---

### Feature 3: Orders & Stripe Checkout (`User app > Orders` & `API utilities > Stripe webhook`)

#### 3.1 Create Order / Checkout Session
- **Endpoint URL:** `{{baseUrl}}/orders`
- **HTTP Method:** `POST`
- **Headers:** `Authorization: Bearer <accessToken>`, `Content-Type: application/json`
- **Auth:** Bearer Token (`user` or `admin`)
- **Path / Query Params:** None
- **Request Body:**
  ```json
  {
    "productId": "6b10df989b1cf76d7f4a3c58",
    "quantity": 1
  }
  ```
  - `quantity`: integer `1` to `100` (per collection description).
- **Response Structure (`201 Created`, from Postman test script):**
  - `success: true`, `data` contains order object with `_id`, `status: "PENDING"`, `checkoutUrl`, and (per test script) `canResumeCheckout: true`.
- **Error Examples:** `401` if unauthenticated; exact validation/insufficient-stock error JSON not saved in collection.

#### 3.2 List My Orders
- **Endpoint URL:** `{{baseUrl}}/orders`
- **HTTP Method:** `GET`
- **Headers:** `Authorization: Bearer <accessToken>`
- **Auth:** Bearer Token (returns signed-in user's own orders)
- **Path Params:** None
- **Query Params:**
  - `page` (int, example `1`)
  - `limit` (int, example `10`)
  - `status` (string, optional — `PENDING`, `PAID`, `EXPIRED`, or `FAILED`)
- **Request Body:** None
- **Success Response Example (`200 OK`, observed live):**
  ```json
  {
    "success": true,
    "statusCode": 200,
    "message": "Orders retrieved successfully",
    "meta": {
      "page": 1,
      "limit": 10,
      "total": 10,
      "totalPage": 1
    },
    "data": [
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
    ]
  }
  ```
- **Error Response Example (`401 Unauthorized`, observed live with no token):**
  ```json
  {
    "success": false,
    "message": "You are not authorized!",
    "errorMessages": [{ "path": "", "message": "You are not authorized!" }],
    "errorCode": "UNAUTHORIZED",
    "errorSources": [{ "type": "ApiError", "details": "You are not authorized!" }]
  }
  ```
- **Inconsistency Alert:** Live Vercel server ignored `?status=PENDING` and returned all statuses (`EXPIRED`, `PENDING`, `PAID`, `FAILED`).

#### 3.3 Get Order Details
- **Endpoint URL:** `{{baseUrl}}/orders/{{orderId}}`
- **HTTP Method:** `GET`
- **Headers:** `Authorization: Bearer <accessToken>`
- **Auth:** Bearer Token (owner only; non-owner receives `404`)
- **Path Params:** `orderId` (Mongo ObjectId string)
- **Query / Body:** None
- **Success Response Example (`200 OK`, observed live):**
  ```json
  {
    "success": true,
    "statusCode": 200,
    "message": "Order retrieved successfully",
    "data": {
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
  }
  ```
- **Error Response Example (`404 Not Found`, observed live for non-owner):**
  ```json
  {
    "success": false,
    "message": "Order not found",
    "errorMessages": [{ "path": "", "message": "Order not found" }],
    "errorCode": "ORDER_NOT_FOUND",
    "errorSources": [{ "type": "ApiError", "details": "Order not found" }]
  }
  ```
- **Inconsistency Alert:** Postman test script expects `data.canResumeCheckout` (`boolean`), which is **omitted** by the live Vercel response. Client should compute fallback: `status == "PENDING" && checkoutUrl != null && checkoutExpiresAt > now`.

#### 3.4 Stripe Webhook (Backend / Utility)
- **Endpoint URL:** `{{baseUrl}}/payments/webhook`
- **HTTP Method:** `POST`
- **Headers:** `Stripe-Signature: <stripe_sig>`, `Content-Type: application/json`
- **Auth:** `noauth` (Stripe HMAC signature verification)
- **Request Body:** Stripe event JSON (`id`, `object`, `type`, `data.object.id`).
- **Response (`400 Bad Request`, observed live on Vercel):**
  ```json
  {
    "success": false,
    "message": "Webhook is not configured",
    "errorMessages": [{ "path": "", "message": "Webhook is not configured" }],
    "errorCode": "WEBHOOK_NOT_CONFIGURED",
    "errorSources": [{ "type": "ApiError", "details": "Webhook is not configured" }]
  }
  ```

---

### Feature 4: Sell / Product Management (`User app > Sell`)

#### 4.1 Publish Listing (Create Product)
- **Endpoint URL:** `{{baseUrl}}/products`
- **HTTP Method:** `POST`
- **Headers:** `Authorization: Bearer <accessToken>`, `Content-Type: multipart/form-data`
- **Auth:** Bearer Token (`user` or `admin`)
- **Path / Query Params:** None
- **Request Body (`formdata`):**
  - `name` (text, e.g. `"Ceramic vase"`)
  - `price` (text/number in USD, e.g. `"24.00"`)
  - `stock` (text/integer, e.g. `"12"`)
  - `image` (file, required in creation flow)
- **Response Structure (`201 Created`, from Postman test script):**
  - `success: true`, `data` contains product object (`_id`, `user`, `image` matching `/^\/uploads\/products\//`, plus `name`, `price`, `stock`, `createdAt`, `updatedAt`).

#### 4.2 My Listings (List Own Products)
- **Endpoint URL:** `{{baseUrl}}/products`
- **HTTP Method:** `GET`
- **Headers:** `Authorization: Bearer <accessToken>`
- **Auth:** Bearer Token (returns signed-in user's own products)
- **Path Params:** None
- **Query Params:**
  - `page` (int, example `1`)
  - `limit` (int, example `10`)
  - `inventory` (string, optional — `available` [`stock > 0`], `low` [`stock` 1–10], `out` [`stock == 0`])
- **Success Response Example (`200 OK`, observed live):**
  ```json
  {
    "success": true,
    "statusCode": 200,
    "message": "Products retrieved successfully",
    "meta": {
      "page": 1,
      "limit": 5,
      "total": 9,
      "totalPage": 2
    },
    "data": [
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
    ]
  }
  ```
- **Inconsistency Alert:** Live Vercel server ignored `?inventory=low` and returned `stock: 29`, `stock: 0`, etc.

#### 4.3 Open My Listing (Get Own Product by ID)
- **Endpoint URL:** `{{baseUrl}}/products/{{productId}}`
- **HTTP Method:** `GET`
- **Headers:** `Authorization: Bearer <accessToken>`
- **Auth:** Bearer Token (owner only; non-owner receives `404`)
- **Path Params:** `productId` (Mongo ObjectId string)
- **Query / Body:** None
- **Success Response Example (`200 OK`, observed live):**
  ```json
  {
    "success": true,
    "statusCode": 200,
    "message": "Product retrieved successfully",
    "data": {
      "_id": "6b10df989b1cf76d7f4a3c58",
      "name": "Coffee mug",
      "price": 20,
      "stock": 29,
      "image": "/uploads/products/1796267927736-6c4bfb5d3dcfc66bc49538f781bdf942.jpg",
      "user": "6650f0c2a1b2c3d4e5f60701",
      "createdAt": "2026-12-03T03:18:48.499Z",
      "updatedAt": "2026-12-04T16:10:19.713Z"
    }
  }
  ```
- **Error Response Example (`404 Not Found`, observed live for non-owner):**
  ```json
  {
    "success": false,
    "message": "Product not found",
    "errorMessages": [{ "path": "", "message": "Product not found" }],
    "errorCode": "PRODUCT_NOT_FOUND",
    "errorSources": [{ "type": "ApiError", "details": "Product not found" }]
  }
  ```

#### 4.4 Edit My Listing (Update Product)
- **Endpoint URL:** `{{baseUrl}}/products/{{productId}}`
- **HTTP Method:** `PATCH`
- **Headers:** `Authorization: Bearer <accessToken>`, `Content-Type: multipart/form-data`
- **Auth:** Bearer Token (owner only; non-owner receives `404`)
- **Path Params:** `productId`
- **Query Params:** None
- **Request Body (`formdata`, all fields optional — omitted fields remain unchanged):**
  - `name` (text)
  - `price` (text/number)
  - `stock` (text/integer)
  - `image` (file, optional — replaces existing image when provided)
- **Response Structure (`200 OK`):** Standard envelope with updated product in `data`. Non-owner returns `404` (`PRODUCT_NOT_FOUND`).

#### 4.5 Delete My Listing (Delete Product)
- **Endpoint URL:** `{{baseUrl}}/products/{{productId}}`
- **HTTP Method:** `DELETE`
- **Headers:** `Authorization: Bearer <accessToken>`
- **Auth:** Bearer Token (owner only; non-owner receives `404`)
- **Path Params:** `productId`
- **Query / Body:** None
- **Response Structure (`200 OK`):** Deletes listing and its uploaded image; existing orders retain `productName` and `unitPrice` snapshot fields. Exact `200` body not saved in collection.

---

### Feature 5: Admin User Management (`Admin > Users`)

#### 5.1 List Users
- **Endpoint URL:** `{{baseUrl}}/users`
- **HTTP Method:** `GET`
- **Headers:** `Authorization: Bearer <adminToken>`
- **Auth:** Bearer Token (**Admin only** — normal user receives `403 FORBIDDEN`)
- **Path Params:** None
- **Query Params:**
  - `page` (int, example `1`)
  - `limit` (int, example `10`)
  - `role` (string, optional — `user` or `admin`)
  - `search` (string, optional — case-insensitive name or email substring, up to 100 chars)
- **Success Response Example (`200 OK`, observed live):**
  ```json
  {
    "success": true,
    "statusCode": 200,
    "message": "Users retrieved successfully",
    "meta": {
      "page": 1,
      "limit": 10,
      "total": 35,
      "totalPage": 4
    },
    "data": [
      {
        "id": "6b134f833614443cb94fa010",
        "name": "abcd",
        "email": "abcd@gmail.com",
        "role": "user",
        "createdAt": "2026-12-04T23:40:51.671Z"
      }
    ]
  }
  ```
- **Error Response Example (`403 Forbidden`, observed live as `seller`):**
  ```json
  {
    "success": false,
    "message": "Forbidden!",
    "errorMessages": [{ "path": "", "message": "Forbidden!" }],
    "errorCode": "FORBIDDEN",
    "errorSources": [{ "type": "ApiError", "details": "Forbidden!" }]
  }
  ```
- **Inconsistency Alert:** On the live Vercel server, `?role=admin` **does** filter (`total: 11`), while `?search=buyer` is **ignored** (`total: 35`).

#### 5.2 Get User by ID
- **Endpoint URL:** `{{baseUrl}}/users/{{userId}}`
- **HTTP Method:** `GET`
- **Headers:** `Authorization: Bearer <adminToken>`
- **Auth:** Bearer Token (Admin only)
- **Path Params:** `userId`
- **Query / Body:** None
- **Success Response Example (`200 OK`, observed live):**
  ```json
  {
    "success": true,
    "statusCode": 200,
    "message": "User retrieved successfully",
    "data": {
      "id": "6650f0c2a1b2c3d4e5f60701",
      "name": "Seller A",
      "email": "seller@marketplace.demo",
      "role": "user",
      "createdAt": "2026-11-03T09:21:14.657Z"
    }
  }
  ```

#### 5.3 Change User Role
- **Endpoint URL:** `{{baseUrl}}/users/{{userId}}/role`
- **HTTP Method:** `PATCH`
- **Headers:** `Authorization: Bearer <adminToken>`, `Content-Type: application/json`
- **Auth:** Bearer Token (Admin only)
- **Path Params:** `userId`
- **Query Params:** None
- **Request Body:**
  ```json
  {
    "role": "admin"
  }
  ```
  *(Allowed values: `"admin"` or `"user"`. Changing own role returns `400`.)*
- **Response Structure (`200 OK`):** Exact body not saved in collection; expected updated user object.

#### 5.4 Delete User
- **Endpoint URL:** `{{baseUrl}}/users/{{userId}}`
- **HTTP Method:** `DELETE`
- **Headers:** `Authorization: Bearer <adminToken>`
- **Auth:** Bearer Token (Admin only)
- **Path Params:** `userId`
- **Query / Body:** None
- **Behavior:** Deletes user along with their tasks and products; **orders are preserved**. Deleting self returns `400`. Exact `200` body not saved in collection.

---

## 3. Relationships Between APIs

1. **Auth → All Protected Features:**
   - `POST /auth/login` or `POST /auth/register` returns `user` (with `role`) + `accessToken` + `refreshToken`.
   - `user.role` determines app shell routing (`user` → 4-tab User App; `admin` → 3-tab Admin App).
   - `accessToken` (15m) is renewed via `POST /auth/refresh-token` and invalidated globally by `POST /auth/logout`, `PATCH /auth/change-password`, or `POST /auth/reset-password`.
2. **Sell (`POST /products`) ↔ Shop (`GET /products/shop`) ↔ Static Files (`GET /uploads/products/*`):**
   - Seller creates a listing via `POST /products` (`stock > 0`), which immediately becomes visible on public `GET /products/shop`.
   - When `stock == 0` (via edits or purchases), the listing disappears from `GET /products/shop` but remains visible in the seller's `GET /products` (`inventory=out`).
   - `product.image` (`"/uploads/products/..."`) resolves against `serverUrl` (not `baseUrl`).
3. **Shop (`GET /products/shop`) → Orders (`POST /orders`) → Stripe → Orders (`GET /orders/{id}`):**
   - Buyer picks `product._id` from `GET /products/shop` and creates an order via `POST /orders` (`productId`, `quantity`).
   - Backend snapshots `productName` and `unitPrice` onto the Order document (so later `DELETE /products/{id}` or price edits do not corrupt historical orders) and creates a Stripe session (`checkoutUrl`, `checkoutExpiresAt`, `stripeSessionId`).
   - Stripe calls `POST /payments/webhook` to transition order status (`PENDING` → `PAID` / `FAILED` / `EXPIRED`), while the mobile app polls or reloads `GET /orders` / `GET /orders/{id}`.
4. **Admin (`GET /users`) ↔ User Profile & Resources:**
   - `GET /users` (`meta.total`) + `GET /users?role=admin` (`meta.total`) drive the two KPI cards on `Admin dashboard` (`All accounts`, `Admins`).
   - `PATCH /users/{id}/role` affects what UI shell that user sees on next `GET /auth/me` or login.
   - `DELETE /users/{id}` cascades deletion to that user's `products` (and tasks) while keeping `orders` intact.

---

## 4. Undocumented & Inconsistent API Specifications

| # | Category | Finding / Discrepancy |
| :--- | :--- | :--- |
| 1 | **Base URL Mismatch** | Figma (`00 Cover`) lists `crud.devjahidhasan.com/api/v1`, whereas the exported Postman collection uses `https://marketplace-api-rouge.vercel.app/api/v1`. |
| 2 | **Documenter URL 404** | `https://documenter.getpostman.com/view/45891456/2sBYPwYXhx` returns HTTP `404`. |
| 3 | **Query Filters Ignored on Live Vercel Deployment** | Live tests against `marketplace-api-rouge.vercel.app` showed: `GET /products/shop` ignored `search`, `sort`, and `id`; `GET /orders` ignored `status`; `GET /products` ignored `inventory`; `GET /users` ignored `search` (only `GET /users?role=admin` and `page`/`limit` worked). Client must either point to an updated backend or implement defensive client-side filtering/sorting fallbacks. |
| 4 | **`canResumeCheckout` Missing in Live `GET /orders/{id}`** | Postman's `Order details` test script asserts `order.canResumeCheckout`, but live `GET /orders/6650f0c2a1b2c3d4e5f60801` returned no `canResumeCheckout` field. |
| 5 | **Admin Delete Path Inconsistency Inside Collection** | `Admin > Users > Delete user` uses `DELETE /users/{{spareUserId}}`, while `Account > Register (admin)` test script cleanup calls `DELETE /users/delete/{{id}}`. |
| 6 | **ID Field Naming Inconsistency (`id` vs `_id`)** | `User` objects return **`id`** (`"id": "..."`), while `Product` and `Order` objects return **`_id`** (`"_id": "..."`). |
| 7 | **Missing Saved Response Examples in Exported Collection** | None of the 35 requests in the Postman JSON contain saved `"response"` payloads; `POST`/`PATCH`/`DELETE` exact response bodies (for `register`, `refresh-token`, `forgot-password`, `reset-password`, `PATCH /auth/me`, `change-password`, `logout`, `POST /orders`, `POST/PATCH/DELETE /products`, `PATCH/DELETE /users`) are not included in the collection JSON. |
| 8 | **Missing Endpoints Referenced in Figma** | Figma `00 API Map + Handoff` mentions `GET /payments/success`, `GET /payments/cancel`, and `Tasks*`, none of which exist in the Postman collection. |
| 9 | **Stripe Webhook Unconfigured on Vercel** | `POST /payments/webhook` on Vercel returned `400 WEBHOOK_NOT_CONFIGURED`, meaning Stripe checkout completion webhooks are not active on that host (consistent with collection note: *"Use Local for publishing, checkout and access-control checks."*). |
| 10 | **Image Upload Constraints Undocumented in Postman** | Max file size (`2 MB`) and allowed MIME types (`JPG, PNG, WebP, GIF`) come from Figma UI copy (`36:822`), not Postman docs. |
| 11 | **Folder Count Label Drift** | `Account` folder description says `"10 operations"` (it contains 6 requests; the remaining 4 auth requests live under `User app > Profile`). `Admin` folder says `"4 operations"` (it contains 6 requests across `Users` and `Profile`). |
