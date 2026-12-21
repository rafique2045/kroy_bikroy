# Figma Design Analysis — Bazaarly Mobile App

- **Figma File:** `Bazaarly-Mobile-App-Design`
- **File Key:** `wBWlBT8KPONWrmJMf9UEi5`
- **Target Node:** `33:34` (`03 — Bazaarly App`)
- **Canvas Device Frame:** `402 × 874` px (iPhone 17)
- **Analysis Source:** Direct inspection via Figma MCP (`get_metadata`, `get_variable_defs`, `get_design_context`, `get_comments`) across all 4 top-level pages (`7:2`, `7:3`, `0:1`, `33:34`). No code was generated.

---

## 1. Document Structure Overview

The Figma file contains four top-level pages:

| Page ID | Page Name | Purpose |
| :--- | :--- | :--- |
| `7:2` | `00 — Cover & Handoff` | Architecture cover (`5:3`) and Screen-to-Endpoint API map (`5:98`). Documents base URL (`crud.devjahidhasan.com/api/v1`), live vs. proposed vs. UI-only scope, and shared `user` role model (buyer + seller share `role = "user"`). |
| `7:3` | `01 — Branding Guidelines` | Brand boards (`5:35` Design System, `8:2` Logo, `8:52` Colours, `7:127` Typography, `7:260` Components, `7:323` Shape & Spacing, `7:354` Voice & Naming). |
| `0:1` | `02 — Visual Design` | 16 high-level core screens (`5:152` – `5:830`) representing an earlier/summary visual pass. |
| `33:34` | `03 — Bazaarly App` | **Primary production/prototype specification**: `Bazaarly · Design components` (`33:35`), `Prototype photography` (`35:271`), 49 full-screen state frames across 6 feature sections, and `Navigation & API handoff` (`37:1157` / `46:1184`). |

> **Note:** All specifications below prioritize `03 — Bazaarly App` (`33:34`) as the canonical app design, while cross-referencing `01 — Branding Guidelines` (`7:3`) and noting discrepancies in Section 9.

---

## 2. Complete Screen Inventory (`03 — Bazaarly App`, Node `33:34`)

There are **49 mobile screen frames** (`402 × 874` px each) organized across **6 sections**, plus **16 summary frames** on `02 — Visual Design` (`0:1`).

### 2.1 Section: `Shop` (`34:4`) — 11 Screens

| # | Node ID | Frame Name | Screen Role / State |
| :--- | :--- | :--- | :--- |
| 1 | `34:5` | `Shop` | Default Shop Home: Top bar (Wordmark + Avatar), hero banner, search trigger, sort trigger (`Newest`), 2×2 product card grid (4 items). |
| 2 | `34:85` | `Shop · Search results` | Search view with back button, `"Search"` title, active query `"ceramic"`, result count (`1 result for "ceramic"`), matching card. |
| 3 | `34:136` | `Shop · No matches` | Search empty state for `"ceramic trays"` with circular search icon, `"No products found"`, helper text, and `"Clear search"` secondary button (`w: 225`). |
| 4 | `37:819` | `Shop · Sort options` | Dedicated sort selection screen (`"Sort listings"`) with 3 option cards: `Newest` (checked), `Price: low to high`, `Price: high to low`. |
| 5 | `37:671` | `Shop · Price low to high` | Catalog filtered/sorted ascending (`"All listings"`, sort label `"Price: low to high"`, Back button + Avatar in top bar). |
| 6 | `37:745` | `Shop · Price high to low` | Catalog sorted descending (`"Price: high to low"`). |
| 7 | `34:189` | `Coffee mug · 1 item` | Product Detail (`Coffee mug`, `$12.50`, `30 in stock` pill, quantity stepper at `1`, `"Pay securely with Stripe"`, sticky bottom purchase bar `$12.50` + `"Continue to checkout"`). |
| 8 | `34:236` | `Coffee mug · 2 items` | Product Detail with quantity incremented to `2` and sticky total updated to `$25.00`. |
| 9 | `34:283` | `Ceramic vase` | Product Detail (`$24.00`, `12 in stock`, quantity stepper). |
| 10 | `37:877` | `Wireless headphones` | Product Detail (`$49.99`, `18 in stock`, static `Quantity: 1` row without stepper). |
| 11 | `37:918` | `Desk lamp` | Product Detail (`$32.50`, `9 in stock`, static `Quantity: 1` row without stepper). |

### 2.2 Section: `Checkout & payment` (`34:829`) — 9 Screens

| # | Node ID | Frame Name | Screen Role / State |
| :--- | :--- | :--- | :--- |
| 12 | `34:372` | `Checkout · 1 item` | Order review for 1× Coffee mug (`$12.50 USD`), 30-minute reservation banner, `"Pay with Stripe"` primary CTA, `"Back to orders"` secondary CTA. |
| 13 | `34:330` | `Checkout · 2 items` | Order review for 2× Coffee mug (`$25.00 USD`). |
| 14 | `34:414` | `Checkout · Ceramic vase` | Order review for Ceramic vase. |
| 15 | `37:959` | `Checkout · Wireless headphones` | Order review for Wireless headphones. |
| 16 | `37:1001` | `Checkout · Desk lamp` | Order review for Desk lamp. |
| 17 | `34:830` | `Payment · Confirming` | Post-Stripe return / pending webhook confirmation state (Clock icon, `"Confirming payment"`, `"Go to orders"` + `"Back to shop"`). |
| 18 | `34:858` | `Payment · Paid` | Payment confirmed state (Check icon, `"Payment received"`, `"Go to orders"` + `"Back to shop"`). |
| 19 | `34:885` | `Payment · Cancelled` | Stripe checkout cancelled state (Close icon, `"Payment cancelled"`, `"Go to orders"` + `"Back to shop"`). |
| 20 | `34:912` | `Payment · Failed` | Payment failure state (Close icon, `"Payment not completed"`, `"Go to orders"` + `"Back to shop"`). |

### 2.3 Section: `Orders` (`37:670`) — 8 Screens

| # | Node ID | Frame Name | Screen Role / State |
| :--- | :--- | :--- | :--- |
| 21 | `34:456` | `My orders` | Order list (`All` filter active) showing Paid, Pending, Expired, and Failed order rows. |
| 22 | `34:532` | `My orders · Pending filter` | Order list filtered by `Pending`. |
| 23 | `37:1043` | `My orders · Paid` | Order list filtered by `Paid`. |
| 24 | `37:1100` | `My orders · Expired` | Order list filtered by `Expired`. |
| 25 | `34:590` | `Order · Paid` | Order `#60800` detail with `Paid` badge, summary card (Product, Quantity, Total, Placed), no payment action needed. |
| 26 | `34:646` | `Order · Pending` | Order `#60800` detail with `Pending` badge, `"Awaiting payment"` card, and `"Resume checkout"` primary CTA. |
| 27 | `34:707` | `Order · Expired` | Order `#60800` detail with `Expired` badge, `"Checkout expired"` card, and `"Back to shop"` primary CTA. |
| 28 | `34:768` | `Order · Failed` | Order `#60800` detail with `Failed` badge, `"Payment failed"` card, and `"Back to shop"` primary CTA. |

### 2.4 Section: `Sell` (`36:584`) — 12 Screens

| # | Node ID | Frame Name | Screen Role / State |
| :--- | :--- | :--- | :--- |
| 29 | `36:585` | `Sell` | Seller Hub: `"Create a listing"` primary CTA, `"View my listings"` secondary CTA, Inventory 2-card overview (`In stock: 2`, `Low stock: 1`), `Recent listings` list. |
| 30 | `36:664` | `My listings` | Seller product inventory (`All` filter active) with `Seller / Product row` items and bottom `"Create a listing"` CTA. |
| 31 | `36:733` | `My listings · Low stock` | Inventory filtered to `Low stock` (`1–10 available`). |
| 32 | `45:962` | `My listings · Published` | Post-publish state showing newly created listing in `My listings`. |
| 33 | `36:789` | `Create a listing` | Empty form state (`Product name`, `Price (USD)`, `Stock quantity`, `Product photo` upload card, disabled `"Publish listing"` button at 42% opacity, `"Cancel"` button). |
| 34 | `45:935` | `Create a listing · Ready to publish` | Populated form state with photo selected and active `"Publish listing"` button. |
| 35 | `36:833` | `Edit listing · Coffee mug` | Pre-filled edit form with `Current photo` preview card, `"Save changes"` primary CTA, `"Delete product"` secondary CTA. |
| 36 | `36:876` | `Edit listing · Desk lamp` | Edit listing state for Desk lamp. |
| 37 | `46:1074` | `Edit listing · Ceramic vase` | Edit listing state for Ceramic vase. |
| 38 | `36:1221` | `Delete product confirmation` | Full-screen confirmation (`"Delete this product?"`, Coffee mug context, `"Delete product"` danger button, `"Go back"` secondary button). |
| 39 | `36:1248` | `Delete desk lamp confirmation` | Delete confirmation state for Desk lamp. |
| 40 | `46:1101` | `Delete listing · Ceramic vase` | Delete confirmation state for Ceramic vase. |

### 2.5 Section: `Profile & sign-in` (`36:271`) — 7 Screens

| # | Node ID | Frame Name | Screen Role / State |
| :--- | :--- | :--- | :--- |
| 41 | `36:398` | `Profile` | `"Your account"` screen with avatar/name/email card, 3 settings rows (`Edit name`, `Change password`, `Sell on Bazaarly`), `"Log out"` secondary CTA, 4-tab bottom nav. |
| 42 | `36:463` | `Edit name` | Single-field form (`Full name`) + `"Save changes"` primary CTA. |
| 43 | `36:489` | `Change password` | Two-field form (`Current password`, `New password`, min 6 chars) + `"Save password"` primary CTA. |
| 44 | `36:272` | `Log in` | Email + Password inputs, `"Forgot password?"` link, `"Log in"` primary CTA, `"New to Bazaarly? Create an account"` link. |
| 45 | `36:307` | `Create account` | Full name + Email + Password (min 6 chars) inputs, `"Create account"` primary CTA, `"Already have an account? Log in"` link. |
| 46 | `36:344` | `Forgot password` | Email input + `"Send reset link"` primary CTA. |
| 47 | `36:370` | `Check your inbox` | Reset email sent confirmation (Mail icon, 15-minute expiry copy, `"Back to log in"` primary CTA, `"Try another email"` text link). |

### 2.6 Section: `Admin` (`36:919`) — 10 Screens

| # | Node ID | Frame Name | Screen Role / State |
| :--- | :--- | :--- | :--- |
| 48 | `36:920` | `Admin dashboard` | KPI cards (`All accounts: 128`, `Admins: 7`), `Recent users` section + `"View all"` link, 3 user rows, 3-tab Admin bottom nav (`Dashboard`, `Users`, `Profile`). |
| 49 | `36:989` | `Users` | User directory (`All` filter active), search input (`"Search by name or email"`), `Admin / User row` list. |
| 50 | `36:1056` | `Users · Admin filter` | User directory filtered by `Admins`. |
| 51 | `36:1113` | `User details` | Selected user profile card + account data card (`Role`, `Joined`), `"Change role"` primary CTA, `"Delete account"` secondary CTA. |
| 52 | `36:1167` | `Change account role` | Role picker (`User` vs `Admin` option cards with check/chevron) + `"Continue"` primary CTA. |
| 53 | `36:1275` | `Confirm account role change` | Confirmation screen (`"Grant admin access?"`, `"Confirm role change"` primary CTA, `"Go back"` secondary CTA). |
| 54 | `36:1299` | `Delete account confirmation` | Confirmation screen (`"Delete this account?"`, warning that user's tasks/products are removed while orders are kept, `"Delete account"` danger CTA, `"Go back"` secondary CTA). |
| 55 | `36:520` | `Admin profile` | Admin account hub (`Edit name`, `Change password`, `Admin workspace` rows, `"Log out"` CTA, 3-tab Admin bottom nav). |
| 56 | `46:1120` | `Admin profile · Edit name` | Edit name flow within Admin context. |
| 57 | `46:1137` | `Admin profile · Change password` | Change password flow within Admin context. |

*(Correction note: Counting all frames above yields **57 screens** across the 6 sections of `03 — Bazaarly App` — 11 Shop + 9 Checkout & Payment + 8 Orders + 12 Sell + 7 Profile & Sign-in + 10 Admin = **57 total screen frames** representing **~25 unique logical screens/views** plus their state/data variants.)*

### 2.7 Reference Page: `02 — Visual Design` (`0:1`) — 16 Summary Screens
- Auth: `5:152` (`01 Login`), `5:178` (`01 Register`), `5:213` (`01 Forgot Password`)
- Buyer: `5:239` (`02 Shop Home`), `5:297` (`02 Product Detail`), `5:334` (`02 Order Created — Checkout`), `5:380` (`02 My Orders`), `5:426` (`02 Order Detail`), `5:475` (`02 Payment Success + Cancel`)
- Seller: `5:517` (`03 Seller Dashboard`), `5:574` (`03 My Products`), `5:631` (`03 Add Product`), `5:663` (`03 Edit Product + Delete Confirm`)
- Admin: `5:708` (`04 Admin Dashboard`), `5:767` (`04 Users`), `5:830` (`04 User Detail — Role Change + Delete`)

---

## 3. Feature Grouping (Clean Architecture Feature-First Mapping)

| Feature Module | Logical Screens Included | Key User Flows |
| :--- | :--- | :--- |
| **`auth`** | Log in, Create account, Forgot password, Check your inbox | Sign in, register (`role = "user"`), password reset request & confirmation. |
| **`shop`** | Shop Home, Search results, Search empty state, Sort options, Sorted catalog, Product detail | Browse public catalog, search products by keyword, sort (Newest / Price asc / Price desc), view product stock & select quantity. |
| **`checkout` / `payment`** | Checkout review, Payment Confirming, Payment Paid, Payment Cancelled, Payment Failed | Reserve stock & create order (`POST /orders`), launch Stripe `checkoutUrl`, handle return deep link / callback states. |
| **`orders`** | My orders (All / Pending / Paid / Expired filters), Order details (Paid / Pending / Expired / Failed) | Filter personal orders, inspect order metadata, resume pending Stripe checkout, or return to shop. |
| **`sell` (Seller / Products)** | Sell dashboard, My listings (All / Low stock), Create listing, Edit listing, Delete product confirmation | View stock KPIs (`In stock`, `Low stock`), filter seller products, upload photo (≤2 MB) & publish, edit price/stock/name/photo, delete listing. |
| **`profile`** | Profile / Your account, Edit name, Change password | View user card, edit display name, update password, switch to Sell or Admin workspace, log out. |
| **`admin`** | Admin dashboard, Users list (All / Admins + search), User details, Change account role, Confirm role change, Delete account confirmation, Admin profile (+ Edit name / Change password) | View account metrics, search/filter accounts, inspect user details, promote/demote role (`user` ↔ `admin`), delete non-self account. |

---

## 4. Reusable Component Inventory (`33:35` & Screen Patterns)

### 4.1 Library Symbols (`Bazaarly · Design components`, Node `33:35`)

| Component Name | Node ID | Dimensions (W×H) | Styling & Structure |
| :--- | :--- | :--- | :--- |
| `Brand / Wordmark` | `33:116` | `136 × 100` (visually `35px` tall in `44px` Top bar) | `35 × 35` Forest (`#294438`) rounded square (`r=12`), white/paper `"B"` (`22px` Bold), `8px` gap, `"Bazaarly"` (`22px` Bold Ink `#131513`). |
| `Account / Avatar` | `33:120` | `44 × 44` | Circle (`r=99`), fill `Color/oat` (`#eee5d8`), centered single initial (`15px` SemiBold Forest `#294438`). |
| `Button / primary` | `33:122` | `354 × 52` (or `223 × 52` in sticky checkout bar) | Pill (`r=99`), fill `Color/forest` (`#294438`), label `Bazaarly/button` (`15px` Bold Paper `#f7f1e8`). |
| `Button / secondary` | `33:124` | `354 × 52` (or `225 × 52` in empty state) | Pill (`r=99`), fill `Color/paper` (`#f7f1e8`), `1px` border `Color/border` (`#d9d2c8`), label `15px` Bold Forest (`#294438`). |
| `Button / danger` | `33:126` | `354 × 52` | Pill (`r=99`), fill `Color/terra` (`#b5532f`), label `15px` Bold Paper (`#f7f1e8`). |
| `Order status / Paid` | `33:128` | `50 × 28` (`h=28`, `px=12`) | Pill (`r=99`), fill `#294438` (Forest), text `#f7f1e8` (Paper), `12px` Bold. |
| `Order status / Pending` | `33:130` | `73 × 28` (`h=28`, `px=12`) | Pill (`r=99`), fill `#ddcdbd` (Sand), text `#5b3a29` (Cocoa), `12px` Bold. |
| `Order status / Expired` | `33:132` | `70 × 28` (`h=28`, `px=12`) | Pill (`r=99`), fill `#eee5d8` (Oat), text `#131513` (Ink), `12px` Bold. |
| `Order status / Failed` | `33:134` | `60 × 28` (`h=28`, `px=12`) | Pill (`r=99`), fill `#b5532f` (Terracotta), text `#f7f1e8` (Paper), `12px` Bold. |
| `Shop / Product card` | `33:136` | `170 × 181` | Paper (`#f7f1e8`) surface, `1px` `#d9d2c8` border, `r=16`; top photo `170 × 112` (`r=14`); title `17px` SemiBold Ink at `(11, 119)`; price `15px` SemiBold Forest at `(11, 146)`; `17×17` `Icon / right` at `(139, 148)`. |
| `Seller / Product row` | `33:142` | `354 × 76` | Paper (`#f7f1e8`) surface, `1px` `#d9d2c8` border, `r=14`; `52 × 52` thumbnail (`r=12`) at `(11, 11)`; title `17px` SemiBold Ink at `(76, 16)`; subtitle `$12.50 · 30 in stock` `13px` Regular Cocoa at `(76, 41)`; `20 × 20` `Icon / right` at `(315, 27)`. |
| `Orders / Order row` | `33:148` | `354 × 82` | Paper (`#f7f1e8`) surface, `1px` `#d9d2c8` border, `r=14`; title `17px` SemiBold Ink at `(15, 16)`; detail `2 items · $25.00` `13px` Regular Cocoa at `(15, 44)`; status chip overlaid at `(263, 19)`. |
| `Admin / User row` | `33:151` | `354 × 76` | Paper (`#f7f1e8`) surface, `1px` `#d9d2c8` border, `r=14`; initial `15px` SemiBold Forest at `(25, 25)`; name `17px` SemiBold Ink at `(67, 14)`; email `13px` Regular Cocoa at `(67, 39)`; role label (`User` / `Admin` / `Member`) `12px` Bold Forest at `(276, 29)`. |
| `Form / Text input` | `33:156` | `354 × 78` | Label (`15px` SemiBold Ink) at `y=0`; input box (`354 × 52`, `top=26`, `r=12`, fill `#f7f1e8`, `1px` border `#d9d2c8`); value/placeholder `15px` Regular Cocoa (`x=16, y=41`). |

### 4.2 Repeated Screen-Level Composite Patterns (Not Symbolized in `33:35`)
- **Top Bar (`h: 44`, `w: 354`, `top: 47`):** Either `Brand / Wordmark` + `Account / Avatar`, or `Back` (`21×21` `Icon / arrow` + `12px` gap + `17px` SemiBold parent screen name) + optional `Account / Avatar`.
- **Bottom Navigation (`h: 56`, `w: 352–354`, `top: 795`):**
  - **User 4-tab bar:** 4 items × `88 × 56` (`Shop`, `Orders`, `Sell`, `Profile`), `21×21` icon + `4px` gap + `12px` Bold label. Active item gets `Color/oat` (`#eee5d8`) rounded rect (`r=12`) and `Color/forest` text/icon; inactive uses `Color/cocoa`.
  - **Admin 3-tab bar:** 3 items × `118 × 56` (`Dashboard`, `Users`, `Profile`). Same active/inactive styling.
- **Search Input Pill (`354 × 48`, `r=12`):** Fill `Color/oat` (`#eee5d8`), left padding `16px`, `19×19` `Icon / search` + `8px` gap + `15px` Regular Cocoa placeholder.
- **Filter Chip Bar (`h: 34`, `gap: 8`):** Pill chips (`r=99`, `px=12`); active fill `Color/forest` + Paper text (`12px` Bold); inactive fill `Color/oat` + Cocoa text.
- **Summary / Key-Value Card (`w: 354`, `p=20`, `r=20`, `gap=12`):** Fill `Color/oat` (`#eee5d8`), rows of `13px` Regular Cocoa label (left) and `15px` SemiBold Ink value (right).
- **Metric KPI Card (`170 × ~108`, `p=16`, `r=20`, `gap=8`):** Fill `Color/oat` (`#eee5d8`), `13px` Cocoa title, `34px` Bold Forest number, `13px` Cocoa caption.
- **Selection / Settings Option Row (`354 × 70`, `px=16`, `r=14`):** Fill `Color/oat` (`#eee5d8`), title (`17px` SemiBold Ink) + `3px` gap + subtitle (`13px` Regular Cocoa), trailing `20×20` `Icon / right` or `Icon / check`.
- **Centered Status State Block (`w: 354`, `gap: 16`):** `62 × 62` circular icon badge (`Color/sand` `#ddcdbd`, `26×26` centered icon), `34px` Bold title, `15px` Regular Cocoa description (`w: 274–314`).
- **Sticky Purchase Bottom Bar (`402 × 78`, `top: 764`):** Paper background with `1px` top border `#d9d2c8`, left total readout (`Total · USD` + `22px` Bold Forest price), right `223 × 52` primary pill CTA.
- **Quantity Stepper (`h: 44`, `gap: 20`):** Two `46 × 44` `Color/oat` (`#eee5d8`) rounded buttons (`r=12`) with `19×19` minus/plus icons flanking `17px` SemiBold quantity text.
- **Photo Upload / Replace Card (`354 × 91`, `pl: 16`, `r=14`, `gap: 12`):** Fill `Color/oat` (`#eee5d8`), `24×24` `Icon / upload` (empty) or `58×58` thumbnail (`r=12`, edit state), title + helper text.

---

## 5. Design Token Specifications

### 5.1 Colors

#### Active Figma Variables (`get_variable_defs` on `03 — Bazaarly App`)

| Variable Name | Hex Value | Usage in `03 — Bazaarly App` |
| :--- | :--- | :--- |
| `Color/paper` | `#F7F1E8` | Screen background, cards, inputs, secondary buttons, text on Forest/Terra |
| `Color/oat` | `#EEE5D8` | Summary cards, KPI cards, search bar, inactive filter chips, active nav tab pill, option rows, avatar bg, Expired badge |
| `Color/sand` | `#DDCDBD` | Status icon circular containers (`62×62`), Pending order chip, image placeholder surface |
| `Color/forest` | `#294438` | Primary CTA buttons, active nav/filter states, prices, KPI numbers, Paid badge, hero overlay tint (38% opacity) |
| `Color/ink` | `#131513` | Primary headings, body labels, wordmark text, home indicator, Expired badge text |
| `Color/cocoa` | `#5B3A29` | Subtitles, secondary copy, input values/placeholders, inactive nav labels, Pending badge text |
| `Color/border` | `#D9D2C8` | `1px` strokes on cards, rows, inputs, secondary buttons, and horizontal dividers |

#### Additional Brand Tokens (`BRAND — 02 Colours`, Node `8:52`)

| Token Name | Hex / Value | Usage |
| :--- | :--- | :--- |
| `Terracotta` (`Color/terra`) | `#B5532F` | Danger buttons, Failed order status chip, input validation error borders/text, destructive warnings |
| `Olive` | `#7D8465` | Muted accents; specified in guidelines for `EXPIRED` text |
| `Ink 12%` | `rgba(19, 21, 19, 0.12)` | Guideline borders/dividers (`#D9D2C8` is used in `03 — Bazaarly App`) |
| `Sand 60%` | `rgba(221, 205, 189, 0.6)` | Guideline input background (`#F7F1E8` is used in `03 — Bazaarly App`) |
| `Pending chip tint` (Brand board) | `#EFE0C8` | Guideline `PENDING` chip fill (`#DDCDBD` is used in `03 — Bazaarly App`) |
| `Paid chip tint` (Brand board) | `#DCE5D8` | Guideline `PAID` / `IN_PROGRESS` / `DONE` chip fill (`#294438` is used in `03 — Bazaarly App`) |
| `Expired chip tint` (Brand board) | `#E7DECF` | Guideline `EXPIRED` chip fill (`#EEE5D8` is used in `03 — Bazaarly App`) |
| `Failed chip tint` (Brand board) | `#F3D9CE` | Guideline `FAILED` chip fill (`#B5532F` is used in `03 — Bazaarly App`) |

### 5.2 Typography

**Font Families:**
- Primary UI & Display: **`Bricolage Grotesque`** (Variable font axes observed: `opsz: 14, wdth: 100`)
- Display Accent: **`Instrument Serif`** (Italic, weight `400`) — used on the Shop hero banner (`"Great prices."`)

**Active Text Styles (`03 — Bazaarly App`):**

| Style Token | Family | Size | Weight | Line Height | Letter Spacing | Usage |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `Bazaarly/hero` | Instrument Serif (Italic) | `40 px` | `400` (Regular) | `40 px` | `0` | Hero banner italic accent line |
| `Bazaarly/title` | Bricolage Grotesque | `34 px` | `700` (Bold) | `39 px` | `0` | Screen headings, KPI numbers, hero headline |
| `Bazaarly/h2` | Bricolage Grotesque | `22 px` | `700` (Bold) | `26 px` | `0` | Section titles, product detail price, brand wordmark |
| `Bazaarly/h3` | Bricolage Grotesque | `17 px` | `600` (SemiBold) | `21 px` | `0` | Card/row titles, top-bar back label, option titles |
| `Bazaarly/bodyStrong` | Bricolage Grotesque | `15 px` | `600` (SemiBold) | `20 px` | `0` | Input labels, summary values, text links, avatar initial |
| `Bazaarly/button` | Bricolage Grotesque | `15 px` | `700` (Bold) | `18 px` | `0` | Primary / secondary / danger button labels |
| `Bazaarly/body` | Bricolage Grotesque | `15 px` | `400` (Regular) | `21 px` | `0` | Subtitles, body paragraphs, input field text |
| `Bazaarly/small` | Bricolage Grotesque | `13 px` | `400` (Regular) | `17 px` | `0` | Row metadata, summary keys, sort text, captions |
| `Bazaarly/label` | Bricolage Grotesque | `12 px` | `700` (Bold) | `15 px` | `0` | Status chips, filter chips, stock pills, bottom nav labels |

*(Note: `BRAND — 03 Typography` (`7:127`) defines an earlier 6-level scale: Display 28/34, Heading 20/26, Title 16, Body 14/20, Caption 12, Label 11 Bold UPPERCASE, with a rule never to set body text below 12 px.)*

### 5.3 Spacing, Padding & Margins

- **Base Grid:** `8 pt` grid (`Space/8 = 8 px`, `Space/16 = 16 px`; intermediate tokens observed in generated code: `4 px`, `12 px`, `14 px`, `20 px`).
- **Screen Horizontal Margin:** `24 px` left and right (`402 - 24 - 24 = 354 px` standard content width). Status bar uses `26 px` horizontal inset (`w: 350`).
- **Top Safe-Area / Chrome Offsets:**
  - Status bar: `top: 12 px`, `h: 20 px`
  - Top bar: `top: 47 px`, `h: 44 px`
  - Screen heading start: `top: 114–144 px` depending on screen type
  - Bottom navigation: `top: 795 px`, `h: 56 px`, `left: 24 px`
  - Home indicator: `top: 853 px`, `w: 132 px`, `h: 4 px`, centered (`left: 135 px`)
- **Component Internal Padding:**
  - Text inputs: `16 px` left padding
  - Summary / Account cards: `20 px` all sides (`p-20`), `12 px` vertical gap between rows
  - KPI cards (`Sell`, `Admin dashboard`): `16 px` all sides, `8 px` vertical gap
  - Option / Sort rows: `16 px` horizontal padding (`px-16`), `3 px` gap between title & subtitle
  - Chips (`Order status`, `Order filters`, `Stock pill`): `12 px` horizontal padding (`px-12`)
  - Upload card: `16 px` left padding, `12 px` gap
  - Product grid cards: `11 px` text inset from card border, `14 px` horizontal gutter (`208 - (24 + 170) = 14 px`), `12 px` vertical row gap (`597 - (404 + 181) = 12 px`)
  - Stacked list rows & form fields: `12 px` or `16 px` vertical gap

### 5.4 Border Radius

| Token | Value | Applied To |
| :--- | :--- | :--- |
| `Radius/12` | `12 px` | `Form / Text input` box, `Search products` bar, `Brand` monogram (`35×35`), `Seller / Product row` thumbnail (`52×52`), `Quantity control` stepper buttons, active bottom nav pill |
| `Radius/14` | `14 px` | `Seller / Product row`, `Orders / Order row`, `Admin / User row`, sort/settings/role option rows, photo upload card, payment window banner, `Shop / Product card` photo |
| `Radius/16` | `16 px` | `Shop / Product card` container |
| `Radius/20` | `20 px` | `Marketplace hero` banner, Product Detail hero photo, Summary cards, KPI cards |
| `Radius/32` | `32 px` | Device screen frame (`402 × 874`) |
| `Radius/99` | `99 px` (pill/full) | Primary/Secondary/Danger buttons, status chips, filter chips, stock availability pill, `Account / Avatar`, `62×62` status icon circles, home indicator |

### 5.5 Shadows & Elevation

- **No drop shadows (`elevation = 0`) anywhere.**
- `BRAND — 05 Shape & Spacing` (`7:323`) explicitly mandates: *"Depth comes from tone, not shadow. Sand cards sit on cream; forest is the darkest layer. Never add a drop shadow, and never shadow the logo."*
- Hierarchy in `03 — Bazaarly App` is achieved strictly via surface color shifts (`#F7F1E8` Paper vs `#EEE5D8` Oat vs `#DDCDBD` Sand vs `#294438` Forest) and `1px` `#D9D2C8` borders.

---

## 6. Asset Inventory

### 6.1 Brand Marks
- `Brand / Wordmark` (`33:116`): Programmatic/vector monogram (`B` inside `35×35` Forest rounded square `r=12`) + `Bazaarly` text. Guidelines (`8:2`) define `64 px`, `48 px`, `32 px` app icon sizes (minimum digital size `32 px`, corner radius = 28% of size, clear space = height of `B` on all sides).

### 6.2 Vector Icon Library (`33:35`, 22 Icons at `24 × 24` base size)

| Category | Icons (`Node ID`) |
| :--- | :--- |
| **Bottom Navigation** | `Icon / shop` (`33:43`), `Icon / orders` (`33:47`), `Icon / sell` (`33:50`), `Icon / profile` (`33:54`), `Icon / users` (`33:59`), `Icon / grid` (`33:65`) — rendered at `21 × 21` in nav bars |
| **Navigation & Directional** | `Icon / arrow` (`33:68`, `21×21` back), `Icon / right` (`33:71`, `17×17` on product card, `20×20` on rows), `Icon / down` (`33:80`, `16×16` sort dropdown) |
| **Actions & Forms** | `Icon / search` (`33:39`, `19×19` in search bar, `26×26` in empty state), `Icon / plus` (`33:74`, `19×19`), `Icon / minus` (`33:77`, `19×19`), `Icon / upload` (`33:97`, `24×24`), `Icon / eye` (`33:105`, unused in screen frames) |
| **Status & Security** | `Icon / check` (`33:83`, `20×20` in lists, `26×26` in Paid state), `Icon / clock` (`33:87`, `22×22` in checkout, `26×26` in Confirming state), `Icon / close` (`33:90`, `26×26` in Cancelled/Failed/Delete), `Icon / mail` (`33:94`, `26×26` in Check your inbox), `Icon / lock` (`33:101`, `16×16` Stripe notice) |
| **System Status Bar (Mockup Only)** | `Icon / signal` (`33:108`), `Icon / wifi` (`33:111`), `Icon / battery` (`33:115`) — not needed as app assets; use native OS status bar via `SafeArea` |

> **Asset Export Note:** Figma MCP returns temporary 7-day SVG/PNG download URLs during `get_design_context`. When implementing, export the 19 app icons (excluding 3 iOS status bar icons) as clean SVGs into `assets/icons/`.

### 6.3 Photography (`Prototype photography`, Node `35:271`)
- `35:272` `mug` — Sample product photo (`Coffee mug`)
- `35:273` `vase` — Sample product photo (`Ceramic vase`)
- `35:274` `headphones` — Sample product photo (`Wireless headphones`)
- `35:275` `lamp` — Sample product photo (`Desk lamp`)
- `35:276` `hero` — Marketplace hero banner background (`354 × 170` with `#294438` 38% contrast overlay) — **this hero banner image is a static UI asset** (unlike product images which come from API data, though sample product photos can serve as fallback/placeholders if needed).

---

## 7. Navigation Relationships & Architecture

### 7.1 Role-Based Entry & Shell Switching
- **Unauthenticated / Auth Flow:**
  - `Log in` (`36:272`) ↔ `Create account` (`36:307`)
  - `Log in` → `Forgot password` (`36:344`) → `Check your inbox` (`36:370`) → `Log in`
  - **Unclear entry point:** `00 API Map + Handoff` marks `GET /products/shop` as `Public`, so whether the app opens directly on `Shop` (guest browsing) or requires `Log in` first is unspecified (see Section 9).
- **Authenticated User (`role == "user"` — Buyer + Seller unified):**
  - 4-tab Bottom Navigation: **`Shop`** ↔ **`Orders`** ↔ **`Sell`** ↔ **`Profile`**
  - Top-right `Account / Avatar` on Shop/Orders/Sell navigates to `Profile` (or account menu).
  - `Profile` → `"Sell on Bazaarly"` row jumps to `Sell` tab.
  - `Profile` → `"Edit name"` / `"Change password"` push sub-screens (without bottom nav).
  - `Profile` → `"Log out"` clears session and returns to `Log in`.
- **Authenticated Admin (`role == "admin"`):**
  - App reads account role at sign-in (`46:1191`) and switches to the Admin shell.
  - 3-tab Bottom Navigation: **`Dashboard`** ↔ **`Users`** ↔ **`Profile`**
  - `Admin dashboard` → `"View all"` navigates to `Users` tab; tapping a user row opens `User details`.
  - `Users` → tap user → `User details` → `"Change role"` → `Change account role` → `Confirm account role change` → back to `User details` / `Users`.
  - `Users` → `User details` → `"Delete account"` → `Delete account confirmation` → back to `Users`.
  - `Admin profile` → `"Admin workspace"` jumps to `Dashboard`; `"Edit name"` / `"Change password"` push sub-screens; `"Log out"` returns to `Log in`.

### 7.2 Deep-Screen Feature Flows
- **Shop & Checkout Flow:**
  - `Shop` → tap search bar → `Shop · Search results` / `Shop · No matches` (`"Clear search"` resets query)
  - `Shop` → tap sort (`Newest`) → `Shop · Sort options` → select sort → `Shop · Price low to high` / `high to low`
  - `Shop` (or Search) → tap product card → `Product Detail` → adjust quantity (`1..stock`) → `"Continue to checkout"` → `Checkout` → `"Pay with Stripe"` (opens Stripe `checkoutUrl`) → returns to `Payment · Confirming` → `Payment · Paid` / `Cancelled` / `Failed` → `"Go to orders"` (`Orders` tab) or `"Back to shop"` (`Shop` tab).
- **Orders Flow:**
  - `My orders` (filter pills: `All`, `Pending`, `Paid`, `Expired` — note `Failed` has no filter pill!) → tap order row → `Order details`:
    - `Paid`: read-only summary
    - `Pending`: `"Resume checkout"` CTA (re-opens Stripe link while active)
    - `Expired` / `Failed`: `"Back to shop"` CTA
- **Seller Flow:**
  - `Sell` → `"Create a listing"` → `Create a listing` → `"Publish listing"` → `My listings · Published`
  - `Sell` → `"View my listings"` (or `In stock` / `Low stock` KPI cards) → `My listings` (`All` / `Low stock` filters)
  - `Sell` / `My listings` → tap product row → `Edit listing` → `"Save changes"` or `"Delete product"` → `Delete product confirmation` → `"Delete product"` (danger) or `"Go back"`.

---

## 8. Interactive Controls & State Coverage

### 8.1 Interactive Components & States Observed

| Component | States Defined in Figma | Missing States (Needs Design/Spec) |
| :--- | :--- | :--- |
| **Buttons** (`Primary`, `Secondary`, `Danger`) | Default; Disabled (`Create a listing` `36:789` uses `opacity: 0.42`; Brand board `7:271` uses `#131513` 12% fill + `#5B3A29` text) | Pressed/ripple state, in-button loading spinner state |
| **Text Inputs** (`Form / Text input`) | Default/populated; Error state on Brand board `7:279` (`1px #B5532F` border + `#B5532F` error helper text below) | Focus border state, disabled input state, password obscure/reveal toggle (`Icon / eye` exists in `33:35` but is unused) |
| **Filter Chips** (`Orders`, `My listings`, `Users`) | Active (`#294438` fill, `#F7F1E8` text) vs. Inactive (`#EEE5D8` fill, `#5B3A29` text) | — |
| **Sort / Role Option Rows** | Selected (`Icon / check` trailing) vs. Unselected (`Icon / right` trailing) | — |
| **Quantity Stepper** (`Coffee mug`, `Ceramic vase`) | Active `+`/`-` (`46×44` `#EEE5D8`), count text updates total | Disabled `-` at qty `1` or disabled `+` at `stock` max |
| **Bottom Navigation Tabs** | Active (`#EEE5D8` rounded tile + `#294438` icon/label) vs. Inactive (`#5B3A29` icon/label) | — |

### 8.2 Loading, Empty, Error & Disabled State Audit

| State Type | Explicitly Designed in Figma | Missing from Figma (Must Handle in App) |
| :--- | :--- | :--- |
| **Loading** | `Payment · Confirming` (`34:830`) acts as post-Stripe async wait screen. | **No skeleton loaders, shimmer placeholders, or button progress indicators** for Shop grid, My Orders, My Listings, Users list, Product Detail, or Auth/Form submissions. |
| **Empty** | `Shop · No matches` (`34:136`) with icon, message, and `"Clear search"` CTA. | **No empty states** for: Shop catalog empty, `My orders` empty (or empty filter result), `My listings` empty (new seller with 0 products), `Admin Users` empty / no search matches. |
| **Error** | Input error styling on `BRAND — 04 Components` (`7:279`: `#B5532F` border + caption); `Payment · Failed` (`34:912`); `Order · Failed` (`34:768`). | **No network/API error banners or retry screens**, no 401/403/500 error dialogs/snackbars, no "Product out of stock" (`stock == 0`) UI state, no inline validation screens on Auth/Sell forms. |
| **Disabled** | `"Publish listing"` on `Create a listing` (`36:789`, 42% opacity) and disabled button spec on `7:271`. | Disabled state for `Save changes` when untouched, quantity `-`/`+` bounds (`1` and `maxStock`), and self-delete prevention (`"You cannot delete yourself"` copy appears on `7:379` Brand Voice board, but no disabled/error UI is shown on `User details` `36:1113`). |

---

## 9. Responsive Layout Requirements

- **Reference Canvas:** `402 × 874` px (iPhone 17). All screens use fixed `24 px` horizontal padding (`354 px` inner width).
- **Safe Areas & System Chrome:** Mockup includes hardcoded `9:41` status bar (`top: 12`, `h: 20`) and home indicator (`top: 853`, `h: 4`). On real iOS/Android devices, replace hardcoded bars with native `SafeArea` + system bars, preserving `24 px` horizontal page margins.
- **Scrollability:** Figma frames position actions at fixed `y` coordinates (e.g., `top: 652` / `top: 714` on `874 px` height). On smaller viewports (e.g., `375 × 667` iPhone SE or small Android phones) and when the software keyboard opens on forms (`Log in`, `Create account`, `Create a listing`, `Edit listing`, `Change password`), **all screen bodies must be scrollable** (`SingleChildScrollView` / `ListView` with `resizeToAvoidBottomInset` handling) rather than fixed-positioned.
- **Product Grid (`Shop`):** 2-column grid with `14 px` horizontal spacing and `12 px` vertical spacing. Card width should be computed dynamically (`(screenWidth - 48 - 14) / 2`) rather than hardcoded `170 px`, maintaining proportional image height (`~112 / 170` aspect ratio or fixed `112 px` with flexible text area to prevent text overflow on larger font scales).
- **Text Scaling & Overflow:** Figma uses fixed widths and `whitespace-nowrap` on several titles (`Admin / User row`, `Orders / Order row`, `Summary` keys/values). Long product names, emails, or user names must use `Expanded`/`Flexible` with `maxLines` and `TextOverflow.ellipsis`.
- **Sticky Bottom Action Bars (`Product Detail`):** `Purchase actions` (`78 px` height + bottom safe area) must stay pinned at the bottom above the safe area while listing details scroll above it.

---

## 10. Unclear, Inconsistent, or Missing Design Specifications

1. **Postman API Documentation Unavailable (HTTP 404):**
   - The provided Postman URL (`https://documenter.getpostman.com/view/45891456/2sBYPwYXhx`) returns 404. While Figma's `00 API Map + Handoff` (`5:98`) lists high-level routes (`GET /products/shop`, `POST /orders`, `/products`, `/users`, `/auth/*`), **request/response schemas, query parameters (search, sort, filter), auth profile endpoints (`Edit name`, `Change password`), and `Admin dashboard` count/stats endpoints are unknown**.
2. **Guest vs. Authenticated Start Screen:**
   - `GET /products/shop` is marked `Public` in `5:98`, and `Shop` (`34:5`) shows a logged-in `AccountAvatar` (`"J"`). It is unclear whether the app launches on `Log in` (`36:272`) or opens directly on `Shop` in guest mode and prompts login at checkout/sell/orders.
3. **Product Detail Public Access Contradiction:**
   - `00 API Map + Handoff` (`5:106`) labels Product Detail as `GET /products/{id} — Bearer, owner`, yet buyers browse `Shop` and open Product Detail for items owned by other sellers. Needs API verification on whether buyers use a public endpoint or pass product data from `/products/shop`.
4. **Search & Sort Backend vs. Client-Side Filtering:**
   - `00 API Map + Handoff` (`5:150`) explicitly lists **`Search` under `NOT IN THE API`** (along with Cart, Shipping, Delivery, Payout, Refunds). Meanwhile, `Shop` includes `Search products`, `Sort options` (Newest, Price low/high), `My orders` filters, `My listings` `Low stock` filter, and `Users` search/role filters. Confirm whether these are client-side filtering/sorting on fetched lists or supported by API query params.
5. **Branding Guidelines vs. `03 — Bazaarly App` Discrepancies:**
   - **Navigation:** `BRAND — 04 Components` (`7:318–7:320`) specifies separate 3-tab Customer (`Shop / Orders / Profile`), 4-tab Seller (`Dashboard / Products / Add / Profile`), and header-strip Admin navigation. However, `03 — Bazaarly App` (`33:34`) unifies Customer + Seller into a **4-tab bar (`Shop / Orders / Sell / Profile`)** and gives Admin a **3-tab bottom bar (`Dashboard / Users / Profile`)**.
   - **Button/Input Height & Radius:** Brand board (`7:260`) specifies `48 px` height and `r=20` inputs on `Sand 60%`; `03 — Bazaarly App` (`33:35`) uses `52 px` height and `r=12` inputs on `Paper` (`#F7F1E8`) with `#D9D2C8` border.
   - **Disabled Button Style:** Brand board (`7:271`) uses `#131513` 12% fill with `#5B3A29` text; `Create a listing` (`36:789`) uses `#294438` at `42%` opacity.
   - **Status Chip Colors:** Brand board (`7:283–7:290`) uses pastel tints (`#EFE0C8`, `#DCE5D8`, `#E7DECF`, `#F3D9CE`); `03 — Bazaarly App` (`33:128–33:134`) uses solid `Forest` (`Paid`), `Sand` (`Pending`), `Oat` (`Expired`), and `Terracotta` (`Failed`).
   - **Typography Scale:** Brand board (`7:127`) uses 28/20/16/14/12/11; `03 — Bazaarly App` uses 40/34/22/17/15/13/12.
6. **Unused / Inconsistent UI Elements in `03 — Bazaarly App`:**
   - `Icon / eye` (`33:105`) exists in `33:35` for password visibility toggling, but is omitted on `Log in`, `Create account`, and `Change password` password fields.
   - `Product Detail` has a `Quantity control` stepper on `Coffee mug` (`34:189`) and `Ceramic vase` (`34:283`), but a static `Quantity: 1` row on `Wireless headphones` (`37:877`) and `Desk lamp` (`37:918`).
   - `My orders` filter chips include `All`, `Pending`, `Paid`, `Expired`, omitting `Failed` even though `Failed` orders appear in the list (`34:505`) and have a detail screen (`34:768`).
   - `Profile` (`36:416`) and `User details` (`36:1131`) place an `AccountAvatar` (`#EEE5D8`) directly inside a card that also has `#EEE5D8` fill, causing zero contrast between avatar circle and card background.
   - `Admin` `Change account role` (`36:1167`) shows `Admin` checked while offering `"Grant admin access?"` on the next screen (`36:1275`) for a user whose current role is `User` (`36:1139`).
   - No `0 in stock` / `Out of stock` state is designed for `Shop` cards or `Product Detail`.
   - `Stripe` return mechanism (deep link / custom URI scheme vs. in-app WebView vs. polling) is not specified in Figma and depends on backend redirect behavior (`GET /payments/success`, `GET /payments/cancel`).
