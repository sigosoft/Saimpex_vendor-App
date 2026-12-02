# Backend requests from the vendor + kitchen app work (1 Dec 2026)

**For:** Praveen / Kiran, repo `praveensigo/saimpex-backend-new`, branch `integration/v2`.
**From:** Stephy (vendor app, kitchen app).

**Context:**
- All items were checked against `integration/v2` at `01b526613` and on the dev server with food.01 (vendor 49).
- The app side is already fixed or protected wherever it could be (vendor PR sigosoft/Saimpex_vendor-App#153, kitchen PR sigosoft/Saimpex-Kitchen-App#27).
- What's below needs the backend.

---

> **Recheck on dev, 1 Dec 16:45:**
> - **Fixed:** #1 per-device push tokens; #5 refusals now HTTP 409 with a message.
> - **Still open:** #3 FAQ / refund text is still double-encoded (#148 open); #6 demo data (Garden Salad FR/AR, portion dishes, stale Ready orders).
> - **Can't be checked from the apps:** #2 push types, #3 group_key and restaurant scoping, #4 raw exceptions. Please confirm these.
> - Also: **`integration/v2` on GitHub has no commit after 12 Nov** and no changelog entry for these changes. Please push and log them.
> - Question: does a vendor login **without** `fcm` clear that device's token? The phone missed one push right after such a login.

## 1. [P0] Push tokens: one per user, so only the last device gets new-order alerts

**Asana:** "New-order alert plays only on the most recently logged-in mobile device; the vendor web panel and other devices stay silent."

**What happens**
- The vendor's push token lives in a single column, `users.fcm`. Each login overwrites it, so only the most recently logged-in phone gets the new-order push.
- Logout sets `users.fcm = ''` (`LoginController::logout`), so logging out of one device silences every device.
- The **vendor app and the kitchen app log in as the same user**, so logging into one takes the push away from the other.
- Senders read that one column, for example:
  - `customer/OrderController::cancelOrder`: `DB::table('users')->where('id', $vendorUserId)->value('fcm')`
  - `kitchen/OrderController::prepareOrder` / `markAsReadyOrder`
  - the new-order flow.

**Needed**
1. A per-device token table, e.g. `user_devices` (`user_id`, `app` = vendor | kitchen | web, `fcm_token`, `device_id`, `last_seen_at`).
2. Login and `updateFcmToken` **add or update** this device's row.
3. Logout removes **only this device's** row.
4. Every vendor push goes to **all** of the vendor user's tokens (FCM multicast). Drop invalid tokens when FCM reports them.
5. The vendor **web panel**: web push, or a browser notification from its existing Pusher channel, for new orders.

**App side:** no change needed. The apps already send their token at login.

---

## 2. [P1] Customer cancellation is pushed as a "new order"

**What happens**
- `customer/OrderController::cancelOrder` sends the vendor push with `type => 'other_order_request'`, the same type as a new order, and title "Order Cancelled!".
- So the vendor app rang a **"New order!"** popup for an order that no longer exists (dev, ORD-001588 / ORD-001589).

**Needed:**
- Its own type, e.g. `order_cancelled`, plus `status => '10'` and `order_code` in the data.
- The push title/body in the vendor's language.

**App side:** #153 now treats pushes with status 10 or cancel wording as a cancellation (only refreshes the list). A proper type is still needed.

**Same problem for the kitchen's pushes (found 1 Dec, 16:01):**
- `kitchen/OrderController::prepareOrder` sends "Order preparation started!" to the vendor with `type => 'other_order_request'`.
- `markAsReadyOrder` does the same with "Order is ready for pickup!".
- The vendor app rang **"New order!"** for ORD-001593, which was already accepted.
- **Needed:** a status type, e.g. `order_status_changed`, with `status` (3 / 4) and `order_code` in the data.
- **App side:** #153 (`6773fdd`) now treats every `other_order_request` as an update, never a new order. New orders already use `new_order_request` (`VendorNewOrderNotifier`).

---

## 3. [P1] Issue #148 (still open)

All from praveensigo/saimpex-backend-new#148:

1. **Kitchen `group_key` merges portions:** Full and Half of the same dish get the same `group_key`. The kitchen app adds the portion to the key as a workaround (`item_grouping_test`), but the server key should include the portion.
2. **Kitchen/vendor order actions not scoped to the restaurant (security):** `prepareOrder`, `markAsReadyOrder` and the vendor accept/ready endpoints must check that `orders.vendor_id` is the caller's vendor.
3. **Arabic and French FAQ / refund-policy text is garbled** (double-encoded in the database). The apps show what they receive.

---

## 4. [P2] Raw exception text sent to users

`customer/OrderController::cancelOrder` returns `message_en/fr/ar => [$e->getMessage()]` on any error. A database or PHP exception message reaches the customer's screen.

**Needed:** log the exception; send a generic translated message instead.

The same pattern is worth a grep across controllers: `getMessage()` inside `Response::send(false, …)`.

---

## 5. [P2] Refused actions return HTTP 200 with `status: false`

**Seen on:**
- `acceptRestaurantOrder`: "Order not found or already accepted".
- Kitchen `prepareOrder` / `markAsReadyOrder`: when the order already moved.

**Needed:** the apps now handle this (they show the server's message), so nothing breaks. A 409/422 status would still be clearer. Please keep `message_en/fr/ar` filled on these replies; the apps show it.

---

## 6. Admin / demo data on dev (Praveen)

- **food.01** (Le Méchoui du Ksar, vendor 49): add a few dishes **with portions, options and extras**, so the kitchen board's portion/option/extra display can be tested.
- **"Garden Salad"** has no French name.
- **Demo drivers have no delivery records**: blocks the earnings check.
- **B-1:** 90000201 / 90000202 aren't test-OTP numbers on dev. Add them to `OTP_TEST_NUMBERS` in the dev `.env`, or share which numbers are.
- **Stale orders at food.01:**
  - ORD-001541, -001500 and -001489 are 3–4 weeks old and still in Ready For Pickup.
  - Today's test orders ORD-001573 to -001593 can be cancelled.
- **Kitchen app in Firebase:** register the Android app `com.saimpex.kitchen` in the Firebase project and share its `google-services.json`. That switches on Crashlytics, already wired in on PR #27.

---

## 7. Still open from earlier drafts

`issue-drafts-vendorapp-backend-2026-11-05.md` (repo root) has earlier drafts not re-checked today:
- Restaurant Update Stock vs the customer-visible stock.
- Vendor pushes in English only.
- Deleted chat still counted in unread.
- Prescription order detail missing address / payment type / rider.
- Local store vendor sees 0 products.

Please confirm which are fixed.
