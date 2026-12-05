# SAIMPEX V2: test report for the Customer, Kitchen and Delivery apps (4–5 Dec 2026)

## Setup
- **Server:** dev (`https://dev.saimpexenterprise.com`).
- **Phone:** Samsung M11 (Android).
- **Test restaurant:** Le Méchoui du Ksar (vendor 49, food.01).
- **Test customer:** Mokhtar Ould Bah (customer.21).

**How much was tested**
- **Kitchen:** the full app.
- **Customer and Delivery:** targeted checks of the fixed bugs only, not a full pass.

**Dev is not running the latest backend.** The 4 Dec backend fixes (PRs #250 and #251) are merged into `main`, but dev is deployed by hand (hPanel) and has not been deployed since. Every item marked **"waits for dev deploy"** below is finished in the code but cannot work on dev yet.

## Summary

| App | Build tested | Result |
|---|---|---|
| Kitchen | 1.0.6 (9), release, signed (also as AAB) | ✅ No crashes, no app errors. 2 features wait for the dev deploy |
| Customer | debug build of `fix/item-note-to-cart` (PR #93) | ✅ Dish note sent. ❌ Checkout shows a server error (backend, fixed on `main`, waits for dev deploy) |
| Delivery | release build of `fix/courier-cards` (PR #67, merged) | ✅ Each order shown once in Available |
| Vendor (used in the flow) | 1.0.10 | ✅ Order flow works. ❌ Background push handler fails in release builds (fix in PR #171) |

## Kitchen app 1.0.6 (9)

**Build checks**
- `flutter analyze`: 0 errors. `flutter test`: 54 passed.
- The APK on the phone is the same file as the client APK (same SHA-1).
- The AAB is signed with the Sigosoft key, the same certificate as the APK.

| # | Check | Result | Evidence |
|---|---|---|---|
| K1 | Cold start; New Orders, Preparing, Ready For Pickup and Items tabs | ✅ Pass | Logcat: no crash, no Dart error |
| K2 | No internet: start the app | ✅ Pass | "No Internet Connection" + Retry after about 15 s, no endless loading (5 Dec) |
| K3 | A vendor-accepted order appears in New Orders | ✅ Pass | ORD-001676 (Thieboudienne), ORD-001677 (Lamb Couscous) |
| K4 | Customer's dish note shown to the kitchen | ✅ Pass (as an order note) | "Thiéboudiène: E2E Kitchen note - no onions", "Couscous à l'agneau: E2E2 dish note no salt" under **Order Notes** |
| K5 | Dish note as its own orange line under the dish (card, Items view, ticket) | ⏳ Waits for dev deploy | Dev does not return `item_note` yet (backend #250). Code done; unit tests pass |
| K6 | Timer counts from vendor accept (R2-BUG-052) | ⏳ Waits for dev deploy | Dev does not send `accepted_at` yet, so the timer counts from placed time (30 min dishes: 24:41 left at 5 min after placing). The overdue count-up and red banner work |
| K7 | Items view groups the same dish across orders | ✅ Pass | "1 × Thieboudienne, Orders #ORD-001676 (×1)" |
| K8 | Full and Half portions of one dish stay on separate rows (#148) | ✅ Unit test. ⏳ Not tried on the phone | No dish with two portions on dev (see #208) |
| K9 | Prepare Order is its own accessible button | ✅ Pass (2 Dec) | `android.widget.Button` "Prepare Order", clickable and focusable |
| K10 | Mark As Ready is its own accessible button | ✅ Pass (5 Dec) | `android.widget.Button` "Mark As Ready", clickable, focusable, enabled, bounds [230,749][671,824] |
| K11 | Overdue alarm banner | ✅ Pass | "Order #ORD-001676 is overdue by 158:49" + Acknowledge |

## Customer app (targeted)

| # | Check | Result | Evidence |
|---|---|---|---|
| C1 | Dish remark sent with add to cart (BUG-002) | ✅ Pass | `POST customer/catalog/cart/add … item_note: E2E2 dish note no salt` → 200 OK |
| C2 | Cart shows one line, quantity 1, correct totals | ✅ Pass | 320 + 50 delivery = 370 MRU |
| C3 | "Pay after delivery" blocked while a previous order is unpaid | ✅ Pass | "Réglez d'abord votre commande précédente" |
| C4 | Place order, cash on delivery | ❌ Fail on dev (backend) | The order **is created** (ORD-001676, -001677), but the app gets 500 "CustomerStatusPush::notify() undefined" and shows an error. Fixed in backend PR #251 (`main`). Waits for dev deploy |
| C5 | Dish note reaches the restaurant | ✅ Pass (as an order note) | Vendor "Customer notes" and Kitchen "Order Notes" show it |

## Delivery app (targeted)

| # | Check | Result | Evidence |
|---|---|---|---|
| D1 | Same order shown several times in Available | ✅ Fixed (PR #67, merged 4 Dec) | ORD-001670 and ORD-001668 each shown once after scrolling, 3 pull-to-refreshes and switching tabs |
| D2 | Page 2 of Available | ⏳ Not checked | Dev had only 2 available orders |

## Vendor app 1.0.10 (used in the flow)

| # | Check | Result | Evidence |
|---|---|---|---|
| V1 | New order pop-up, Pending list, order details | ✅ Pass | "New order! ORD-001677, 370.00 MRU" |
| V2 | Accept order → order appears in Kitchen | ✅ Pass | ORD-001676, ORD-001677 |
| V3 | Customer notes in order details | ✅ Pass | Note box shown |
| V4 | Push while the app is in the background or closed | ❌ Fail | Logcat: "To closurize `onBackgroundMessage` … it must be annotated". Fix: PR #171 (`@pragma('vm:entry-point')`), not yet tested on the phone |

## Open after this report
1. **Deploy backend `main` to dev (hPanel), with the 4 Dec migrations.** Then re-test K5, K6 and C4, and the FAQ / refund policy text in Arabic and French (#148).
2. **Not yet tested on the phone:**
   - K8, once a dish with Full and Half portions exists (#208);
   - D2;
   - V4, which needs a release build of #171 and the vendor signing key `playstore_key`. That key is missing on the build PC.
