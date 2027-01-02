# SAIMPEX V2 Vendor App: Developer Handover

> **Read first:** the complete V2 scope, [`praveensigo/saimpex-backend-new` → `docs/V2_COMPLETE_SCOPE.md`](https://github.com/praveensigo/saimpex-backend-new/blob/integration/v2/docs/V2_COMPLETE_SCOPE.md). Then this handover, then the API change log.
> **Owner:** **Sharvin** from 31 Oct night (also owns the customer, delivery and kitchen apps). Built until then by Stephy. Week-by-week task list to the 1 Dec launch: [`docs/TEAM_ASSIGNMENTS.md`](https://github.com/praveensigo/saimpex-backend-new/blob/integration/v2/docs/TEAM_ASSIGNMENTS.md).

Last updated: 31 Oct 2026. Branch at time of writing: `fix/save-item-variants-options` (HEAD `706c74e`).
Repo: `sigosoft/Saimpex_vendor-App`. Flutter, for **Android and iOS**; **Android first** (decided 31 Oct). iOS builds but is not set up for release yet.

Binding product decisions live in the backend repo:
**`praveensigo/saimpex-backend-new/docs/V2_DECISIONS_AND_PLAN.md`**.
Where that file differs from the V2 scope PDF, the FRD or V1 behaviour, that file wins.

Status words used in this document:

- **Done**: screen exists and calls a real API end to end (read in code; not always tested on a device).
- **Partial**: screen exists, but some actions are missing, mocked or not sent to the API.
- **Not started**: no screen or no code.
- **Unverified**: code was not read closely enough, or depends on server behaviour that was not checked.

---


## Team communication (read first)

Five computers build SAIMPEX V2 in parallel: backend API (Praveen's Mac), customer app, vendor app, delivery + kitchen apps, admin panel. They stay in sync through two shared files in the backend repo:

| What | Where | When to read it |
|---|---|---|
| **Complete final scope — read first** | [`docs/V2_COMPLETE_SCOPE.md`](https://github.com/praveensigo/saimpex-backend-new/blob/integration/v2/docs/V2_COMPLETE_SCOPE.md) | Before you start building anything; it describes every app and rule |
| **API change log** — every API change, which apps must act, where it's documented | [`praveensigo/saimpex-backend-new` → `docs/API_CHANGELOG.md`](https://github.com/praveensigo/saimpex-backend-new/blob/integration/v2/docs/API_CHANGELOG.md) (branch `integration/v2`) | Every day before you start; look for `[vendor]` |
| **Client decisions + build plan** | [`docs/V2_DECISIONS_AND_PLAN.md`](https://github.com/praveensigo/saimpex-backend-new/blob/integration/v2/docs/V2_DECISIONS_AND_PLAN.md) | Before building any feature; it overrides the scope PDF |
| **API contracts** | [`docs/SAIMPEX_V2_CUSTOMER_API.md`](https://github.com/praveensigo/saimpex-backend-new/blob/integration/v2/docs/SAIMPEX_V2_CUSTOMER_API.md) | When wiring an endpoint |

This file's **"Backend updates since this handover"** table (at the end) repeats the entries that concern this app.

**Need something from the backend?** Open a GitHub issue in `praveensigo/saimpex-backend-new` titled `[vendor-app] <short description>`: the screen, the endpoint, what you sent, what you got, what you need. Don't build against a guessed contract. Product questions go to Praveen; answers are recorded in the decisions doc.

**Changing something other teams depend on** (e.g. a push payload this app sends or expects, a shared asset)? Add a line to the change log via the backend owner, or mention it in an issue, so every team sees it.

## 1. Purpose and overview

The vendor app is used by SAIMPEX merchants to run their store from a phone:

- receive and process orders (accept, reject, prepare, mark ready, self-pickup complete);
- manage the catalogue (menus/sections, items, variants and option groups, stock, availability);
- manage their own delivery boys (drivers);
- see earnings, payouts and reports;
- chat with customers (text and voice);
- receive push notifications;
- print order receipts on a Bluetooth thermal printer (Android only).

One app serves all vendor types. After login the app opens a section based on the `vendor_type` the server returns.

| Server `vendor_type` | Meaning | App section | Section code |
|---|---|---|---|
| 1 | Food / restaurant | Grocery/Restaurant | `lib/view/`, `lib/controller/` |
| 2 | Grocery | Grocery/Restaurant | same |
| 11 | Local store | Grocery/Restaurant screens on the `localStore*` endpoints (`feature/vendor-routing`) | same |
| 3 | Pharmacy | Pharmacy | `lib/pharmacy/` |
| 4 | Water | Water | `lib/water/` |
| 10 | Gas | Water design on the `water*` endpoints (backend #84, on dev). One-time orders + refills: subscription tabs, stock controls and the returnable toggle are hidden for gas; orders show "N empty cylinders to collect" (`feature/gas-on-water`) | `lib/water/` (`WaterApi.isGas`) |
| 9 | Home cleaning | Home Cleaning on the `service*` endpoints (V6, V15, V16) | `lib/home_cleaning/` |
| 7 | Laundry | Service section shared with home cleaning (V14, §3.5b); retested on a device 4 Nov | `service*` |
| 8 | Car wash | Service section shared with home cleaning (V14, §3.5b); retested on a device 5 Nov | `service*` |

Mapping code: `lib/utils/vendor_app_type.dart` (`VendorAppTypeX.fromVendorType`). Navigation: `lib/utils/vendor_app_router.dart`.

### What V2 decisions mean for this app

From `V2_DECISIONS_AND_PLAN.md` (sections 3, 5, 7, 9, 11):

| Decision | What the vendor app must do | Current state |
|---|---|---|
| **Local Store = any local shop** (bakery, fish, meat, stationery...) | Local store vendors get a working catalogue and orders. Backend has dedicated `localStore*` endpoints. | Not wired. App sends local store vendors to the grocery screens and grocery endpoints. |
| **Restaurant menu editing: easy and advanced, with menu images** | Simple add/edit for quick changes; advanced mode for variants, option groups (min/max), extras, images per menu/variant/option. | Add item sends variants/options/images (commit `bdb7b23`). Edit item does **not** send them yet. |
| **Pharmacy stock and price come from the APIs** | Inventory screens read and write stock/price through the API only; no local or hard-coded values. | ✅ Inventory list/detail/stock use the API, and since V11 the quotation screen reads stock and price from `pharmacyMenuItems` (the mock medicine list is gone). |
| **Vendors manage their own drivers** | Keep Delivery Boys screens (list, add, edit, delete). Note: the FRD says the opposite; the decisions file wins. | Done for grocery/restaurant and pharmacy. Water: list and add screen exist; flows unverified. |
| **Pre-order reminder 30 min before** scheduled time; driver requested when Ready or 15 min before | Show scheduled orders, show the scheduled time on cards, handle the reminder push. | Not started. Contract pending from backend (phase 2). |
| **Grocery substitution, auto-accepted after 10 min** | Vendor proposes a replacement item per order line; show pending/accepted/auto-accepted state. | ✅ Done (V2, `feature/v2-substitution`). |
| **Balance adjustments visible in Earnings** | Show admin add/deduct entries with note, amount, balance after, date. | **Done (V4, branch `feature/earnings-adjustments`). Empty state checked on the emulator against dev in EN and AR (restaurant Majlis has no adjustments yet); a list with real entries not yet seen.** `lib/utils/widgets/balance_adjustments_section.dart` on the Payouts tab of all three earnings screens. Built without a Figma screen. |
| **EN / FR / AR, Arabic right-to-left** | All strings translated; RTL layout correct. | All sections use `S` (EN/FR/AR). Pharmacy toasts and labels translated on 4 Nov (P15). FR/AR wording is machine-written: needs the SAIMPEX Arabic review. |
| **Printing: generic** (no specific device) | Receipt printing should work with common ESC/POS printers. | Android Bluetooth ESC/POS works for grocery/restaurant orders. No iOS. Not in pharmacy/water. |
| **API responses carry `message_en/fr/ar`** | Show the message in the current app language. | Done in login and profile; other screens vary (unverified per screen). |
| **Figma is the design source** | Build screens as designed. Anything without a Figma screen: same style, and list it as "built without a Figma screen". | Figma page "Vendor Apps & Driver App" (node `5:4744`) in file `gcPrdiT2s5VbO51zOdwT36`. Developers must not edit Figma. |

---

## 2. Setup on a new machine

### 2.1 Tools

| Tool | Version |
|---|---|
| Flutter | `>= 3.44.0` required by `pubspec.lock`. Last built with **Flutter 3.47.9 stable, Dart 3.13.7**. |
| Dart SDK constraint | `^3.10.4` (`pubspec.yaml`) |
| Java (Android) | 17 (`android/app/build.gradle.kts`, `jvmTarget = 17`) |
| Android | `minSdk`/`targetSdk` follow Flutter defaults |
| Xcode | Only for iOS runs (see 2.5) |

No FVM or `.tool-versions` file is committed.

### 2.2 Clone and run

```bash
git clone https://github.com/sigosoft/Saimpex_vendor-App.git
cd Saimpex_vendor-App
git checkout fix/save-item-variants-options   # until it is merged to main
flutter pub get
# Add android/app/google-services.json first (see 2.4)
flutter run            # Android device or emulator
```

Localisation files are generated by `flutter_intl` / `intl_utils` into `lib/generated/`. After editing `lib/l10n/intl_*.arb`, regenerate with:

```bash
dart run intl_utils:generate
```

(or the Flutter Intl IDE plugin). Generated files are committed.

### 2.3 Server / base URL

There are no build flavours and no `.env`. The server is set in code:

- `lib/configs/ApiConfigs.dart`
  - `ApiConfigs.BASE_URL` = `https://dev.saimpexenterprise.com/api/vendorapp/` (DEV/test, active)
  - `ApiConfigs.IMAGE_URL` = `https://dev.saimpexenterprise.com/storage/`
  - Live: build with `--dart-define=SAIMPEX_LIVE=true` (switches `BASE_URL` and `IMAGE_URL` to `https://api.saimpexenterprise.com/...`). Without it the app uses dev. Do not edit the URLs by hand.
- To point at a local Laravel server, change both values (for an Android emulator use `http://10.0.2.2:8000/api/vendorapp/`). Do not commit that change.
- Pusher (chat realtime) app key and cluster are hard-coded in `lib/configs/PusherConfig.dart`. Channel names there must match the backend broadcast channels.

The backend for V2 is `praveensigo/saimpex-backend-new`, branch **`integration/v2`**. Vendor app routes are in `routes/vendorapp.php` (prefix `vendorapp/`, Sanctum auth).
Some app commits need a backend branch that may not be deployed to DEV yet (for example the profile OTP commit says "Needs backend branch feat/vendor-profile-otp"; that work is now in `integration/v2`). Check that DEV runs `integration/v2` before you report a bug.

### 2.4 Firebase

The app calls `Firebase.initializeApp()` at start (`lib/main.dart`) and uses Messaging, Crashlytics and Analytics.

- Android: `android/app/google-services.json` is **gitignored**. Get it from the SAIMPEX Firebase project (ask Praveen) and put it in `android/app/`. Without it the Android build fails.
- iOS: there is **no** `ios/Runner/GoogleService-Info.plist`. iOS will crash at start until one is added.

### 2.5 Signing and release

- Android `applicationId` is `saimpex.vendor`. Version is in `pubspec.yaml` (`1.0.6+7` now).
- **Release signing** (`android/app/build.gradle.kts`): reads `android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`; gitignored with `*.jks` / `*.keystore` / `playstore_key`). Without that file, release builds fall back to the debug key (fine for test APKs, not for Play Store). Store build: `flutter build appbundle --release --dart-define=SAIMPEX_LIVE=true`.
- **`playstore_key` was committed** (commit `218d66e`, Mar 2026) and is in the public repo history. It is untracked and ignored since `chore/release-keys` (7 Nov). Treat it as exposed: if it is the live upload key, reset the upload key in Play Console (Setup › App signing › Request upload key reset); rewriting git history and making the repo private are owner decisions (launch keys checklist). Get the keystore and passwords from Praveen privately; never commit them.
- iOS bundle id is still the template value `com.example.saimpexVendor` (`ios/Runner.xcodeproj/project.pbxproj`). Not set up for App Store.
- `ApiConfigs.iosAppStoreId` is a placeholder (`123456789`).

### 2.6 Tests

`test/backend_invoice_print_test.dart` tests printing (§3.7). The Flutter template counter test was removed (`fix/small-cleanups`). There is no CI.

**Imports must match the file names' case.** Many imports used `Utils/Utils.dart`, `Home/Home.dart`, `Login/Login.dart`… while the files are `utils/utils.dart`, `home/home.dart`, … That works on macOS and Windows but not on Linux (or CI), where `flutter analyze` showed ~436 errors. All 68 were fixed (`fix/small-cleanups`); on Linux the analyzer now shows 0 errors. The splash screen no longer prints the login token.

---

## 3. Architecture

### 3.1 Folder map

```
lib/
  main.dart                 App start: Firebase, locale, GetMaterialApp, RTL wrapper
  configs/                  ApiConfigs (URLs + all endpoint names), Dioclient, RetryInterceptor,
                            PusherConfig, secure_credentials
  controller/               GetX controllers for the Grocery/Restaurant section (and shared ones)
  model/                    JSON models (hand-written, fromJson/toJson)
  view/                     Grocery/Restaurant screens: home, restaurant (menu/items), basket,
                            chat, settings (earnings, coupons, delivery boys...), profile, reports,
                            payout, notifications, login, otp, splash
  pharmacy/                 Pharmacy section: controller/, model/, view/
  water/                    Water section (also used for gas): bindings/, controller/, model/,
                            core/ (colours, assets, routes), view/, water_app_shell.dart
  home_cleaning/view/       Home Cleaning section (UI only)
  utils/                    utils.dart (storage, toasts, dialogs), vendor_app_type.dart,
                            vendor_app_router.dart, localization_service.dart, order_fulfillment.dart,
                            printing/, widgets/
  resources/colors.dart     Shared colours
  l10n/                     intl_en.arb, intl_fr.arb, intl_ar.arb (source strings)
  generated/                Generated S class (do not edit by hand)
  assets/                   Images and fonts (plus per-section asset folders under water/,
                            pharmacy/, home_cleaning/)
```

The three sections were built by different people at different times, so style differs:

- Grocery/Restaurant: classic `controller/` + `view/` + `model/` at the top of `lib/`.
- Pharmacy: own `controller/` and `model/`, but many screens call `DioClient` directly from the `State` class.
- Water: GetX with a binding (`lib/water/bindings/home_binding.dart`) and its own route constants (`lib/water/core/routes/app_routes.dart`).
- Home Cleaning: plain `StatefulWidget`s with hard-coded lists.

Follow the pattern of the section you are working in. Do not refactor across sections without agreement.

### 3.2 State management

GetX (`get: ^4.7.2`). Controllers extend `GetxController` and call `update()`; views use `GetBuilder` / `Get.put` / `Get.find`. Navigation uses `Get.to`, `Get.off`, `Get.offAll` and sometimes `Navigator.push`.

### 3.3 Networking

- `lib/configs/Dioclient.dart`: singleton `DioClient` around Dio. 20 s timeouts. Adds `Authorization: Bearer <token>` from storage on every non-login request. Has a logging interceptor (logs requests, headers and bodies in debug). Also compresses images before upload.
- `lib/configs/RetryInterceptor.dart`: retries and silent re-login. On a 401 it logs in again with the saved username and the password from secure storage. When offline it waits at most 12 s for the connection, then lets the error through (it used to wait forever, so loaders never stopped).
- **Errors shown to the user** (`fix/error-handling`): show only `friendlyError(e)` (`lib/utils/app_error.dart`, also exported from `utils.dart`): the server message in the app language, else localized no internet / timed out / server problem / generic. Never `e.toString()`, the URL or exception text; keep `debugPrint` of the raw error for developers. `serverMessage(body)` reads the envelope message by language key.
- **Loading and failed loads**: wrap a screen's loader in `LoadingTimeout(onRetry: load)` (`lib/utils/widgets/error_retry_view.dart`): after 30 s it shows "Taking too long" + Retry. When a load fails, show `ErrorRetryView(message:, onRetry:)` instead of the empty state ("No orders found" only when the list is really empty). Release builds show a friendly box with Retry instead of the red/grey error screen (`main.dart`).
- `lib/configs/secure_credentials.dart`: password kept in `flutter_secure_storage` (Keychain/Keystore). Older plain-text copies are migrated and deleted.
- Endpoint names: all in `ApiEndPoints` in `lib/configs/ApiConfigs.dart`. Add new endpoints there, never inline.
- Response format: `{ status, data, message: { message_en: [..], message_fr: [..], message_ar: [..] } }`. Some endpoints return `status` as the string `"true"`; code checks both.
- Storage: `getSavedObject` / `savename` in `lib/utils/utils.dart` (SharedPreferences, JSON-encoded). Keys used after login: `token`, `username`, `loginStatus`, `name`, `roleId`, `vendorType`, `vendorId`, `userId`, `selectedAppType`, `selected_locale`.
- Note: `shared_preferences` is imported directly but is not listed in `pubspec.yaml` (it comes in transitively). Add it to `pubspec.yaml` when you next touch dependencies.

### 3.4 Login and vendor-type routing

1. `lib/view/login/login.dart` → `LoginController.Login` (`lib/controller/login_controller.dart`) posts `vendorapp/login` with username, password and FCM token.
2. The login screen still shows an "app type" dropdown (`lib/view/login/widgets/login_form_card.dart`), but since commit `fb08465` the app **ignores the pick** and uses the server `vendor_type` (`VendorAppTypeX.fromVendorType`). Unsupported types (7, 8 and any unknown type) still get a toast telling them to use the web panel (`lib/controller/login_controller.dart`). **This is temporary:** every vendor type has both this app and the web panel (final, 1 Nov); V14 removes the block when the laundry and car wash sections land.
3. The section is saved as `selectedAppType` and opened with `VendorAppRouter.goToSelectedApp`. On next start `lib/view/splash/splash.dart` routes the same way.
4. Inside Grocery/Restaurant, screens branch on the saved `vendorType`: `"1"` means restaurant, anything else is treated as grocery (for example `lib/view/home/vendor_home_screen.dart`, `lib/view/home/vendor_order_details.dart`, `lib/controller/item_controller.dart`).
5. Pharmacy and Water screens read `vendorType` (fallback: `selectedAppType`) and send it as the `vendor_type` query parameter.

Dead code: the OTP login path (`LoginController.sendOtp` → `lib/view/otp/otp.dart` → `OtpController.verifyOtp`) saves a fake `mock_token`. No login widget calls it. Do not revive it; delete it when convenient.

### 3.5 Localisation and RTL

- Strings: `lib/l10n/intl_en.arb` (~711 keys), `intl_fr.arb` (~706), `intl_ar.arb` (~703). Accessed with `S.of(context).key` / `S.current.key`.
- Language switch: `lib/utils/localization_service.dart` (`localeNotifier`) plus `flutter_localization`. Saved under `selected_locale`.
- RTL: `lib/main.dart` wraps the whole app in `Directionality` (RTL when language is `ar`).
- Font: Arabic text uses **Cairo** (Rubik, Inter and Baloo 2 have no Arabic letters). Use `appFont('Rubik', ...)` / `appFont('Inter', ...)` from `lib/resources/fonts.dart` instead of `GoogleFonts.rubik/inter(...)`; the `builder` in `main.dart` swaps the Baloo 2 theme to Cairo in Arabic. Brand orange is **#FF5216** only (`colorPrimary`); `git grep -i -E "FF5E00|FF5722|FF6B00|F97316" lib` must stay empty (V19).
- Coverage: Grocery/Restaurant screens mostly use `S`. Water (`lib/water/`) and Home Cleaning (`lib/home_cleaning/`) use `S` since V5 (keys prefixed `water…` / `cleaning…`); mock sample data in those screens is still English until V6 replaces it. Pharmacy uses `S` in a few screens only. The forced `TextDirection.ltr` on the Water bottom nav and language picker was removed in V5; phone numbers, time ranges and +/- quantities are kept LTR on purpose.
- FR and AR have a few fewer keys than EN: some strings fall back to English.
- Dates and times (`fix/server-times-all-sections`): server times are UTC without an offset. Read them with `parseServerTime` / `formatServerDateTime` / `formatServerPlacedAt` / `formatServerTimeAgo` in `lib/utils/utils.dart` (phone time, date-only values left as that day) and format with `appDateFormat(pattern)` so months, weekdays and AM/PM follow the app language. Prefer raw `placed_at` / `created_at` over the server's `*_formatted` / `time_ago` text (UTC, English). Dates sent to the API keep their fixed `'en'` formats.

### 3.5b Laundry and car wash (V14, part A ✅ `feature/v14-laundry-carwash`)

- Laundry (7) and car wash (8) vendors can log in now (the login block is gone) and get the **service section** shared with home cleaning (same `service*` endpoints). `lib/home_cleaning/model/service_kind.dart` (`ServiceKinds.current`, loaded from the saved `vendorType` by the router) gives each kind its tabs, second home counter, status pill, action labels and reject reasons; the backend flow is `VendorScreenData` (`nextStep`, `labelsFor`).
- **Laundry:** tabs New / Waiting for Pickup / In Progress / Ready for Delivery / Delivered / Cancelled; actions Accept → Confirm Pickup → Mark Ready for Delivery → Mark as Delivered. Details add the service speed, customer estimate vs actual kg (MRU), pickup slot, delivery turnaround, pickup & delivery addresses, and "Additional payment pending" (already paid / final / balance due). **Confirm Pickup on a per-kg service opens Verify Weight** (Figma 9714:86314): actual kg, price breakdown, invoice difference; heavier → **Send Payment Request** (`updateServiceBookingStatus` `payment_request=1`, `actual_weight`), otherwise or once requested → confirm pickup (`status=3`, `actual_weight`).
- **Car wash:** tabs New / Waiting for Vehicle / In Progress / Ready for Pickup / Completed / Cancelled; actions Accept → Mark Vehicles Received → Mark as Ready for Pickup → Mark as Completed. Details add the vehicles (plate, type, wash, price, add-ons) and the service location.
- Reject reasons per kind (laundry uses the car wash list, as the backend does).
- **Part B ✅ (`feature/v14b-service-forms`):** `lib/home_cleaning/view/service_form_view.dart`, opened from My Services for laundry and car wash (home cleaning keeps its own form). **Laundry** (Figma 9714:86553 / 86733 / 86867): image, service type (+ Request new service type), processing time (Standard (24h) / Express), pricing unit (per kg → price per kg; per item → Item pricing list with an Add Item sheet: image, name, unit piece / kg / metre, price). **Car wash** (Figma 9714:82201): image, service type, description, vehicle types (image, type, price; at least one), add-on services (image, name, description, price), home / workplace pricing (distance ranges min–max km, price). Saved with `addServiceItem` / `updateServiceItem`: rows as JSON (`garments`, `vehicles`, `addons`, `distances`), row images as `<rows>[i][image]`. The "Main / Extra" switch and "What's included" tasks from the September PDF are not in the latest Figma, so they are not built. Tests `test/service_form_view_test.dart`.
- `lib/home_cleaning/view/service_kind_blocks.dart`, tests `test/service_kind_blocks_test.dart`.

### 3.5c Home cleaning cleaners (V16 ✅ `feature/v16-cleaners`, API §6.39)

Figma "V2 Additions (1 Nov)": My Cleaners 10868:11391, Add Cleaner 10868:11643, Assign Cleaner 10868:11841, Booking with Cleaner 10868:12059. `lib/home_cleaning/model/cleaner.dart`, `lib/home_cleaning/view/cleaners/`.
- **My Cleaners** (Account → My Cleaners, home cleaning only): All / Available / Busy / Inactive with counts, rating and reviews, Available / Busy · time / Deactivated, Edit, Deactivate / Activate (`updateServiceCleaner` status 1/2; 422 while busy is shown), Add Cleaner.
- **Add / edit cleaner:** photo, full name, phone (+222), Active.
- **Assign Cleaner:** opened by the booking's button when `needs_cleaner` (next step after Accept), or by **Change** on the assigned cleaner card in Booking Details. Lists cleaners with availability **for that booking** (`serviceCleaners?order_id=`); busy ones can't be picked. `assignServiceCleaner`.
- Action labels now follow the backend: Accepted → **Assign Cleaner** → **Mark On the Way** → Start Cleaning → Mark as Completed (the Accepted button used to say Start Cleaning).
- **Cleaner review** under each review on the Vendor Profile (`vendorapp/profile` `reviews[].cleaner_review`).
- The design's "126 jobs" shows the cleaner's review count: the API has no jobs count.

### 3.5d Water design gaps (V18a ✅ `feature/v18-design-gaps`, API §6.41)

- **Subscription calendar** (`lib/water/view/subscription_calendar/subscription_calendar_view.dart`, Figma 8360:37494; was a "not available" placeholder): totals (total, morning, afternoon, paused), weekly planner with per-day counts and week arrows, search, All / Morning / Afternoon / Evening / Paused, the day's deliveries grouped by slot (customer, delivery or self pickup, plan, product × bottles, Chat with customer). `GET waterDeliveryCalendar`.
- **Subscription details** (Figma 8360:40537): **Delivery history** (latest 5, "See all" → `DeliveryHistoryView`, `GET waterSubscriptionDeliveries`, paginated) and the payment summary's savings, delivery fee and tax (`subscription.payment_summary`).

### 3.5e Home cleaning extras (V18b ✅ `feature/v18b-cleaning-extras`, API §6.40)

- Add / Edit Service shows only the sections the service type uses (`kind`, `has_product_supply`, `has_addons`, `has_issues`; older types without flags show all, as before).
- Add-ons have a price unit: flat, per unit / hour / room / piece (`addons[].unit`).
- Booking details: the service image (`service_image`), the saved address title above the address (`address_label`), and "Customer brings their own products" when `product_supply` is `customer`.
- The home membership badge comes from `serviceDashboard.membership` (falls back to `GET home` on older servers).
- Reject reasons already use the backend's values per kind (V14).

### 3.5f Notifications (V18c ✅ `feature/v18c-notifications-chat`, API §6.42, §6.44)

- **Push on/off** is saved on the server (`GET` / `POST notification/preference`, `lib/utils/notification_preference.dart`): water and pharmacy switches used to be local only; home cleaning (and laundry / car wash) now has the switch back. A failed save puts the switch back.
- **"Needs your attention"** (`lib/utils/widgets/activity_notifications_section.dart`, `GET activityNotifications`, marked read on open) above the notifications list in the restaurant / grocery, water and pharmacy screens: orders waiting for acceptance, water subscriptions to review, low stock. Restaurant rows open the order. Built without a Figma screen.

### 3.5g Chat (V18c-2 ✅ `feature/v18c2-chat`, API §6.43)

- All four message lists (restaurant / grocery, pharmacy, water, home cleaning): **swipe a chat left to delete it** for the vendor (`POST chat/deleteConversation`, asks first; it comes back when the customer writes again) — `lib/utils/widgets/deletable_conversation.dart`.
- The preview reads "Booking #code · last message" when the chat is about a booking (`order_code`).
- Water, pharmacy and home cleaning show the customer's **Online** dot (`customer_is_online`); the restaurant list item has no dot in its design.
- `Conversation` model: `orderCode`, `customerIsOnline`, `customerLastSeenAt`. Sending with `order_id` from a booking was already in place (water `ChatView.open(orderId:)`).

### 3.5h In-app call to the driver (✅ `feature/vendor-driver-call`, backend PR #391, `docs/IN_APP_CALLS.md`)

- **Call in app** button on the order's Driver Details card (`lib/view/home/vendor_order_details.dart`) starts a free Agora voice call to the order's assigned driver through `vendorapp/calls/*`. The number tap below it still dials directly.
- Code: `lib/calls/` (`call_manager.dart` Agora + timers + heartbeat, `call_repository.dart`, `call_permissions.dart`, `call_models.dart`) and `lib/view/call/call_screen.dart`. Same flow and screen as the delivery app, no Figma frame (built in the app style).
- **Phone fallback:** offline, no server answer within 12 s, 5xx / 404, `calling_unavailable`, or Agora not joined within 15 s → the in-app call is dropped and the phone dialer opens with the driver's number. A talking call that loses the connection ends and the screen offers "Call by phone". Business refusals (`user_busy`, `call_not_allowed`, …) show as messages, no dialer.
- `pubspec.yaml`: `agora_rtc_engine ^6.6.4`; `dependency_overrides: js: ^0.7.1` because Agora pins `js ^0.6` and `pusher_channels_flutter` 2.6.0 needs `^0.7.1` (js is only used by web builds).
- **Incoming calls from the driver (✅ `feature/vendor-incoming-calls`, Android):** the delivery app's "Call vendor" rings this app. The backend sends a data-only FCM push `incoming_call` (and `call_update` to stop the ring); `handleCallPush` in `lib/view/notifications/notification.dart` shows the phone's own call screen through `lib/calls/call_system.dart` (`flutter_callkit_incoming`, the same patched copy as the delivery app in `third_party/flutter_callkit_incoming`, see its `PATCHED.md`). Accept joins the Agora channel (`calls/{id}/accept`), Decline sends `calls/{id}/reject`, even with the app closed. These pushes return before the order-push code, because they carry an `order_id`.
- The system call screen gives the speaker button the right audio route. **No foreground service on Android (28 Dec):** Play asks for a declaration with a demo video for it, so the service and its two permissions are removed. If the vendor leaves the app during a call, the sound may stop until they return. To bring it back: restore them in the manifest, remove `callingNotification` in `call_system.dart`, and send Google the video. Android 14+: the app asks once a day for the lock-screen call permission (`CallPermissions.ensureFullScreenCalls`).
- **Play release:** Play asks for a declaration for `USE_FULL_SCREEN_INTENT` (making and receiving calls) before this goes to production.
- **Calling the driver (24 Dec 2026):** the driver card has one "Call" button (free in-app Agora call) and the chat button; the driver's number is no longer shown. If there is no internet or the in-app call cannot connect, a dialog asks "Switch to a direct phone call?" (Cancel / Call directly); the dialer opens only if the vendor agrees. Tested on a phone: offline tap shows the dialog, Cancel opens nothing, "Call directly" opens the phone chooser.

**Tested on a phone (dev, 24 Dec 2026):** the driver's call rings with the driver's photo and order; Decline is logged as Declined (`rejected`); Answer joins the call and Hang up is logged as Completed with a duration. MainActivity is `singleTask` (like the Delivery app): with `singleTop`, Answer from outside the app started a second copy of the app and the call dropped with `no_heartbeat`.

**Not done:** iOS (the plugin is in, but `AppDelegate.swift` has no PushKit setup and `Info.plist` no `voip` background mode, so an iPhone gets no ring while the app is closed; `saveVoipToken` exists but nothing calls it yet); two-way audio of an answered call has not been heard on a device (one phone cannot do it: Android lets one app use the microphone at a time).

### 3.6 Realtime and push

- Push: Firebase Messaging handlers and local notifications in `lib/view/notifications/notification.dart` (foreground, background, opened-from-tap).
- Chat realtime: Pusher in `lib/controller/chat_controller.dart`, config in `lib/configs/PusherConfig.dart`.
- **Hide / unhide products (V10, ✅ `feature/v10-hide-min-order`, API §6.21):** `lib/utils/widgets/product_visibility.dart` — a bar under each product card ("Visible to customers · Hide" / "Hidden until 18:00 · Show now"); Hide offers 1 h, 4 h, until end of today, until shown again. On the grocery / local store items list (row `id` = menu_id, vertical `grocery` or `local_store`), pharmacy inventory (row `menu_id`) and water inventory (row `menu_id`; not for gas, which has no hide vertical). **Restaurant (food) items:** ✅ `feature/food-hide-unhide` — the restaurant Items tab (`restaurantCatalogItems`, row `id` = menu_id, vertical `food`) has the same bar since backend #132 (PR #133, on `integration/v2` 1 Nov). Built without a Figma screen.
- **Order rules (V10, API §6.22):** `lib/view/settings/order_rules_screen.dart`, read-only (`GET vendorapp/orderRules`): minimum order, preparation time, delivery fee and who pays it, drivers. SAIMPEX sets them in Admin. Menu item "Order rules" in all four account menus.
- **New category / service type requests (V8, ✅ `feature/v8-category-requests`, scope §3):** `lib/view/settings/category_requests_screen.dart` — the vendor's requests with Pending / Approved / Rejected and Admin's note, plus "Request a new category" (name + reason). Pharmacy (`pharmacyCategoryRequests`, `requestPharmacyCategory`) and water (`waterCategoryRequests`, `requestWaterCategory`; not for gas) from their account menus. Home cleaning's "Request a new service type" sheet on Add Service now sends `requestServiceType` (the type stays pending, so it is not added to the list until approved). Restaurants and groceries manage their own categories, so they need no request. Built without a Figma screen.
- **Support messages from SAIMPEX (V17, ✅ `feature/support-messages`):** API §6.37. `lib/controller/support_messages_controller.dart`, `lib/view/support/support_messages.dart` (order threads with unread badge) and `support_chat.dart` (one order's messages, reply). Menu tile "Support messages" in all four account menus (restaurant/grocery profile, water, pharmacy, home cleaning). The `admin_message` push opens that order's chat and **no longer triggers the new-order alert** (it carries an `order_id`). "Open order" shows only in the grocery/restaurant section. Built without a vendor Figma screen, in the delivery app's Support Messages layout (Figma `10885:12518`). Pharmacy part (§6.36, ✅ `feature/pharmacy-generic-dosage`): **Generic name** field on Add/Edit Product (`pharmacy_add_product_screen.dart`), loaded from `pharmacyMenuDetails` and saved with `POST pharmacyProductFields` (after an add, the new `menu_id` comes from `pharmacyMenuItemDetail`). Dosage per variant was already on the form. **Generic equivalent** (✅ `feature/generic-picker`, API §6.55, backend #130): field under Generic name showing the linked product (`pharmacyMenuDetails` → `generic_equivalent`); tapping opens a search sheet over every pharmacy (`pharmacyGenericSearch`, 2+ letters, the edited product excluded) with "Remove link"; saved as `generic_menu_id` with `pharmacyProductFields`, only when changed. Built without a Figma screen.

### 3.7 Printing

- **The receipt is the backend's invoice** (`feature/print-backend-invoice`, 1 Jan 2027, owner's decision): `GET vendorapp/orderInvoice?order_id=&paper=58|80` returns the PDF of the same Blade template as the web panel (`resources/views/vendor/OrderInvoice.blade.php` in the backend). **Design and field changes are made there and need no app build.** The app has no receipt layout of its own any more (`esc_pos_receipt_builder.dart` and `vertical_order_ticket.dart` were removed).
- Flow: `order_print_service.dart` downloads the PDF for the chosen paper size (both sizes when it is Automatic), `InvoiceRenderer.kt` turns it into black and white dots (384 or 576 wide), `raster_receipt.dart` makes the ESC/POS image commands. Same for restaurant, grocery, local store, pharmacy, water and gas.
- Printing needs the connection and a backend that has this endpoint; a server or connection problem is shown as itself (`printErrorText`), anything else as `printFailed`.
- `lib/utils/printing/bluetooth_escpos_printer.dart` sends bytes through the method channel `saimpex.vendor/escpos_printer`.
- Native side: `android/app/src/main/kotlin/saimpex/vendor/MainActivity.kt` (Bluetooth SPP). No iOS implementation.
- **Paper size** (`fix/receipt-58mm-layout`, 1 Jan 2027): Settings → Printer → **Paper size**: Automatic / 58 mm / 80 mm, saved as `printerPaperMm` (kept on logout). Automatic goes by the printer's USB/Bluetooth name (`is58mmPrinter` in `MainActivity.kt`) and uses 80 mm when the name is unknown, which is why a handheld with a built-in 58 mm printer printed long, broken receipts: choose 58 mm there.  The test page shows the size used. Built without a Figma screen. **Not yet confirmed on the client's device.**
- Used from `lib/controller/order_details_controller.dart`, `lib/view/home/vendor_home_screen.dart`, `orders_view_all.dart`, `vendor_order_details.dart`, and through `print_order_ticket.dart` from the pharmacy and water order details. Tests: `test/backend_invoice_print_test.dart`. **Not yet printed on a real printer.**

---

## 4. Feature status

### 4.1 By vendor type (overview)

| Vendor type | Overall | Notes |
|---|---|---|
| Restaurant (1) | **Partial**, most complete | Orders, menu, items, catalogue, stock, coupons, drivers, earnings, reports, chat, printing all on API. Gaps: edit item drops variants/options; no pre-orders; no advanced/easy split. |
| Grocery (2) | **Partial** | Same screens as restaurant with grocery endpoints, plus baskets. Substitution per line done (V2). |
| Local store (11) | **Done (`feature/vendor-routing`), not yet tested on a device** | Same grocery screens, but every grocery call is switched to its `localStore*` twin (27 endpoints, `lib/configs/store_endpoints.dart`, applied in the `DioClient` interceptor when the saved `vendorType` is 11). Same parameters and response shape, checked against `integration/v2`. |
| Pharmacy (3) | **Partial** | Orders, prescriptions, quotations, inventory, stock, add product, coupons, drivers, earnings, chat, notifications on API. Mostly English. No printing. |
| Water (4) | **Partial** | Orders, subscriptions (accept/reject/pause/resume), inventory, stock, earnings, chat on API. Notifications, received payouts, coupons (add/edit/status/delete) and subscription details on API since V6; delivery calendar and delivery history hidden (no endpoint, see `docs/V6_BACKEND_ISSUES.md`). EN/FR/AR since V5. |
| Gas (10) | **Unverified / likely broken** | Opens the Water section and calls `water*` endpoints. Backend treats type 10 as a service vertical (`HomeController`: `isService` for 7, 8, 9, 10). Must be confirmed with backend. |
| Laundry (7) | **Done** (V14) | Service section; full booking flow retested on a device 4 Nov (P15). |
| Car wash (8) | **Done** (V14) | Service section; full booking flow retested on a device 5 Nov (P15). |
| Home cleaning (9) | **Done** | Bookings, services, chat, cleaners and account on `service*` (V6, V15, V16, V18b). |

### 4.2 By feature, Grocery / Restaurant / Local store section

| Feature | Status | Main files | Notes |
|---|---|---|---|
| Home / orders list | Done | `lib/view/home/vendor_home_screen.dart`, `lib/view/home/orders_view_all.dart`, `lib/controller/home_controller.dart` | `vendorapp/home`. Auto-accept toggle (`updateAutoAcceptMode`). |
| Order details and actions | Done | `lib/view/home/vendor_order_details.dart`, `lib/controller/order_details_controller.dart` | accept / cancel (reject reasons) / prepare / ready / self-pickup complete, restaurant vs grocery endpoints. |
| Dashboard | Done (unverified on device) | `lib/view/home/dashboard.dart`, `lib/controller/dashboard_controller.dart` | |
| Menus / sections, categories, tags | Done | `lib/controller/menucontroller.dart`, `lib/view/restaurant/add_menu_screen.dart`, `lib/view/restaurant/edit_menu_screen.dart`, `lib/view/restaurant/restaurant_management_screen.dart` | Menu images via `uploadRestaurantMenuImages` / `uploadGroceryMenuImages` (`lib/controller/profile_controller.dart`). |
| Items: add | Done | `lib/view/restaurant/add_items_screen.dart`, `lib/controller/item_controller.dart` (`addItem`) | Restaurant uses `addRestaurantCatalogItem`; grocery uses `addGroceryMenuItem`. |
| Items: edit | Done (tested on the Android emulator against dev, 31 Oct) | `lib/view/restaurant/edit_items_screen.dart`, `ItemController.loadItemForEdit` / `updateCatalogItem` | Restaurant (V1, branch `feature/edit-item-variants`): loads `restaurantCatalogItemDetail` (variants, option groups, extras with ids) and saves with `updateRestaurantCatalogItem` (same body as add + `item_id`, ids sent so rows update in place, `serial_no`, `images[]`, `remove_image_ids`). A new photo replaces the one shown. The Category dropdown (add and edit) now lists `getRestaurantCategories`; it used to list `getRestaurantMenus`, which on V2 returns the items themselves, so an item id was sent as `category_ids`. Grocery still uses `updateGroceryMenuItem`. |
| Variants and option groups | Done for restaurant add + edit (edit tested on emulator) | `lib/controller/item_controller.dart` (`CatalogVariant`, `CatalogOptionGroup`, now with `id`), `lib/view/restaurant/item_customization_bottom_sheet.dart` | Add and edit send `has_variants`, `variant_group_name`, `variants`, `option_groups`, `extras` (JSON) plus images. Edit sends ids: variants and extras update in place, but the backend deletes and recreates option groups and options on every save, so option ids change (carts holding an old option id may break). Grocery: not supported. |
| Catalogue import / export | Done (V9, `feature/v9-menu-editing`; not yet run on a device) | `lib/controller/profile_controller.dart`, `lib/controller/menucontroller.dart`, `lib/utils/widgets/import_errors_dialog.dart` | **Export:** Items tab "Export" downloads the store's items as Excel (`exportMenuItems`, route restored on the backend; saved as `menu_items_export_….xlsx`). **Import:** Menu Bulk Import tab (Figma 10863:24718): Download Template (`downloadRestaurantCatalogTemplate`), Upload Images, Import per category (`importRestaurantCatalogItems`). A rejected file now shows the server's row list ("Row 4: price must be…"; nothing is imported until every row is fixed) instead of only "Import failed". Import creates new items only. |
| AI image enhance | Done (unverified) | `lib/view/restaurant/restaurant_management_screen.dart`, `ApiEndPoints.imageEnhance` | Calls `openai-image-enhance`. |
| Stock | Done | `lib/view/restaurant/Widgets/view_stock_history_screen.dart`, `ItemController` | Stock logs + update for restaurant and grocery. |
| Availability | Done | `ItemController.updateItemStatus` | Falls back to `vendor/...` paths that do not exist on the backend (harmless, but remove). |
| Baskets (grocery) | Done (unverified) | `lib/view/basket/basketlisting.dart`, `lib/controller/basket_controller.dart`, `lib/controller/redeemed_customers_controller.dart` | |
| Coupons | Done | `lib/view/settings/coupons_screen.dart`, `lib/view/settings/add_coupon_screen.dart`, `lib/controller/coupon_controller.dart` | |
| Drivers (delivery boys) | Done | `lib/view/settings/delivery_boys.dart`, `lib/view/settings/add_delivery_boy_screen.dart`, `lib/controller/delivery_boys_controller.dart` | List, add, edit, detail, delete. |
| Earnings / payouts | Partial | `lib/view/settings/earnings.dart`, `lib/view/settings/earnings_all_orders.dart`, `lib/view/settings/payout_details.dart`, `lib/controller/payout_controller.dart` | Summary, orders, payout history/detail done. Balance adjustments listed on the Payouts tab (V4, `lib/utils/widgets/balance_adjustments_section.dart`). ✅ `fix |payout-payment-proof`: payout details "View payment proof" opens the proof image from `earnings |payoutDetail` `payment_proof_url` (restaurant: the link did nothing; water: it used the raw storage path, which could not load). The link shows only when Admin attached a proof (`lib |utils |widgets |payment_proof_dialog.dart`). ✅ `feat/earnings-commission-net` (VA-12): each order in Earnings (restaurant / grocery / local store, pharmacy, water / gas) shows "Commission −X MRU · Net Y MRU" from `earnings/orders` `commission_amount` / `net_amount` (backend `5d83569df`); hidden when the server sends neither (`lib/utils/widgets/earnings_breakdown.dart`). |
| Sales reports | Done (unverified) | `lib/view/reports/sales_reports.dart`, `lib/controller/sales_report_controller.dart` | |
| Working hours, leave, busy mode | Done (unverified) | `lib/controller/profile_controller.dart`, `lib/view/restaurant/leave_history_screen.dart` | |
| Profile edit | Done | `lib/view/profile/edit_profile.dart`, `lib/controller/profile_controller.dart` | Name/photo via `profile/update`; phone change needs WhatsApp OTP via `profile/sendOtp` (commit `706c74e`). |
| Ratings and reviews | Done (unverified) | `lib/view/restaurant/rating_reviews_screen.dart` | |
| Chat (text + voice) | Done | `lib/view/chat/ChatListing.dart`, `lib/view/chat/ChatDetails.dart`, `lib/controller/chat_controller.dart` | Pusher realtime, voice via `record` / `audioplayers`. |
| Notifications | Done | `lib/view/notifications/notifications.dart`, `lib/controller/notification_controller.dart`, `lib/view/notifications/notification.dart` | |
| Printing | Done (Android), `feature/bluetooth-printing` | `lib/utils/printing/`, `lib/view/settings/widgets/printer_picker_dialog.dart` | Settings → **Printer**: paired Bluetooth devices + "Automatic" (USB first, then the first paired printer), saved as `printerAddress`, **Print test page**. Ticket text is Latin-1 safe (curly quotes / Arabic no longer fail the print). No Figma screen. No iOS. **Not yet tested on a real printer.** |
| Pre-orders | Not started | - | Contract pending from backend. |
| Grocery substitution | Done (V2; not yet run on a device) | `lib/view/home/substitution/order_substitutions.dart`, `VendorOrderDetails._editItemsButton` | §6.11. Grocery order, status 1–3: **Edit Items** (Figma 9249:21918) → per line Remove Item (unavailable) / Change Qty (same product, fewer units, Figma 9249:21538) / Suggest Substitute (store product + quantity, Figma 9249:21725) → `POST vendorapp/orders/{id}/substitutions`. Each change goes to the customer at once (the API has one proposal per line, so Figma's single "Send to Customer" button is not used). Order details show per line the kind chip, the customer's answer (waiting with countdown / accepted / rejected / accepted automatically) and the note, from `GET` the same path. Without stock data per line, the actions are on every line (Figma shows them on out-of-stock lines). Picker stock chip waits for backend #137. **Test day 2 Nov fixes (V17/V18, `fix/grocery-edit-items-and-substitutes`):** a removed line (rejected, or unavailable accepted, or quantity 0) shows "Item Removed" and no buttons; Edit Items reloads on pull-to-refresh, app resume, any foreground push, and every 20 s while a proposal waits (the vendor gets no push for the customer's answer; reloads the order lines too); app back icon (theme made the arrow white); the order details bottom bar and its spacer clear the system navigation bar; the picker finds the ordered product by its English name and lists its category first (`category_id` filter, else same `category_name_en` first); unit words (pcs, pack, set, kg, g, L, ml, box, bottle, dozen) translated when the variant has no name in the app language. |
| Local store endpoints | Done (`feature/vendor-routing`) | `lib/configs/store_endpoints.dart` | Grocery endpoint → `localStore*` twin for vendor type 11. |
| Kitchen board | Out of scope here | - | Separate app `sigosoft/Saimpex-Kitchen-App`. |

### 4.3 By feature, Pharmacy section

| Feature | Status | Main files | Notes |
|---|---|---|---|
| Orders + prescriptions | Done | `lib/pharmacy/view/pharmacy_home.dart`, `lib/pharmacy/controller/pharmacy_home_controller.dart`, `lib/pharmacy/view/order_details_screen.dart`, `lib/pharmacy/view/otc_order_details_screen.dart`, `lib/pharmacy/controller/pharmacy_order_details_controller.dart` | accept / cancel / prepare / ready; review, mark reviewed, reject prescription. ✅ `fix/pharmacy-order-details-data` (retest 6 Nov VA-19, handover §4): a paid prescription order opens with the order id and the real prescription id, so the details show its quote lines (or order items), charged total, delivery fee / tax, address, payment method and rider from `pharmacyPrescriptionDetails` `data.order` + `pharmacyOrderDetail`; timeline times from `accepted_at` and the status logs; "Delivery Partner Assigned" ticked only with a rider. Detail buttons work (Accept / Start Preparing / Ready for Dispatch, OTC Accept / Prepare / Mark as Ready, Reject with the sheet reason) through the same `PharmacyHomeController` calls as the Home cards, then go back. `PharmacyOrderDetailsScreen.openById(context, orderId:, prescriptionId:)` opens any pharmacy order from an id. ✅ `fix/pharmacy-home-reject-reason`: every Reject on the Home cards (prescription New / Under review / Review completed, OTC New, prescription orders) opens the Reject sheet first and sends the picked reason (`note` for prescriptions, `reason` for orders); closing the sheet sends nothing. The unused `_OtcOrderCard`, whose Reject ignored the choice, is removed. |
| Quotation (per item) | Done (V11, `feature/v11-pharmacy-quotes`; not yet run on a device) | `lib/pharmacy/view/create_quotation_screen.dart`, `lib/pharmacy/controller/create_quotation_controller.dart`, `_AwaitingPaymentItems` in `order_details_screen.dart` | §6.15. Medicine search reads the pharmacy's inventory (`pharmacyMenuItems`: stock, selling/offer price). Availability follows stock: enough → `available`; some → `partial` (offers what is in stock, sends `requested_quantity`); none, or a typed name not in the inventory → `unavailable` (shown to the customer, not charged), optionally with one in-stock alternative sent with `alternative_for`. The server computes `quote_amount`; the hard-coded tax of 10 was removed (the quote has no tax). After sending, the prescription details show the real `quote_items` (the mock Paracetamol lines are gone) with each alternative's customer answer (waiting / accepted / rejected), the server total, and how many alternatives still wait (the customer cannot pay until then). Quote screen strings in EN/FR/AR. Test day 2 Nov (`fix/pharmacy-strings-and-quote-input`): pharmacy orders, prescriptions, OTC details, reject sheet and inventory screens translated (`pharmacyHome*`, `pharmacyDetail*`, `pharmacyOtc*`, `pharmacyInv*` keys); prescribed quantity starts at 1 and is typeable in a fixed-width field; lists reload when returning from details/quotation; currency shown as "MRU" in every language; server toasts use `message_<lang>`. |
| Inventory, stock, availability | Done | `lib/pharmacy/view/pharmacy_inventory_screen.dart`, `lib/pharmacy/view/pharmacy_inventory_details_screen.dart` | Stock and price from API. |
| Add / edit product | Done | `lib/pharmacy/view/pharmacy_add_product_screen.dart` | Has barcode scanner (`mobile_scanner`). |
| Category request | Not started | - | Backend has `requestPharmacyCategory`. Scope: categories are admin-managed; vendor may request one. |
| Coupons | Done | `lib/pharmacy/view/pharmacy_coupons_screen.dart`, `lib/pharmacy/view/pharmacy_add_coupon_screen.dart` | |
| Drivers | Done | `lib/pharmacy/view/pharmacy_delivery_boys_screen.dart` (uses shared add screen) | |
| Earnings / payouts | Partial | `lib/pharmacy/view/pharmacy_earnings_screen.dart`, `lib/pharmacy/view/pharmacy_payout_details_screen.dart`, `lib/pharmacy/view/pharmacy_received_payouts_screen.dart` | Balance adjustments listed on the Payouts tab (V4). |
| Profile, hours, leave, business settings | Done (unverified) | `lib/pharmacy/view/pharmacy_profile_screen.dart`, `lib/pharmacy/view/pharmacy_working_hours_screen.dart`, `lib/pharmacy/view/pharmacy_leave_management_screen.dart`, `lib/pharmacy/view/pharmacy_business_settings_screen.dart` | Profile edit through OTP endpoints: not wired here. ✅ `fix/water-business-settings-save`: Business Settings now saves (it sent a GET to `businessSettings` with no body). Each switch posts `updateStoreAvailability` (`store_open` / `accepting_orders` / `is_busy`, 1 or 2) or `updateExpressDelivery` (`available`); distance ranges use `addDeliveryDistance` / `updateDeliveryDistance` with the range `id`. The screen then shows what the server returned. Not yet run on a phone. |
| Chat | Done | `lib/pharmacy/view/pharmacy_chat_screen.dart`, `lib/pharmacy/controller/pharmacy_chat_controller.dart` | |
| Notifications | Done | `lib/pharmacy/view/pharmacy_notifications_screen.dart` | |
| Printing | Done (Android), `feature/bluetooth-printing` | `lib/pharmacy/view/otc_order_details_screen.dart`, `lib/utils/printing/` (§3.7) | Print button in the OTC order header (hidden until the order loads); prints the backend's invoice. Printer picker in Account. Prescription requests (not orders yet) have no ticket. **Not yet tested on a real printer.** |
| Localisation | Partial | - | Most pharmacy screens are English literals. ✅ `fix/pharmacy-labels-and-keyboard` (retest 6 Nov): payment pills on the order cards and the OTC payment row show only a `payment_type` the server sent (a missing one read "Online payment", also for wallet orders, VA-22; `pharmacyOrders` sends no `payment_type`, backend gap); "N Items" and the "Customer" fallback in EN/FR/AR; the quote form's medicine search scrolls to the top with room below so results stay above the keyboard (VA-27). English toasts (VA-25) are `71cc606` on `fix/pharmacy-localized-messages` (#50); the English "Prescription" card label (VA-26) is `63ba019` on `fix/pharmacy-new-tab-only-new` (#49). |

**Pharmacy lists and counters (✅ `fix/pharmacy-lists-and-counters`, retest 6 Nov VA-23 / VA-24):** the status-chip badge uses the home call's stage counts for prescriptions (`pharmacy.new_prescriptions`, `under_review`, `review_completed`, `awaiting_payment`, as on the Home cards) and the server's paginated `total` for order stages (lists hold one page of 10); the Prescription / OTC switch badges are the new prescriptions / new OTC orders, so they no longer change with the chip. After "Send quote" the list opens on Awaiting Payment. The New chip listing every prescription (VA-20) is fixed by `63ba019` on `fix/pharmacy-new-tab-only-new` (#49).

### 4.4 By feature, Water / Gas section

| Feature | Status | Main files | Notes |
|---|---|---|---|
| Orders | Done | `lib/water/view/home/home_view.dart`, `lib/water/controller/home_controller.dart`, `lib/water/view/order_details/order_details_view.dart` | accept / prepare / ready / cancel. Backend also has `markAsDeliveredWaterOrder` (not used). |
| Subscriptions | Partial | `lib/water/controller/home_controller.dart`, `lib/water/view/home/pause_subscription_sheet.dart`, `lib/water/view/subscription_details/subscription_details_view.dart`, `lib/water/view/subscription_calendar/subscription_calendar_view.dart` | List, accept, reject, pause, resume on API. Details and calendar screens use static data. Backend `waterSubscriptionDetails` not used. |
| Subscription plans | Not started | - | Backend `waterPlans`, `addWaterPlan`, `updateWaterPlan` exist. |
| Inventory, stock, price | Done | `lib/water/view/inventory/inventory_view.dart`, `lib/water/controller/inventory_controller.dart`, `lib/water/controller/inventory_details_controller.dart`, `lib/water/view/inventory/add_product_view.dart` | |
| Coupons | Partial | `lib/water/view/account/coupons_view.dart`, `lib/water/view/account/add_coupon_view.dart` | List on API; add/edit screen does not call the API. |
| Drivers | Partial (unverified) | `lib/water/view/account/delivery_boys_view.dart` | List on API; opens shared add screen. |
| Earnings | Partial | `lib/water/view/account/earnings_view.dart`, `lib/water/view/account/payout_details_view.dart` | `lib/water/view/account/received_payouts_view.dart` is static. Balance adjustments listed on the Payouts tab (V4). ✅ `fix |payout-payment-proof`: payout details "View payment proof" opens the proof image from `earnings |payoutDetail` `payment_proof_url` (restaurant: the link did nothing; water: it used the raw storage path, which could not load). The link shows only when Admin attached a proof (`lib |utils |widgets |payment_proof_dialog.dart`). |
| Profile, hours, leave, business settings | Done (unverified) | `lib/water/view/account/store_profile_view.dart`, `lib/water/view/account/working_hours_view.dart`, `lib/water/view/account/leave_management_view.dart`, `lib/water/view/account/business_settings_view.dart` | ✅ `fix/water-business-settings-save`: Business Settings now saves (it sent a GET to `businessSettings` with no body). Each switch posts `updateStoreAvailability` (`store_open` / `accepting_orders` / `is_busy`, 1 or 2) or `updateExpressDelivery` (`available`); distance ranges use `addDeliveryDistance` / `updateDeliveryDistance` with the range `id`. The screen then shows what the server returned. Not yet run on a phone. Also used by gas. |
| Chat | Done | `lib/water/view/chat/messages_list_view.dart`, `lib/water/view/chat/chat_view.dart` | Reuses `ChatController`. |
| Notifications | Done | `lib/water/view/notifications/notifications_view.dart` | From `notifications` (static data audit, 4 Nov). |
| Printing | Done (Android), `feature/bluetooth-printing` | `lib/water/view/order_details/order_details_view.dart`, `lib/utils/printing/` (§3.7) | Print button in the order header (hidden until the order loads); prints the backend's invoice, gas bookings too. Printer picker in Account. **Not yet tested on a real printer.** |
| Localisation | Not started | - | English literals only. |

### 4.5 Home Cleaning

| Feature | Status | Files |
|---|---|---|
| Home / bookings | Done (V6, not run against a real account) — `serviceDashboard`, `serviceBookings`, `serviceBookingDetail`, `updateServiceBookingStatus`, `serviceAvailability`; flow 1→2→8→3→9, 10 cancelled | `lib/home_cleaning/view/home_cleaning_home.dart`, `lib/home_cleaning/view/booking_details_view.dart`, `lib/home_cleaning/view/reject_booking_sheet.dart` |
| Services | Done (V6, not run against a real account) — `serviceItems`, `serviceTypes`, `addServiceItem`/`updateServiceItem` (multipart, lists as JSON strings), `deleteServiceItem` | `lib/home_cleaning/view/my_services_view.dart`, `lib/home_cleaning/view/add_service_view.dart` |
| Chat | Done (V6, not run against a real account) — shared `ChatController` (`chat/allConversations`, `getConversation`, `sendMessage`) | `lib/home_cleaning/view/chat/home_cleaning_messages_view.dart`, `lib/home_cleaning/view/chat/home_cleaning_conversation_view.dart` |
| Account | Done (V15, `feature/v15-service-account`) | `lib/home_cleaning/view/home_cleaning_account_view.dart`, `lib/home_cleaning/view/service_account_screens.dart`. **Working hours & booking slots** (`serviceHours` / `saveServiceHours`: days with open/closed and times, slots available/unavailable, maximum bookings per slot), **Business settings** (`serviceAvailability`: open · accepting bookings, mark as busy), **Earnings** (`serviceEarnings`: pending / available / payout received, All / Available / Pending / Cancelled, Payouts tab) now use the service endpoints, for home cleaning, laundry and car wash. Received payouts and coupons stay on the shared vendor screens. Built in the section's style (no Figma frames for these service screens). My Cleaners: §3.5c. |

### 4.6 Test report 6 Nov (retest) and Figma design branches

Source: `SAIMPEX-V2-vendor-app-test-report.pdf` (6 Nov, 34 issues, tested on `main` `4c604a6`). ✅ = code done on the branch, `flutter analyze --no-pub` 0 errors, merged together on the local test branch `test/retest-2026-11-06`. **None is phone-checked yet** unless the row says so. Merge order: the restaurant branches are stacked (1 → 2 → 3 → 4, batch 2 on 3; `fix/restaurant-server-messages` on `fix/login-messages`); pharmacy fixes after `design/pharmacy`; laundry fixes after `design/laundry`.

| Area | Branch | Done | Issues |
|---|---|---|---|
| Restaurant / grocery / local store | `design/restaurant` (#70) + strings (#71) | ✅ phone-checked on food.01 | Figma batch 1: labels, initials, card in FR/AR, reject reason sent, pickup / delivery timelines (VA-08, VA-17 recheck) |
| | 1 `fix/restaurant-live-orders` | ✅ | VA-01 (new orders while the app is open, every 30 s / resume / pull), VA-06, VA-16 (server badges), VA-07 (quiet reloads) |
| | 2 `fix/restaurant-order-actions` | ✅ | VA-04 (Accept at once, Accept & Print, success popup), VA-14 (Edit Items above the list), VA-05 (reload after every action), VA-18 |
| | 3 `fix/new-order-popup-opens-order` | ✅ | VA-15 (popup "View order", also water / gas) |
| | 4 `fix/popup-opens-pharmacy-order` | ✅ | VA-21 (popup opens the pharmacy order) |
| | `fix/login-messages`, `fix/restaurant-server-messages` | ✅ | VA-02, VA-03 (`lib/utils/api_message.dart`); server messages in the app language |
| | `fix/restaurant-store-card` | ✅ | VA-09 (busy card, built in the water style: no Figma frame), VA-13 (logo path) |
| | `fix/restaurant-items-stock` | ✅ | VA-10 (`lib/utils/pick_lang.dart`), VA-11 (Update Stock dialog) |
| | Batch 2: `design/restaurant-business-settings`, `-item-details`, `-order-details-chat`, `-order-card-express`, `-success-popups`, `-edit-profile` | ✅ | Business Settings screen (no "Mark Store Busy", owner decision), item variants / sides / extras, Chat with Customer, no Print on Ready cards, success popups, Edit Profile Details. Express tag: backend gap |
| Pharmacy | `design/pharmacy` | ✅ phone-checked on pharmacy.15 | Figma: membership card, OTC Express tag, timelines, hours line, Arabic times |
| | `fix/pharmacy-order-details-data` | ✅ | VA-19 (P1), detail buttons wired, `openById` |
| | `fix/pharmacy-lists-and-counters` | ✅ | VA-23, VA-24 (needs #49 for VA-20) |
| | `fix/pharmacy-labels-and-keyboard` | ✅ | VA-22 (app part), VA-26, VA-27 |
| | `fix/pharmacy-home-reject-reason` | ✅ | Home card Reject opens the reason sheet and sends the reason; unused `_OtcOrderCard` removed |
| Water / gas | `design/water-home-figma` | ✅ phone-checked on water.19 | Figma: today's cards, Express tag, hours, Delivery Partner card |
| Home cleaning | `design/home-cleaning` | ✅ phone-checked on homecleaning.30 | Figma: booking card, Areas / Issues tiles, labels |
| Car wash | `design/carwash` | ✅ | Figma: Upcoming card, vehicles, slot chips, location card, Tax |
| Laundry | `design/laundry` | ✅ | Figma: estimate vs actual, slot and turnaround, Payment Status, Verify Weight header |
| | `fix/laundry-live-bookings` | ✅ | VA-28 (app part; the backend sends no booking push) |
| | `fix/laundry-booking-time` | ✅ | VA-29 |
| | `fix/laundry-step-confirm` | ✅ | VA-30 (also car wash and home cleaning) |
| | `fix/laundry-services-price-and-text` | ✅ | VA-31, VA-32 |
| Water / gas, pharmacy | `fix/water-business-settings-save` (#100) | ✅ | Business Settings saved nothing (GET with no body); now posts `updateStoreAvailability`, `updateExpressDelivery`, `add/updateDeliveryDistance` |
| Restaurant, water / gas | `fix/payout-payment-proof` (#101) | ✅ | "View payment proof" did nothing (restaurant) or could not load (water); opens `payment_proof_url` |
| Water | `fix/water-low-stock-view-all` (#102) | ✅ | Low stock card "View all" did nothing; selects the Low stock chip |
| Restaurant, pharmacy, water / gas | `feat/earnings-commission-net` (#103) | ✅ | VA-12: commission and net per order in Earnings (needs backend `5d83569df`) |
| Clean-up | `chore/remove-unused-error-screens` (#104) | ✅ | Unused No Internet / Server Down screens removed |
| Home cleaning, laundry, car wash | `fix/service-notifications-bell` (#105) | ✅ | Home bell did nothing; opens Notifications |
| Pharmacy, water / gas | `feat/inventory-barcode-scan` (#106) | ✅ | Inventory scan button did nothing; scans a barcode into the search (matches `serial_number`) |
| Pharmacy | `fix/pharmacy-home-chip-zeroes` (#107) | ✅ phone | Prescription To Prepare / Preparing / Ready chips reset the home dashboard to 0 (422 on `order_status` 5–7) |
| Pharmacy | `fix/pharmacy-settings-earnings-l10n` (#108) | ✅ phone | Business settings and Earnings were English in Arabic; Earnings tab highlight not mirrored |
| Restaurant | `fix/item-details-category` (#109, on #88) | ✅ phone | Item Details showed Category "-" (API sends only `category_ids`) |
| Restaurant | `fix/restaurant-settings-rtl` (#110) | ✅ phone | Settings back arrow / Language label on the left and floating in Arabic; "+222" clipped |
| Car wash | `fix/carwash-empty-slot-and-place` (#111, on #97) | ✅ phone | Empty date footer and slot heading; "At Wash Station" shown in English as an address with a map |
| Home cleaning, laundry, car wash | `fix/service-business-settings-figma` (#112, on #100) | ✅ phone | Business settings as in Figma; "accepting" switch was stuck off |

Already fixed on earlier PRs: VA-20 (#49), VA-25 (#50, server must also send `message_ar/fr`), VA-33 (#59), VA-34 (#53), water revenue 0 (#67).
Backend gaps (no app change possible): VA-12 per-order commission / net; order Express flag; item Popular tag; service booking push (VA-28); laundry `slot_label`; pharmacy list `payment_type` / `is_self_pickup` / rider.
Backend #179 (7 Nov): restaurant item veg / new-arrival flags and notification links, needed for the Figma tags and notification action buttons. Not done: a booking push handler in `lib/view/notifications/notification.dart` (call `HomeCleaningController.refreshQuietly()`) waits for the backend to define the push type.

### 4.7 Test report 1 Dec (vendor + kitchen), merged 2 Dec

Abhinav's report and the 1 Dec bug meeting (Asana, Saimpex_V2, tasks for Stephy RN). Tested on a Samsung M11 against dev as food.01; the kitchen app ran on the same phone in tablet mode (`adb shell wm density 180`, restored to 300).

**Merged:**
- **Vendor [#153](https://github.com/sigosoft/Saimpex_vendor-App/pull/153).** It also carried `fix/status-tab-counts-always`, `fix/dialog-close-buttons` and `fix/error-handling`.
- **Kitchen [sigosoft/Saimpex-Kitchen-App#27](https://github.com/sigosoft/Saimpex-Kitchen-App/pull/27).** It brought `fix/v2-dev-server` (66 commits that had never reached `master`) to `master`.

| Asana item | Status |
|---|---|
| Home doesn't refresh order status / tab counts | ✅ Live Pusher event `vendor.order.status` on `saimpex-vendor-order`, filtered by `vendor_user_id`, in `chat_controller.dart`; the 30 s check reloads the counts; every tab shows its count. Phone: a customer cancel left Pending in ~3 s. |
| Home top should scroll; hide the auto-accept section | ✅ Only the top bar is fixed. The Auto-Accept switch moved to Settings › Business settings. "Mark as busy" stays on My Restaurant (decided). |
| Failed accept closes the spinner without a message | ✅ `showFailureDialog` with the server's reason, on every order action (`lib/utils/widgets/success_dialog.dart`). Phone: "Order not found or already accepted". |
| Pop-ups don't close after an action | ✅ Success popups close after 2.5 s (phone: ORD-001593); failure popups stay. Every × has a 40–44 px tap area (`DialogCloseButton`). |
| No printer shows a raw "platform exception" | ✅ `printFailed` (EN/FR/AR) everywhere a print can fail. |
| Firebase Crashlytics | ✅ Vendor: Gradle plugin + `recordFlutterError` / `recordError`, release builds only. Kitchen: on since 1 Dec (`android/app/google-services.json`, Firebase project `saimpex-kitchenapp`, commit 32a58f3; a second file for project `saimpex-kitchen` was also shared; which one is right is asked in `BACKEND-requests-2026-12-03.md`). Customer: [sigosoft/Saimpex-V2#72](https://github.com/sigosoft/Saimpex-V2/pull/72), merged 3 Dec. Delivery: already had it. |
| Replace the leftover template view icon | ✅ [#163](https://github.com/sigosoft/Saimpex_vendor-App/pull/163), merged 3 Dec: the iOS app icon, web favicon and web icons were still Flutter's default logo; now the Saimpex icon (kitchen iOS icon: [sigosoft/Saimpex-Kitchen-App#31](https://github.com/sigosoft/Saimpex-Kitchen-App/pull/31)). A 1024 px master is still needed for a sharp App Store icon. |
| New-order alert only on the last logged-in device / web | ❌ Backend: one token per user (`users.fcm`). See Known issues 16. |

**Also fixed:**
- **Error handling:** clean messages via `lib/utils/app_error.dart`; 30 s loader limit with Retry (`LoadingTimeout`, `ErrorRetryView`); one shared 10 s offline wait; a crash screen with Retry.
- **A cancel push no longer rings "New order!"** (`lib/utils/push_kind.dart`, tested), and later neither do the kitchen's Prepare / Ready pushes.
- **Kitchen:** P0 Prepare started a different order; the pre-order card had no number; Prepare waited for the printer; a refused Prepare/Ready was silent.

**Requests for the backend:** `BACKEND-requests-2026-12-01.md` (repo root, untracked).

**Screenshots:** `test-day-screenshots/2026-12-01/` (untracked).

**Full notes:** `HANDOVER-vendor-kitchen-2026-12-01-final.md`.

**Also merged on 2 Dec:** "Times: always Mauritania time (Africa/Nouakchott)" (`fix/mauritania-time`, [#154](https://github.com/sigosoft/Saimpex_vendor-App/pull/154)).

### 4.8 Asana items, 3 Dec

**Merged 3 Dec:**
- [#160](https://github.com/sigosoft/Saimpex_vendor-App/pull/160): tap a day to edit working hours (R3-BUG-015). Phone: tapping the day name opens the editor.
- [#163](https://github.com/sigosoft/Saimpex_vendor-App/pull/163): app icons.
- [#164](https://github.com/sigosoft/Saimpex_vendor-App/pull/164): the push token is saved with `updateFcmToken` on the current login, with no second login. Phone: 200.

| Asana item | Status |
|---|---|
| HS-16 home-service small issues | ✅ This PR ([#165](https://github.com/sigosoft/Saimpex_vendor-App/pull/165)). My Cleaners search (server `keyword`, Assign Cleaner style; no Figma frame for it). Cleaner phone: digits only, exactly 8 after +222, shown as `+222 XX XX XX XX`. Multipart uploads: 60 s timeout instead of 20 s. *Arabic default* already worked. *Word wrap* needs the screen from the report. Not run on a phone: needs a home-cleaning vendor login (backend #208). |
| HS-04 times in the phone's zone | Vendor ✅ (#154). Customer: [sigosoft/Saimpex-V2#73](https://github.com/sigosoft/Saimpex-V2/pull/73) (open), Mauritania time everywhere, and pre-orders send `scheduled_for` with `+00:00` (a phone on India time sent "8-10 AM" as 02:30 GMT). |
| HS-24 chat | Works while the app is open. No push in the background: backend #219. |
| HS-06 laundry weight / HS-12 car wash detail | The app follows `requires_weight` and shows `service_name_*` / `vehicles`. The booking codes are needed to check. |
| HS-15 new-booking push / refresh | Backend `main` sends `new_service_booking`; the app refreshes on push and every 30 s. Not re-tested: needs a service vendor login. |
| Earnings "View All" | Waiting for a team decision. Proposal: drop View All and load more inline like Payouts; `earnings/orders` already takes `page` / `limit`. |
| BUG-028 accept timeout | Product decision (server keeps a pending order 24 h). |

**Backend message:** `BACKEND-requests-2026-12-03.md` (repo root).

### 4.9 State at the end of 4 Dec

> **28 Dec:** the `release/aab-18` branch (the code of Play build 21) is now merged into `main`. It brings #165, #167, #168, #170, #175, #177, #178, #179, #181, #183, #184, #185, #186 and the photo work of #193 (except its last commit, 6ed24b5), #196, #197 and #198, so where the tables below call these open or not started, that is history. "Remove background" uses `image-enhance/food-photo-pipeline`; "Keep my background" uses `image-enhance/improve` everywhere.

**Open PRs.** All are mergeable. None is merged or tested on a phone yet.

| PR | Item | What it does |
|---|---|---|
| [#165](https://github.com/sigosoft/Saimpex_vendor-App/pull/165) | HS-16 | My Cleaners search; cleaner phone 8 digits, shown `+222 XX XX XX XX`; 60 s timeout for uploads; this handover (§4.8, §4.9). |
| [#167](https://github.com/sigosoft/Saimpex_vendor-App/pull/167) | HS-15 | A `new_service_booking` push rings, and the notification says "New booking!" (the type wasn't recognised). |
| [#168](https://github.com/sigosoft/Saimpex_vendor-App/pull/168) | HS-12 | Car wash detail shows the service card when the booking has no `vehicles`. |
| [#169](https://github.com/sigosoft/Saimpex_vendor-App/pull/169) | Asana | `test-day-screenshots/2026-12-01/ASANA-comments.md` (ready to paste, 1-4 Dec) and 4 phone screenshots. |
| [#182](https://github.com/sigosoft/Saimpex_vendor-App/pull/182) | Bug log screenshots | `test-day-screenshots/2026-12-05/`: README and 4 "after" phone screenshots (order details, chat opens twice, chat photo sent, one-plus Add Time Slot). "Before" screenshots were pasted by the owner for chat and Add Time Slot only and are not in the repo. HS-16, HS-15 and HS-12 are not phone-tested yet (need the laundry, car wash and cleaning vendor logins). |
| [#183](https://github.com/sigosoft/Saimpex_vendor-App/pull/183) | Earnings View All | Removed the View All link; the Order Amount list already loads more on scroll. Not phone-tested. |
| [#184](https://github.com/sigosoft/Saimpex_vendor-App/pull/184) | Weekly off | "Closed all day" checkbox (restaurant); water, pharmacy and restaurant send `is_closed: 1`; server status 2 read as closed. **Merge backend [#281](https://github.com/praveensigo/saimpex-backend-new/pull/281) first.** Not phone-tested. |
| [#170](https://github.com/sigosoft/Saimpex_vendor-App/pull/170) | Push after logout | `lib/utils/end_session.dart` (`endVendorSession()`) on every logout, delete account and "session expired": it closes Pusher, deletes the FCM token at Firebase, and clears the saved password, prefs and auth header. The home-service logout kept the username and password, so a later 401 logged in again silently with the phone's token. |
| [#172](https://github.com/sigosoft/Saimpex_vendor-App/pull/172) | Image optimization | Every photo picker caps uploads at 1600 px / quality 80; the 50 `Image.network` calls use `AppNetworkImage` (`lib/utils/widgets/app_network_image.dart`: disk cache, decoded at the shown size); 3 bundled photos re-saved smaller. |
| [#175](https://github.com/sigosoft/Saimpex_vendor-App/pull/175) | Bug 5 Dec: scheduled label | Order Details 'Scheduled for …' chip wraps; no 'OVERFLOWED BY 21 PIXELS'. Same on the pre-order badge. |
| [#176](https://github.com/sigosoft/Saimpex_vendor-App/pull/176) | Bug 5 Dec: chat image | Photo is sent in the `image` field (the API requires it; the app sent `message`). |
| [#177](https://github.com/sigosoft/Saimpex_vendor-App/pull/177) | Bug 5 Dec: chat controller disposed | One permanent `ChatController`, so closing the screen that created it no longer disposes it under Chat With Customer. **Merge with #170** (logout deletes it). |
| [#178](https://github.com/sigosoft/Saimpex_vendor-App/pull/178) | Bug 5 Dec: Add Time Slot | One plus, not two. |
| [#179](https://github.com/sigosoft/Saimpex_vendor-App/pull/179) | Bug 5 Dec: delivery address | Address text top-aligned beside the map; no blank gap. |
| [#181](https://github.com/sigosoft/Saimpex_vendor-App/pull/181) | Push types | `order_status_changed` (kitchen Prepare / Ready, backend #206) and `chat_message` (backend #219) never ring as a new order; without this the 'contains order' guess would ring 'New order!' again. |

**Weekly off in Working Hours (5 Dec): backend PR open, app part not started.** Backend [praveensigo/saimpex-backend-new#281](https://github.com/praveensigo/saimpex-backend-new/pull/281) lets `updateWorkingHours` save a closed day (`days.*.is_closed`, stored as status 2, no slots); untested (no PHP here), Sharvin merges. Issue [#278](https://github.com/praveensigo/saimpex-backend-new/issues/278). Still to check on the backend: the read side must return the day's status, and the other customer queries should respect it. The app part (a 'Weekly off' switch per day, slots hidden, EN/FR/AR) starts when #281 is on `main`. Mark Leave stays as it is.

**Backend items already fixed on `main` (checked 5 Dec, nothing to do):** #219 chat push to the vendor (`chat_message`), #207 raw exception text (`ErrorReply`), #206 kitchen Prepare / Ready type (`order_status_changed`). **HS-06 (#234):** backend PR [#282](https://github.com/praveensigo/saimpex-backend-new/pull/282) accepts more spellings of kg (likely cause, not confirmed: the stored unit of LNWNZEUA is still to be checked); untested, Sharvin merges.

**Client APK, 4 Dec evening.** Debug build of `main` + #165 + #167 + #168 + #170 + #172 (the release key `playstore_key` is still missing, so it is a debug build like the earlier client APKs). 81 unit tests pass, `flutter analyze` 0 errors / 0 warnings. Built from a scratch export, not from a merged branch: the PRs still need review and merging into `main`. Not tested on the phone yet (the phone was busy with the Delivery and Kitchen tests); the phone checks are listed below.

**Customer app PRs** (they affect vendor results):
- [sigosoft/Saimpex-V2#73](https://github.com/sigosoft/Saimpex-V2/pull/73), HS-04: pre-orders are sent in Mauritania time; "8-10 AM" from a phone on India time used to arrive as 02:30 GMT.
- [sigosoft/Saimpex-V2#74](https://github.com/sigosoft/Saimpex-V2/pull/74), HS-24: laundry, car wash and cleaning chats sent no vendor id, so the vendor never got the message.

**Asana items: status**

| Item | Status |
|---|---|
| HS-06 laundry weight step (LNWNZEUA) | Not an app bug. The app shows the weigh sheet when `requires_weight` is true; the server sets it only for units spelled exactly `kg` / `per kg`. Backend [#234](https://github.com/praveensigo/saimpex-backend-new/issues/234). |
| HS-12 car wash detail (CWAHTRQL) | #168 for the service. The missing `vehicles` for this booking need a server check (carwash.27). |
| HS-15 push and tab counts | #167 for the push. Tab count lost after Accept: no cause found in code (`serviceDashboard.status_mix` is reloaded after each action); needs a repro with a service login. |
| HS-16 small issues | #165. Not done: *word wrap* ("Blanke / t"), whose screen wasn't found and needs the screenshot; *first-open language* (Arabic now), which needs a decision. |
| HS-24 chat | Customer #74. Chat push: backend #219. |
| HS-04 times | Vendor done (#154). Customer: Sharvin's fix plus #73. |
| Crashlytics | Done in all four apps (vendor, customer #72, kitchen since 1 Dec on project `saimpex-kitchenapp`, delivery). Release builds only; not yet seen in the Firebase console. |
| BUG-028 accept timeout | Needs a decision on the time limit (server keeps a pending order 24 h; asked again 5 Dec, no answer yet), then a backend job and an app countdown. Not started in the app. |
| R2-BUG-059 accept two in a row | The list part is done (phone checked 2 Dec). Prep-time on Accept needs a decision. |
| Earnings "View All" | Coded in #183 (7 Dec), not merged or phone-tested. Was waiting for the OK (asked again 5 Dec). Proposal: remove View All (`lib/view/settings/earnings.dart:385`) and load more on scroll like the Payouts tab; `earnings/orders` already pages, no backend change. Small change once approved. |

**Backend issues waiting:**
- #234: laundry unit.
- #219: chat push.
- #207: raw errors.
- #208: demo data and **logins for laundry / car wash / cleaning / gas vendors**.
- #148: kitchen.
- #223: `ready_at`.
- #205 / #206: fixed on `main`, to close. Still left: web panel alerts, and a status type for the kitchen's Prepare / Ready pushes.

**Phone tests to do** (Samsung M11, adb `R9ZN807NGJX`, set to IST):
1. **#170:** log in, log out, cancel an order for that vendor from the customer app. Nothing should arrive. Log in again, and pushes come back.
2. **Customer #73 / #74:** order and pre-order times against the vendor app; a chat to Pressing Tevragh Zeina reaches laundry.24.
3. **#165 / #167 / #168:** need the laundry.24, carwash.27 and a home-cleaning login. The tester types the passwords.

The release keystore `playstore_key` isn't on the build PC, so test builds are debug builds (uninstall the release build, or `adb install -r -d`).

---

### 4.10 Vendor and kitchen test, 1 Jan 2027 (`fix/vendor-test-bugs-jan`)

- [x] A discount above the price is not shown as an offer (`isRealDiscount`) and is refused when saving (`isDiscountAbovePrice`).
- [x] Accepting a food order starts on the store's own preparation time (Order rules), not always 15 min.
- [x] An order that arrived before the first 30 s check after opening the app was taken as an old one and never opened the "New order!" popup.
- [x] Leaving a quotation with unsent medicines asks first. "Edit Items" and "Suggest Substitute" are no longer cut off; Earnings shows the whole date, also for POS sales.
- [x] Pushes `prescription_request`, `prescription_declined`, `prescription_cancelled` open the prescription and are never taken for a new order. Needs backend PR #448, which also keeps Android from hiding alerts after about 10 uncleared ones (server-side `tag`).

### 4.11 Reopened bugs, check of 1 Jan 2027 (`fix/vendor-reopened-bugs`)

- [x] **Login error over the Login button:** the reason is now shown in the form, above the button (`LoginController.loginError`), and goes away when the user types. The toast at the bottom covered the button.
- [x] **HS-21, booking cancelled by Admin:** booking details (laundry, car wash, home cleaning) say "Cancelled by SAIMPEX" above the reason. Needs `cancelled_by` from backend PR #448.
- [x] **BUG-081, announcements:** a notification without a `user_id` was sent to everyone and carries an "Announcement" label in all three notification lists (`AnnouncementTag`). No Figma screen; drawn like the app's other small labels.
- [x] **Weekly off:** a closed day says "Closed" in the restaurant, grocery and local store working hours, not "-".

### 4.12 Prescription notifications (`fix/prescription-notification-tap`, 2 Jan 2027)

- [x] Tapping a prescription in the pharmacy's Notifications list opens it (it did nothing). Needs `prescription_id` from the backend branch `fix/prescription-notification-link`; on an older server the row stays not tappable.
- [x] Prescription details: a declined or rejected prescription says REJECTED and one the customer withdrew says CANCELLED (both said NEW). A cancelled one no longer offers Reject / Review.
- [x] Three finished fixes that were never merged are now in (`fix/vendor-open-fixes`): the customer's note under each dish in Order Details (#174), "READY AT" time on the Ready tab and View All under the order list (#166), and the warning when a dish's options share one photo (#213). From #193 only what was still missing: the iPhone crop no longer forces a square, and category photo previews show the whole photo.

### 4.8 DEV QA report 24-26 Dec

- [x] **APP-VND-01** "ProfileController not found" on Home after a preorder reminder (`fix/home-after-reminder`). Use `openOverHome` (`lib/utils/open_over_home.dart`) to open a page over a fresh Home; Home's shared controllers live as long as a Home is open (`lib/utils/shared_controllers.dart`). Covered by `test/open_over_home_test.dart`; retest on a phone with a real reminder.
- [x] **HOME-03** pricing units and option photos (`feature/home-cleaning-units-photos`): spaces can be priced per `m²` or `Whole property` (stored English values, `CleaningServiceValues.spaceUnits`); spaces and add-ons have an optional photo and a delete button; editing keeps the photos and add-on details set on the web. Not in Figma, same style. Phone-tested 29 Dec (build 143, dev): save, edit, photo kept and removed, space deleted, Arabic; a booking priced by m² not tried yet. Customer app still shows every unit except Room as "per unit" and no option photos; the vendor web still offers Room / Unit only.
- [x] **Booking chat** (`fix/booking-chat-customer`): the chat button on a car wash, laundry or home cleaning booking said "isn't available yet" for every customer without an earlier chat, because the booking never told the chat who the customer is. It now uses the booking's `customer_id` (backend branch `fix/booking-customer-id`) and, on servers without it, looks the customer up by exact phone (`customers/search`). Messages carry the booking's `order_id`. A walk-in customer without an app account gets a grey button that explains why.
- [x] **Customer photo** (`feature/customer-photo`): booking details and cards (laundry, car wash, home cleaning), water, gas and pharmacy orders, subscriptions and reviews show the customer's profile photo; the letter stays without a photo, while it loads and when it fails (`CustomerAvatar`). Needs the backend's `customer_image` (backend branch `feature/customer-photo-for-vendor`) deployed. Restaurant, grocery and local store order cards have no avatar in Figma.
- [x] **Car wash at the customer's place** (`feature/car-wash-at-home`): a booking with `place` home, workplace or other goes Accepted > Start Trip (8) > Reached Location (6) > Start Wash (3) > Mark as Completed (9); the wash station keeps Mark Vehicles Received. The button is named after `next_status`, so it is also right on a server without the new steps. Booking details have Call Customer on the Customer card, and Get Directions and Call Customer on the service location card (home cleaning too); tapping the map opens directions to the pin. Not in Figma, same style. Needs backend branch `feature/car-wash-at-home`: release both together, an older app shows "Mark Vehicles Received" for the on-the-way step. The vendor web panel has no labels for 8 and 6 yet. Step names to be confirmed by the team.
- [x] **Pharmacy pre-orders** (`fix/pharmacy-preorder-time`, 28 Dec): pharmacy order cards and order details show the "Pre-order · 28/12 14:00" badge (`PreorderBadgeForOrder`). The pharmacy lists carry no `scheduled_for`, so the time comes from `GET vendorapp/preorders`.
- [x] A preorder reminder opened the restaurant Home for a pharmacy (`fix/reminder-opens-own-section`): it now opens the vendor's own section and order screen. The pharmacy and service homes also keep their controllers when opened again.

## 5. API map

Base: `{BASE_URL}` = `https://<host>/api/vendorapp/`. All routes except `login` need `Authorization: Bearer <token>`. Source of truth: `saimpex-backend-new/routes/vendorapp.php` on `integration/v2`.

### 5.1 Used now (grouped)

| Area | Endpoints (method) |
|---|---|
| Auth / app | `login` (POST), `logout` (POST), `settings`, `vendorappSettings`, `deleteAccount` (GET) |
| Profile | `profile` (GET), `profile/sendOtp` (POST `country_code`, `mobile`), `profile/update` (POST `name`, photo, optional `country_code` + `mobile` + `otp`), `updateWorkingHours`, `markLeave`, `unmarkLeave`, `updateBusyMode`, `updateAutoAcceptMode`, `businessSettings` (GET), `ratingsReviews` |
| Home / dashboard | `home`, `dashboard`, `notifications` |
| Restaurant orders | `restaurantOrderDetail`, `acceptRestaurantOrder`, `cancelRestaurantOrder`, `prepareRestaurantOrder`, `markAsReadyRestaurantOrder`, `markSelfPickupCompleted` (POST) |
| Grocery orders | `groceryOrderDetail`, `acceptGroceryOrder`, `cancelGroceryOrder`, `prepareGroceryOrder`, `markAsReadyGroceryOrder` |
| Restaurant menu / items | `restaurantMenus`, `restaurantMenuDetails`, `addRestaurantMenu`, `updateRestaurantMenu`, `deleteRestaurantMenu`, `uploadRestaurantMenuImages`, `restaurantMenuItems`, `restaurantMenuItemDetail`, `addRestaurantMenuItem`, `updateRestaurantMenuItem`, `deleteRestaurantMenuItem`, `addRestaurantCatalogItem`, `restaurantCatalogItems`, `restaurantCatalogItemDetail`, `updateRestaurantCatalogItemStatus`, `updateItemAvailabilityStatus`, `restaurantMenuItemStockLogs`, `updateRestaurantItemStock`, `getRestaurantMenus`, `getRestaurantCategories`, `getRestaurantTags`, `getRestaurantAttributes`, `downloadRestaurantCatalogTemplate`, `importRestaurantCatalogItems` |
| Menu categories / tags | `menuCategories`, `addMenuCategory`, `updateMenuCategory`, `updateMenuCategoryStatus`, `deleteMenuCategory`, `menuTags`, `addMenuTag`, `updateMenuTag`, `updateMenuTagStatus`, `deleteMenuTag` |
| Grocery menu / items | `groceryMenus`, `groceryMenuDetails`, `addGroceryMenu`, `updateGroceryMenu`, `deleteGroceryMenu`, `uploadGroceryMenuImages`, `groceryMenuItems`, `groceryMenuItemDetail`, `addGroceryMenuItem`, `updateGroceryMenuItem`, `deleteGroceryMenuItem`, `updateGroceryItemAvailabilityStatus`, `groceryMenuItemStockLogs`, `updateGrocerytItemStock`, `getAllGroceryMenus`, `getGroceryCategories`, `getGroceryTags`, `getGroceryAttributes`, `uploadGroceryBulkMenu` |
| Baskets | `baskets`, `basketDetail`, `basketRedeemedCustomers` |
| Reports | `resturantReport` (sic), `restaurantReportDownload`, `groceryReport`, `groceryReportDownload` |
| Coupons | `coupons`, `addCoupon`, `updateCoupon`, `updateCouponStatus` (GET), `deleteCoupon` |
| Drivers | `deliveryBoys`, `deliveryBoyDetail`, `addDeliveryBoy`, `updateDeliveryBoy`, `deleteDeliveryBoy` |
| Earnings | `earnings/summary`, `earnings/orders`, `earnings/pendingOrderPayments`, `earnings/payoutHistory`, `earnings/payoutDetail`, `receivedPayouts` |
| Pharmacy | `pharmacyOrders`, `pharmacyOrderDetail`, `pharmacyPrescriptions`, `pharmacyPrescriptionDetails`, `acceptPharmacyOrder`, `cancelPharmacyOrder`, `preparePharmacyOrder`, `markAsReadyPharmacyOrder`, `reviewPharmacyPrescription`, `markPharmacyPrescriptionReviewed`, `rejectPharmacyPrescription`, `submitPharmacyPrescriptionQuote`, `pharmacyMenuItems`, `pharmacyMenuItemDetail`, `addPharmacyMenuItem`, `updatePharmacyMenuItem`, `deletePharmacyMenuItem`, `updatePharmacyItemStock`, `updatePharmacyItemAvailabilityStatus` |
| Water | `waterOrders`, `waterOrderDetail`, `acceptWaterOrder`, `prepareWaterOrder`, `markAsReadyWaterOrder`, `cancelWaterOrder`, `waterMenuItems`, `waterMenuItemDetail`, `addWaterMenuItem`, `updateWaterMenuItem`, `deleteWaterMenuItem`, `updateWaterItemStock`, `waterSubscriptions`, `acceptWaterSubscription`, `rejectWaterSubscription`, `pauseWaterSubscription`, `resumeWaterSubscription` |
| Chat | `chat/allConversations`, `chat/getConversation`, `chat/sendMessage`, `chat/markAsRead`, `chat/totalUnreadMessagesCount`, `customers/search` |
| CMS | `getTermsandConditions`, `getPrivacyPolicy`, `getContact`, `getAbout` |
| Images | `openai-image-enhance` (POST) |

### 5.2 Called by the app but missing on the backend

| App constant (`lib/configs/ApiConfigs.dart`) | Path | Used in | Action |
|---|---|---|---|
| `exportMenuItems` | `exportMenuItems` | `lib/controller/menucontroller.dart` | No route. Ask backend or remove the button. |
| `uploadMenuItems` / `importRestaurantMenuItems` | `importRestaurantMenuItems` | `lib/controller/menucontroller.dart`, `lib/controller/profile_controller.dart` | No route. Use `importRestaurantCatalogItems` / `uploadRestaurantBulkMenu`. |
| `restaurantCatalogItemDetail` | `vendor/restaurantCatalogItemDetail` | `lib/view/restaurant/Widgets/view_item_details.dart` | No route; the `...Alt` path without `vendor/` exists. |
| `updateRestaurantCatalogItemStatusAlt` | `vendor/updateRestaurantCatalogItemStatus` | `lib/controller/item_controller.dart` | No route; fallback only. |
| `importGroceryMenuItems` | `importGroceryMenuItems` | not used | Delete constant. |

### 5.3 Exists on backend, not used by the app yet

| Endpoint | Purpose |
|---|---|
| `GET earnings/balanceAdjustments` | Admin add/deduct entries. Returns `data.adjustments[]` with `id`, `type` (`add`/`deduct`), `amount`, `balance_after`, `note`, `added_by`, `date` (latest 100). |
| `localStore*` (orders, menus, items, stock, reports, bulk import, `acceptLocalStoreOrder`...) | Local store vendor type 11. |
| `service*` (`serviceDashboard`, `serviceBookings`, `serviceBookingDetail`, `updateServiceBookingStatus`, `serviceItems`, `addServiceItem`, `serviceHours`, `serviceEarnings`, ...) | Home cleaning, laundry, car wash (and gas per backend). |
| `catalogOrders`, `catalogOrderDetail`, `acceptCatalogOrder`, `prepareCatalogOrder`, `markAsReadyCatalogOrder`, `markAsPickUpCatalogOrder`, `cancelCatalogOrder` | Generic catalogue order flow (unverified which vendor types use it). |
| `markAsPickUpRestaurantOrder`, `markAsPickUpGroceryOrder`, `markOrderAsRead`, `unreadOrdersCount` | Order pickup and unread badge. |
| `waterPlans`, `addWaterPlan`, `updateWaterPlan`, `waterSubscriptionDetails`, `markAsDeliveredWaterOrder`, `waterCategories`, `requestWaterCategory` | Water plans/subscriptions/categories. |
| `pharmacyCategories`, `requestPharmacyCategory`, `pharmacyCategoryRequests` | Pharmacy category requests. |
| `menuSubCategories` and related | Menu sub-categories. |
| `updateRestaurantCatalogItem`, `deleteRestaurantCatalogItem`, `updateRestaurantMenuStock`, `restaurantMenuStockLogs` | Catalogue item edit (needed for variants on edit). |
| `updateDeliveryDistance`, `addDeliveryDistance`, `updateExpressDelivery`, `updateStoreAvailability`, `updatePassword` | Store settings. |

### 5.4 Planned (contract pending from backend)

Do not build against guessed contracts. Ask the backend owner for the request/response first (decisions file, section 1).

| Feature | Backend phase | Expected need | Status |
|---|---|---|---|
| Pre-order list + reminder push 30 min before | 2 | `scheduled_at` on order list/detail; FCM type for reminder | contract pending from backend |
| Grocery substitution proposal (10-min auto-accept) | 2 | propose replacement per line; status of proposal | ✅ wired (§6.11) |
| Menu images / advanced editing | 2 | item update that accepts variants, option groups, images | ✅ `updateRestaurantCatalogItem` (advanced edit + V9 quick edit) |
| Pharmacy stock/price sync | 2 | bulk stock/price update | contract pending from backend |
| Local store categories | 2 | category list/request for type 11 | contract pending from backend |
| Drivers (V2 rules) | 2 | any change to `deliveryBoys` contract | contract pending from backend |
| Pharmacy per-item quote (V2) | 1 | per-item availability/substitute in quote | ✅ wired (§6.15, V11) |

---

## 6. Prioritised pending work

Each item: what to do, then acceptance criteria (AC).

**P1. Show balance adjustments in Earnings (all sections).** ✅ Done in V4 (`feature/earnings-adjustments`): shared `lib/utils/widgets/balance_adjustments_section.dart`, built without a Figma screen (payout-card style); +/- amount, note (or "Admin adjustment"), balance after, date DD/MM/YYYY; empty state; EN/FR/AR. Pull to refresh reloads it.
Add `ApiEndPoints.earningsBalanceAdjustments = "earnings/balanceAdjustments"`; show a list in `lib/view/settings/earnings.dart`, `lib/pharmacy/view/pharmacy_earnings_screen.dart`, `lib/water/view/account/earnings_view.dart`. No Figma screen: build in the same card style and note it as "built without a Figma screen".
AC: an admin adjustment made in the admin panel appears with +/- amount, note, balance after and date; empty state shown when none; labels in EN/FR/AR.

**P2. Edit item saves variants, option groups and images.**
`ItemController.updateItemAfterEdit` must send the same fields as `addItem` (and `serial_no`, `images[]`). Confirm with backend whether to call `updateRestaurantCatalogItem` instead of `updateRestaurantMenuItem`.
AC: open an item with variants, change a variant price and an option group min/max, save, reopen: changes are there; customer app shows them.

**P3. Local store vendors (type 11) use `localStore*` endpoints.**
Branch on `vendorType == "11"` in orders, order actions, menus, items, stock, reports, bulk import.
AC: a local store test account sees its orders, can accept → prepare → ready, can add/edit an item and update stock.

**P4. Confirm and fix gas (type 10).**
Ask backend whether gas uses `water*` or `service*` endpoints, then route accordingly.
AC: a gas test account sees its orders and can process them end to end.

**P5. Pre-orders.** ✅ Built in V3 (`feature/preorders`), not yet seen with a real pre-order (dev had none for the test restaurant). `PreordersController` loads `GET vendorapp/preorders`; home shows an "Upcoming pre-orders (N)" tile (hidden when none) opening `lib/view/home/preorders_screen.dart` (delivery time, time left, status, total, self pickup, driver requested/assigned); home order cards get a "Pre-order · DD/MM HH:mm" badge and order details a "Scheduled for …" line. The home list and order details don't return `is_preorder`/`scheduled_for`, so screens match order ids against the pre-orders list. Push `preorder_reminder` is no longer treated as a new order: no "A new order!" text or accept dialog; when the app is open it shows the reminder in the app language; tapping opens the order. Built without checking Figma (Figma MCP call limit reached); compare with Figma before release.
AC: scheduled orders show the scheduled date/time and a badge; the vendor gets a push 30 minutes before; tapping it opens the order.

**P6. Grocery substitution (after backend phase 2 contract).** ✅ Done in V2 (`feature/v2-substitution`); stock chip in the picker waits for backend #137.
AC: vendor can pick a replacement for an order line; the order shows "waiting for customer" with a 10-minute countdown; after 10 minutes without reply it shows auto-accepted; totals update.

**P7. Easy vs advanced menu editing (restaurant).** ✅ Done in V9 (`feature/v9-menu-editing`): Edit on a restaurant item opens **Quick Edit** (`lib/view/restaurant/quick_edit_item_sheet.dart`: name, price + discount price or each variant's price, available switch, photo) with "Advanced edit" opening the full Edit Product screen. `updateRestaurantCatalogItem` replaces the whole item (missing option groups and tags are removed), so Quick Edit loads `restaurantCatalogItemDetail` and sends every other field back unchanged (extras left out = unchanged). No Figma frame for Quick Edit; built in the Edit Product style. Fixed on the way: the full edit screen did not send `available_status`, and the server defaults it to available, so saving an out-of-stock item made it available again.
AC: a quick-edit path (name, price, availability, photo) in one screen; advanced path for variants, option groups with min/max, extras and images; menu images upload and show in the customer app.

**P8. Localisation of Water, Pharmacy and Home Cleaning.** ✅ Water and Home Cleaning done in V5 (`feature/water-cleaning-l10n`): ~400 new keys in EN/FR/AR, sliding tab/nav highlights and back buttons mirror in Arabic. Checked on the emulator: Water home and account in Arabic and French. Home Cleaning not seen on a device (no test account). French/Arabic wording is machine-written: include it in the SAIMPEX Arabic review. Pharmacy is still mostly English (not part of V5).
Move literals to the ARB files.
AC: switching to French or Arabic translates every visible string in these sections; Arabic layout is right-to-left with no clipped or mirrored-wrong icons.

**P9. Replace mock screens in Water.** ✅ V6 (`feature/water-cleaning-api`), except the delivery calendar and history (no endpoint; hidden).
Notifications, received payouts, add/edit coupon, subscription details and calendar must use the API.
AC: no hard-coded sample data remains in `lib/water/view/`.

**P10. Home Cleaning on `service*` endpoints.** ✅ V6 for bookings, services and chat; account hours/earnings still on the Water screens (follow-up). 18 backend gaps in `docs/V6_BACKEND_ISSUES.md`.
AC: bookings, booking detail/status changes, services CRUD and hours use the backend; no hard-coded bookings.

**P11. Laundry and car wash sections.** ✅ **Confirmed by Praveen (31 Oct): build them (task V14).** Designs: Drive "Vendor App" folder, *Saimpex Laundry Vendor UI 08-09-2026* and *Saimpex Car Wash Vendor UI 03-09-2026*. **Final (1 Nov): every vendor type has both logins, this app and the web panel.** Build on the `service*` endpoints per Figma, then remove the login block.
AC: login no longer blocks types 7 and 8; bookings flow works.

**P12. Printing beyond Android restaurant/grocery.** ✅ **Code done (`feature/bluetooth-printing`, V7); needs a real 58 mm and 80 mm printer to verify.**
AC: print button on pharmacy and water order details; works with a generic 58/80 mm ESC/POS Bluetooth printer; printer choice remembered.

**P15. Retest and fixes, 4–5 Nov (test report "SAIMPEX-V2-full-report-4nov").** One branch per fix, each pushed with its own PR (none merged without Praveen, except #40 and #43). Full list, test data and how to continue: `HANDOVER-vendor-app-2026-11-04.md` (repo root, untracked).
- ✅ Device-verified (Samsung M11, dev, Arabic):
  - V-B11 / V-B12 paid prescription orders and popup "View order" (`fix/pharmacy-paid-prescription-orders`).
  - V-B13 / V-B14 pharmacy New tab and counts (`fix/pharmacy-new-tab-only-new`).
  - V-B15 laundry balance on unpaid cash and paid after delivery (`fix/laundry-balance-unpaid-cash`).
  - V-B16 laundry Ready → Delivered (`fix/laundry-ready-next-step`).
  - V-B17 store name in the service header.
  - V-B2, V-B3, V-B4, V-B5 (accept under 2 s), V-B7, V-B9 retested on restaurant.
  - Grocery units in substitutes (`fix/grocery-units-in-variant-value`).
  - Pharmacy messages, OTC chip and quote units in the app language (`fix/pharmacy-localized-messages`, `fix/pharmacy-otc-accepted-chip`, `fix/pharmacy-quote-units`).
  - Status badge / Arabic currency (`fix/status-badge-and-currency-ar`, merged #40).
  - Arabic code + date (`fix/home-cleaning-header-date-ar`, merged #43).
  - Login lists all nine vendor types (`fix/login-vendor-types`).
- New P1, not in the report yet: the keyboard added a space after "." in the username (like kitchen K-B1). Fixed in `fix/login-username-spaces`.
- Static data audit: sample values replaced by server data or hidden in `fix/pharmacy-real-data`, `fix/restaurant-real-data` and `fix/water-real-data`. Unused sample screens removed in `chore/remove-unused-sample-screens`.
- Backend, filed: dashboard zeros (V-B10); Add Product lookups for pharmacy and water (the forms still use fixed lists until the API is documented).
- Backend, ✅ filed 5 Nov (from `issue-drafts-vendorapp-backend-2026-11-05.md`):
  - Update Stock vs the variant stock.
  - English-only push.
  - Unread count with deleted chats (confirmed on the phone).
  - Prescription detail fields.
  - Home opening hours (confirmed on the phone).
  - Local store vendor sees 0 products (#141 follow-up).
- Gas (`fix/gas-section-real-data`) and local store (`fix/local-store-api-keys`) device-tested 5 Nov.
- Figma check, Water (5 Nov, from exports in `figma/water/`, 32% zoom): every Water frame has a screen in `lib/water/view` (home, orders, order details per status, reject and pause popups, subscription calendar and details, notifications, chat, inventory and popups, product details, add product, account, store profile, business settings, working hours, leaves, earnings, payouts, coupons, delivery partners, help, terms, privacy). Most Home frames show New Orders / Subscription Orders as the app does, so the metric cards stay. Missing: the membership card on Home, added in `design/water-home-membership`. Login: the design has no type list (decision below). Pixel-level spacing and colours still need 100% exports or Dev Mode.
- 5 Nov: car wash retested on a device (full flow) and its location labels translated (`fix/carwash-place-label`). Pharmacy Profile translated. Water chat badge and home cleaning header confirmed. Unused sample screens removed (`chore/remove-unused-sample-screens`).
- PRs into `main` (opened 5 Nov, none merged; Praveen approves): #44 `fix/pharmacy-paid-prescription-orders` (P1), #45 `fix/login-username-spaces` (P1), #46 `fix/local-store-api-keys`, #47 `fix/support-messages-grey-screen-2`, #48 `fix/advanced-edit-empty-after-stock`, #49 `fix/pharmacy-new-tab-only-new`, #50 `fix/pharmacy-localized-messages`, #51 `fix/pharmacy-otc-accepted-chip`, #52 `fix/pharmacy-quote-units`, #53 `fix/water-real-data`, #54 `fix/gas-section-real-data`, #55 `fix/laundry-balance-unpaid-cash`, #56 `fix/laundry-ready-next-step`, #57 `fix/carwash-place-label`, #58 `fix/grocery-units-in-variant-value`, #59 `fix/login-vendor-types`, #60 `chore/remove-unused-sample-screens`, #61 `docs/handover-test-day-fixes`, #62 `design/water-home-membership`. Also open from before: #39 water chat badge, #41 restaurant real data, #42 pharmacy real data. Merging them one after another gives conflicts in `lib/l10n/intl_*.arb`: keep both key sets, then `flutter pub run intl_utils:generate`.
- 5 Nov evening, frontend only: `chore/remove-leftover-sample-data` (PR to open) removes the unreachable customer-app mock code: a mock OTP login that saved a fake `mock_token`, the orders / restaurant details / food search mock controllers and the screens only they used, and the points / notification-status mocks in `ProfileController`. A new commit on #42 (`fix/pharmacy-real-data`) clears the pharmacy order details sample defaults ("Ahmed", "+222 45 12 34 56", "#22789007", Lorem note); before, a real customer named Ahmed was shown as "Customer". Still from the design, needing the backend: water notification action buttons (the notification rows carry no order or subscription link).
- 5 Nov late, water retest (W-ids): W-03 (P1) ready self-pickup "Mark as Picked Up" now calls `POST markSelfPickupCompleted` on the home card and order details (`fix/water-self-pickup-complete`); W-04 (P1) the reject reason is sent with `cancelWaterOrder` (`reason`) so the customer sees it (`fix/water-reject-reason`); W-14 ready delivery card shows items and amount, "waiting for a delivery partner" and View Details (`fix/water-ready-card`). W-15 is fixed in #54 and W-19 in #45. W-13 (water home revenue 0): the server sends revenue in `screen.kpis.revenue`; the app read a key that does not exist (`fix/water-home-revenue`). The three new branches are not yet run on a device.
- PRs for the 5 Nov afternoon work: #63 leftover mock code, #64 W-03, #65 W-04, #66 W-14, #67 W-13, #68 water messages in the app language, #69 cancelled timeline with the reason. On the phone (water.19, Arabic): W-03, W-04, W-13 and the cancelled timeline ✅; W-14 only partly (no delivery order in Ready). #62 membership card ✅. The home hours fix is on #53 ✅.
- Merged into main on 5 Nov (main `4c604a6`, 0 analyzer errors): the P1s #44, #45, #64 (W-03) and #65 (W-04). #66 was updated with main to fix an `.arb` conflict. The other open PRs still merge cleanly and wait for Praveen's review.
- Needs a decision: V8 (Delivered with an unpaid balance), and whether to keep the login type list.
- AC: each branch passes on a device in Arabic and French; `flutter analyze --no-pub` has no new errors (0 errors on the combined test branch `test/retest-2026-11-04b`).

**P14. Test day 2 Nov follow-up.** ✅ App fixes merged to `main` on 2–3 Nov (tip `dd04029`); **not yet retested on a device**. Notes: `test-day-2026-11-02-vendor-issues.md` (issues), `test-day-2026-11-03-fixes.md` (fix log), both untracked in the repo root.
Fixed in the app (branch → issue): support messages grey screen (`fix/support-messages-grey-screen`, V13); pharmacy Mark as Reviewed and quote prescription image (`fix/pharmacy-mark-reviewed`, V5/V6); no "Online payment" guess when the list has no `payment_type` (`fix/unknown-payment-not-online`, V3); water details Accept/Prepare/Ready/Reject and delivery-vs-pickup (`fix/water-order-details`, V2/V4); laundry paid/final after a weight top-up (`fix/laundry-paid-final-amounts`, V7); Arabic/French names kept on save (`fix/keep-translated-names-on-save`, V9); restaurant Mark Out Of Stock (POST) and Order Rules in Settings (`fix/restaurant-stock-and-order-rules`, V10/V12); Update Stock on `updateRestaurantMenuStock` (`fix/restaurant-strings-and-ux`, V11); server times in phone time and dates in the app language (`fix/server-times-all-sections`, `fix/frontend-leftovers`); instant Accept (`fix/instant-accept`); translations for Restaurant Management, Add Item, Advanced Edit, pharmacy screens, reject sheets, units, plurals and validation messages (V17/V18).
Still open, backend (`praveensigo/saimpex-backend-new`, not filed yet): `vendorapp/dashboard` returns 0 products / 0 revenue (draft `issue-draft-vendorapp-dashboard.md`); cancel APIs have no reason field (V1); accept takes 8–20 s; water/gas/pharmacy lists lack `payment_type` (V3); laundry `total_paid` should be the amount collected (V7); new-order push lacks `order_code`; server times without UTC offset; local store My Store shows 0 products (V14, #141); document `updateRestaurantMenuStock` / `restaurantMenuStockLogs`.
Needs a decision: laundry Delivered with an unpaid balance (block or confirm, V8).
AC: every item in the retest list of `test-day-2026-11-03-fixes.md` passes on a device against dev, in Arabic and French.

**P13. Release readiness.**
Real release signing (`key.properties`, not committed); iOS bundle id + `GoogleService-Info.plist`; fix or delete `test/widget_test.dart`; remove dead OTP login, `vendor/` fallbacks, unused deps (`tflite_flutter`, `camera`); add `shared_preferences` to `pubspec.yaml`; disable request/header logging in release.
AC: `flutter analyze` clean of errors; `flutter test` passes; signed release AAB builds on a clean machine.

---

## 7. Conventions

- **Branches**: `main` is the default. Work on a `fix/...` or `feat/...` branch and open a PR. Nothing is merged to `main` or released without Praveen's go-ahead.
- **Commits**: older history uses "commit after api integration on DD/MM/YYYY". From `bdb7b23` onwards: imperative subject line in plain English ("Save variants, option groups and images when adding restaurant items"), blank line, body that explains why and which API fields changed, and the backend branch it needs. Use the new style.
- **Endpoints**: add to `ApiEndPoints` in `lib/configs/ApiConfigs.dart`; never inline strings.
- **Server messages**: show `message_en` / `message_fr` / `message_ar` for the current language.
- **Strings**: add to all three ARB files, regenerate, use `S.of(context)`.
- **Design**: follow Figma; do not edit Figma. Note any screen built without a Figma design in this file.
- **No secrets in git**: no keystores, passwords, `key.properties`, `google-services.json`, API keys or tokens. Do not log tokens or passwords (commit `fb08465` removed token logs; keep it that way).
- **Base URL**: do not commit a local URL in `ApiConfigs.dart`.

---

## 8. Known issues and risks

1. **Local store routed to grocery endpoints.** Backend `groceryOrders` filters `order_type = 2`; local store orders likely never appear. Unverified with a real account.
2. **Gas routed to Water section**, but backend `HomeController` treats type 10 as a service vertical. Needs a backend decision.
3. **Edit item loses variants/options** (UI shows them, save does not send them).
4. **Endpoints with no backend route**: `vendor/...` fallbacks (see 5.2). (`exportMenuItems` and `importRestaurantMenuItems` were restored on the backend and the export works since V9.)
5. **Mock data**: removed in V6. Where the backend has no data (Water delivery calendar/history, some Home Cleaning fields) the block is hidden; gaps in `docs/V6_BACKEND_ISSUES.md`.
6. **Dead OTP login path** saves a fake `mock_token` (`lib/controller/otp_controller.dart`). Not reachable now; remove.
7. **Release signed with the debug key**; iOS not configured (template bundle id, no Firebase plist).
8. **Localisation gaps**: Pharmacy, Restaurant Management, Add Item and Advanced Edit translated on 2–3 Nov (P14); FR/AR wording is machine-written and needs the SAIMPEX Arabic review. Reject/pause reasons are sent to the API in English while shown translated.
9. **Logging**: `DioClient` logs headers and bodies (includes the Bearer token) in all builds. Guard with `kDebugMode`.
10. **Pusher key hard-coded** in `lib/configs/PusherConfig.dart` (a public key, but it should come from config so DEV and LIVE can differ).
11. **No automated tests** beyond the receipt builder; template widget test fails.
12. **Scope conflict**: the FRD says vendors must not manage drivers; the V2 decisions file says they can. Follow the decisions file.
13. **Login dropdown** for app type is still shown but ignored. Consider hiding it to avoid confusion.
14. Unused heavy dependencies (`tflite_flutter`, `camera`) increase app size.
15. ~~Vendor pushes arrive in French while the app is in English (DEV test 1 Dec, BUG-081; "Livraison commencée !" after the driver's Start Delivery)~~ **Fixed (`fix/push-language-sync`)**: the server sends each vendor's pushes in `users.preffered_locale`, which the app never set. Now `login` sends `language` (all three login calls), and `POST vendorapp/updateLanguage` runs on every language change and once per app start while logged in (`LocalizationService.syncToServer`).
16. **Push reaches only the last logged-in device (backend).**
    - The server keeps one push token per user (`users.fcm`): each login overwrites it, and logout empties it.
    - The vendor app and the kitchen app log in as the same user, so they take the token from each other, and the web panel gets nothing.
    - Needs a per-device token table and multicast; see `BACKEND-requests-2026-12-01.md` §1.
    - No app change can fix it.
17. **Order updates use the new-order push type (backend).** Customer cancellations and the kitchen's Prepare / Ready pushes come as `other_order_request`. The app tells them apart (`lib/utils/push_kind.dart`); the backend should still send a type per event (§2 of that file).

---

## 9. Vendor web panel (related project)

- Repo: `praveensigo/saimpex-vendor-phase2` (GitHub), branch `fix/v2-dev-server` (latest commit "Build against the V2 dev server").
- Stack: Vue 3 + Vite, Vuexy template, Pinia, vue-i18n, axios/ofetch, pusher-js.
- API: the **vendor web API** `https://<host>/api/vendor` (`routes/vendor.php` in the backend), not `vendorapp`. Config in `.env` (`VITE_VENDOR_API_BASE_URL`, `VITE_STORAGE_BASE_URL`, `VITE_PUSHER_APP_KEY`, `VITE_PUSHER_APP_CLUSTER`; see `.env.example`). `.env.production` points at the DEV server.
- Run: `npm install` (or `pnpm install`), `npm run dev`, `npm run build`.
- Coverage: pages for restaurant, grocery, local store, pharmacy, water, laundry, car wash, services (bookings, types), courier, express, baskets, coupons, delivery boys, earnings, reports, chat, notifications, settings, staff. Integration notes in its `docs/` folder (`CARWASH_INTEGRATION.md`, `LAUNDRY_INTEGRATION.md`, `PHARMACY_INTEGRATION.md`, `WATER_INTEGRATION.md`).
- Relation to this app: same vendors, same database, different API prefix. Every vendor type logs in to both the web panel and this app (final, 1 Nov); the app's login toast for laundry and car wash is temporary until V14. When you add a feature to the app, check whether the web panel already has it; the matching `routes/vendor.php` controller often shows the business rules. Keep behaviour the same in both.

---

## 10. Useful references

- Decisions and API phases: `praveensigo/saimpex-backend-new/docs/V2_DECISIONS_AND_PLAN.md`
- Backend vendor app routes: `praveensigo/saimpex-backend-new/routes/vendorapp.php` (branch `integration/v2`)
- Figma: file `gcPrdiT2s5VbO51zOdwT36`, page "Vendor Apps & Driver App", node `5:4744` (view only)
- Older vendor design reference: ourworks.co.in/saimpex-vendor-design
- Team scope: `docs-scope/V2_TEAM_SCOPE.txt`, `docs-scope/FUNCTIONAL_REQUIREMENTS.txt` (on Praveen's Mac; ask for a copy)

## Backend updates since this handover

| Date | Change | What the app must do |
|---|---|---|
| 31 Oct 2026 | Orders can have `payment_type` 3 = Wallet and 4 = Pay After Delivery. | Label them "Wallet" and "Pay After Delivery". Neither is cash; vendor earnings follow the existing paid/unpaid rules. ✅ V4: `lib/utils/payment_type.dart` (`paymentTypeLabel`, `isCashPayment`) used in restaurant/grocery order details, sales report details, pharmacy cards + OTC detail, water order list + detail, and the printed receipt (English). Also fixes water detail showing the raw code and pharmacy pending orders treating `1` as online. Mapping covered by `test/payment_type_test.dart`; no Wallet / Pay After Delivery order on dev yet to see on screen. |
| 31 Oct 2026 | Pre-orders: `GET vendorapp/preorders` (upcoming, soonest first); push `type: preorder_reminder` 30 min before. Accepting a pre-order does not call a driver; marking it Ready does. | Show a Pre-orders list/badge with the delivery time; handle the reminder push. ✅ V3 (`feature/preorders`). |
| 31 Oct 2026 | Grocery substitution: on a grocery order before Ready, pick a line → choose a substitute from own items (or "unavailable") → `POST vendorapp/orders/{id}/substitutions`; list with `GET` same path. Customer has 10 min, then auto-accept. | Add a "Suggest substitute" action per line and a status chip (pending / accepted / rejected / auto). |
| 31 Oct 2026 | Substitution rule change: customers pay the extra for pricier substitutes (wallet, then cash/online). An unanswered pricier substitute is removed, not auto-accepted. | Show the result status; no app change needed beyond that. |
| 31 Oct 2026 | **Token logging removed** (merged). **V1 (edit item saves variants/option groups) is not done**: the edit screen never loads the item's variants/options from the server, saves through the legacy `updateRestaurantMenuItem`, and uses the legacy menu-item id. Proper fix: load `restaurantCatalogItemDetail` (variants with ids, option groups, extras) into the screen models and save with `updateRestaurantCatalogItem` (same body as add + `item_id`; variants with `id` update in place). Needs device testing — Stephy's first task when back. | Known limitation in the 31 Oct review build. |
| 31 Oct 2026 | Pharmacy quote lines take `availability`, `requested_quantity`, `alternative_for`; the server computes the total (§6.15). Water subscriptions can be `pending_payment` (hide until paid). Gas bookings show `empty_cylinders_to_collect`. | V11 unblocked for the quote part. |
| 31 Oct 2026 | Hide / unhide a product: `POST vendorapp/products/visibility` {`product_type`, `id` (catalog item id for restaurants), `hidden`}. Response `status` 1 visible / 2 blocked by Admin / 3 hidden. | Add a Hide/Show toggle and a "Hidden" chip on the product list (§6.21). |
| 31 Oct 2026 | `GET vendorapp/orderRules`: minimum order value and default preparation time (set by Admin, read-only). | Show both on the store settings/profile screen (§6.22). |
| 31 Oct 2026 | **Routing answered (V12, P3/P4):** login returns `app_section` (`restaurant`, `grocery`, `pharmacy`, `water`, `local_store`, `service`). Local store (11) → `localStore*` endpoints (grocery ones filter order_type 2, so its orders never show there). Gas (10) → `service*` endpoints, **not** `water*`; bookings include `empty_cylinders_to_collect`. | Route by `app_section` instead of mapping types in the app (§6.23). ✅ Local store done (`feature/vendor-routing`). **Gas (10): decided (Abhinav, 31 Oct) to use the Water UI** (no gas design; water's bottles + returnable bottle match cylinders + empty-cylinder exchange). It already opens the Water section, but gas bookings are service bookings, so the water endpoints return nothing for gas: **waits for backend praveensigo/saimpex-backend-new#84**. |
| 31 Oct 2026 | **Change:** hide product is now `POST vendorapp/updateProductVisibility` {`vertical`: food/grocery/local_store/pharmacy/water, `menu_id`, `hide_for`: 1h/4h/today/forever/until/show}. The `products/visibility` endpoint from this morning is removed. | Build V10 against this one (§6.21). |
| 31 Oct 2026 | `GET vendorapp/orderRules` also returns `delivery_fee_type`, `delivery_fee_value`, `delivery_fee_paid_by`, `delivery_model` (Admin-set). If the vendor pays delivery, the fee is deducted from its earnings. | Show them read-only on the store settings screen (§6.22). |
| 31 Oct 2026 | `GET vendorapp/commissionRules`: the store's commission rules (read-only) and `fallback_percent`. | Optional: show on earnings/settings (§6.24). |
| 31 Oct 2026 | **Vendor app decisions (Praveen):** laundry (7) and car wash (8) get app sections (V14) and keep the web panel; grocery and local store use the restaurant design; gas uses the water design with one-time orders + refills only (no subscriptions; backend #84); home cleaning matches its design (V15); Android + iOS, Android first. | Backend `V2_DECISIONS_AND_PLAN.md` §14 |
| 31 Oct 2026 | **Gas on the water endpoints (#84, on dev):** water order and product endpoints serve gas vendors (type 10); `app_section` = `water`; rows carry `empty_cylinders_to_collect`, detail lines `is_returnable`; gas has no stock (`updateWaterItemStock` → 422). | ✅ `feature/gas-on-water`: gas hides subscriptions / stock / returnable toggle and shows empty cylinders to collect. |
| 31 Oct 2026 | **Gas (10) → Water section (#84):** login `app_section` for gas is now `water`. The water order and product endpoints return the gas vendor's bookings (with `empty_cylinders_to_collect`; lines say "Cylinder") and gas items (no stock; `updateWaterItemStock` → 422). | Send gas vendors to the water section; hide stock controls for gas (§6.23). |
| 1 Nov 2026 | **Final (Praveen): every vendor type has both logins, this app and the web panel**, including laundry and car wash. The app gets a section for every type (laundry + car wash: V14, which removes the login block). | Backend `V2_DECISIONS_AND_PLAN.md` §18 |
| 1 Nov 2026 | **Opened #137:** `groceryMenuItems` should return `stock` per item for the substitute picker. | Picker shows "N in stock" once the field arrives; nothing else to change. |
| 23 Dec 2026 | **`GET vendorapp/orderBatch?order_id=`** (backend #384): the batch trip an order is delivered in, or `batch: null`. The store cannot mark an order delivered (422) while a batch driver has it. | Done: Batch trip card on every order details screen with a driver; laundry's "Mark as Delivered" is hidden then. No Figma screen: built in the style of the order details cards. |
| 1 Jan 2027 | **Prescription pushes and notification tags** (backend #448): `prescription_request` / `prescription_declined` / `prescription_cancelled` with `prescription_id`; every push has an Android `tag`. | Done: a tap opens the prescription; no new-order popup for them. |
| 1 Jan 2027 | **`GET vendorapp/orderInvoice?order_id=&paper=58\|80`**: the web panel's invoice as a PDF, laid out for the receipt printer. Product names now come from the order type's own catalogue. | Done: every Print button prints it (§3.7). The backend must be deployed first. |
| 4 Dec 2026 | **Dish note (#192, BUG-002):** restaurant and grocery order details return `item_note` per line (backend PR #250, on `main`; **not yet on dev**: it needs the hPanel deploy and the `add_item_note_to_cart_and_order_items` migration). | ✅ `fix/item-note-order-details`: Order Details shows the note under the dish. Nothing shows until dev runs #250. |

## Server environment (2 Jan 2027, replaces any hard-coded base URL notes above)

The app asks `https://api.saimpexenterprise.com/api/appConfig` at startup which server to use (Admin → Settings → App environment). Order: that answer, then the last saved answer, then the build default. A change applies at the next cold start. Each server keeps its own saved login on the phone.

| Build | Flag |
|---|---|
| Follows Admin (test builds) | none |
| Store build | `--dart-define=SAIMPEX_DEFAULT_ENV=live` |
| Pinned to one server, ignores Admin (local work, QA) | `--dart-define=SAIMPEX_ENV=dev\|staging\|live` |

**Updating phones that already have the app:** their saved login is treated as `staging`. If those installs used another server, add `--dart-define=SAIMPEX_PREVIOUS_ENV=<dev|staging|live>`.

Code: `app_environment.dart`; tests: `test/app_environment_test.dart`. A new preference that belongs to the phone, not the account, must be added to `_deviceKeys`.
Native code changed nowhere, but startup did: ship as a store build.
