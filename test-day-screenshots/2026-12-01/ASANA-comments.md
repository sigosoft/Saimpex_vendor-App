# Asana comments to paste (Saimpex_V2, tasks for Stephy RN)

Attach the screenshots named under each task; they're in this folder.

---

**Vendor app: home doesn't refresh order status or tab counts**
Fixed in vendor PR #153, merged 2 Dec.
- The home listens to the live order-status event, so changes from the kitchen, the customer or the driver show without a refresh.
- Every tab shows its count.
- Phone: a customer cancel left Pending in about 3 s.

Screenshots:
- Before: `vendor-tabcounts-before-only-selected-tab.png`
- After: `vendor-tabcounts-after-all-tabs.png`, `vendor-live-refresh-after-cancel-removed-in-3s.png`

**Vendor app: home top section should scroll; hide oversized auto-accept section**
Fixed in #153, merged 2 Dec.
- Only the top bar stays fixed; the cards and stats scroll away.
- The Auto-Accept card is gone; its switch is now in Settings › Business settings.
- "Mark as busy" is unchanged, on My Restaurant.

Screenshots:
- Before: `vendor-home-before-fixed-top-autoaccept-card.png`
- After: `vendor-home-after-no-autoaccept-card.png`, `vendor-home-after-top-scrolls.png`

**Vendor app: failed accept closes spinner without an error message**
Fixed in #153.
- A red popup now shows the server's reason, e.g. "Order not found or already accepted".
- Reject, Ready and Prepare do the same.

Screenshot: `vendor-failed-accept-popup-full-height-then-fixed.png` (first version; the popup now fits its text).

**Vendor app: pop-ups don't close automatically after an action**
Fixed in #153.
- Success popups close by themselves after 2.5 s (checked on the phone, ORD-001593).
- Error popups stay until closed.
- Every × is now easy to tap.

Screenshots: `vendor-success-popup-x.png`, `vendor-reject-sheet-x.png`

**Vendor app: no printer shows a raw "platform exception"**
Fixed in #153. It now says "Printing failed. Check that the printer is on and paired." (EN/FR/AR).

No screenshot: there is no printer to test with.

**Vendor app: replace the leftover template view icon**
The iOS app icon, the web favicon and the web icons were still Flutter's default logo. They're replaced with the Saimpex icon:
- vendor PR #163
- kitchen PR #31 (iOS icon)

Needed: a 1024 px master of the vendor icon for a sharp App Store icon.

**Mobile apps: add Firebase Crashlytics**
- **Vendor:** done (#153, merged).
- **Kitchen:** code merged (#27). It switches on once `com.saimpex.kitchen` is registered in Firebase and its `google-services.json` is added (backend issue #208).
- **Delivery:** already had it.
- **Customer (Saimpex-V2):** done, sigosoft/Saimpex-V2#72 (merged 3 Dec).

**Log the vendor app bugs with before/after screenshots**
All screenshots are in `test-day-screenshots/2026-12-01/` in the vendor repo. Kitchen ones:
- Prepare wrong order: before `kitchen-prepare-wrong-order-before.png`, after `kitchen-prepare-right-order-after-and-print-failed-toast.png`
- Pre-order number: before `kitchen-preorder-no-number-before.png`, after `kitchen-preorder-number-after.png`
- Offline: `vendor-offline-retry.png`, `kitchen-offline-retry.png`

**New-order alert plays only on the latest logged-in device / not on web**
Backend: the server keeps one push token per user. Filed as praveensigo/saimpex-backend-new#205.

**Kitchen: grouping key merges portions (#148)** and **Arabic/French FAQ text garbled (#148)**
- Backend #148, still open.
- The kitchen app already keeps the portions apart.

**Dev demo data for testing**
Filed as backend #208: portions/extras at food.01, French names, driver records, OTP test numbers, kitchen Firebase app.

---

## Update, 4 Dec

**Mobile apps: add Firebase Crashlytics**
Done in all four apps:
- Customer: sigosoft/Saimpex-V2#72, merged 3 Dec.
- Vendor: #153.
- Kitchen: on since 1 Dec, project `saimpex-kitchenapp`.
- Delivery: already had it.

Reports come from release builds only. Not yet confirmed in the Firebase console.

**Vendor app: replace the leftover template view icon**
Merged 3 Dec (#163; kitchen #31).

**R3-BUG-015 Edit working hours**
Fixed in #160, merged 3 Dec. Tapping a day opens its editor (phone checked).
Screenshot: `../2026-12-02/vendor-working-hours-tap-day-opens-editor.png`

**R2-BUG-059 Accept two pending orders in a row**
- The second order stays ready after the first Accept (live refresh, #153; phone checked 2 Dec).
- The prep-time choice on Accept needs a decision.

Screenshots: `../2026-12-02/vendor-accept-two-1-before-both-pending.png`, `-2-second-card-ready.png`, `-3-both-accepted.png`

**HS-04 Times in the phone's zone**
- Vendor: done (#154).
- Customer: Sharvin's fix on main, plus sigosoft/Saimpex-V2#73 for pre-orders and the remaining screens. A pre-order for "8-10 AM" from a phone on India time was sent as 02:30 GMT. #73 is open, not phone-checked.

**HS-06 Laundry weight step (LNWNZEUA)**
The app shows the weight step when the server marks the booking per-kg. The server only accepts the unit spelled exactly `kg` / `per kg`, so this service's unit is likely spelled differently. Backend praveensigo/saimpex-backend-new#234.

**HS-12 Car wash detail (CWAHTRQL)**
The service card now shows when the booking has no vehicles (vendor #168, open). The missing vehicles for this booking need a server check (carwash.27).

**HS-15 New booking push / tab count**
- Vendor #167 (open): `new_service_booking` now rings as "New booking!".
- Tab count after Accept: no cause found in the code. It needs a repro with a service vendor login.

**HS-16 Home-service small issues**
- Vendor #165 (open): My Cleaners search; cleaner phone shown as 8 digits `+222 XX XX XX XX`; 60 s upload timeout.
- Not done: word wrap ("Blanke / t"), which needs the screenshot; the first-open language (Arabic now), which needs a decision.

**HS-24 Chat (laundry)**
- Customer sigosoft/Saimpex-V2#74 (open): laundry, car wash and cleaning chats sent no vendor id, so messages never reached the vendor. Fixed, and a failed message no longer looks sent.
- No push for chat: backend #219.

**BUG-028 Accept timeout**
Needs a decision on the time limit; then a backend job, and an app countdown.

**Earnings "View All"**
Waiting for the team's OK to replace it with inline load-more (no backend change needed).
