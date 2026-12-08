# SAIMPEX vendor app + kitchen app: handover, 1 Dec 2026 (final)

**Read this file first.** It replaces the 1 Dec notes in `HANDOVER-vendor-app-2026-12-01.md` (kept for the detail).

Team rules are in `CLAUDE.md`:
- Dev server only.
- EN/FR/AR for every string.
- One task = one branch = one PR.
- Praveen approves every merge.
- No passwords or tokens in chat, commits or logs.
- Figma is never edited.

---

## 1. Where everything is

| What | Where | State |
|---|---|---|
| **Vendor PR** | [sigosoft/Saimpex_vendor-App#153](https://github.com/sigosoft/Saimpex_vendor-App/pull/153), branch `fix/vendor-test-report` | Open, waiting for Praveen. **It contains `fix/status-tab-counts-always`, `fix/dialog-close-buttons` and `fix/error-handling` too: merge #153 instead of those three.** |
| **Kitchen PR** | [sigosoft/Saimpex-Kitchen-App#27](https://github.com/sigosoft/Saimpex-Kitchen-App/pull/27), branch `fix/report-bugs` | Open, waiting for Praveen. It brings `fix/v2-dev-server` (66 commits, never merged before) + `master` + today's fixes. After merging, `fix/v2-dev-server` can be closed. |
| Vendor worktree | `D:\Sigosoft\Flutter\Saimpex_vendor-App-fixes` (branch `fix/vendor-test-report`) | Clean, pushed. |
| Kitchen worktree | `D:\Sigosoft\Flutter\Saimpex-Kitchen-App-report` (branch `fix/report-bugs`) | Clean, pushed. |
| Kitchen main checkout | `D:\Sigosoft\Flutter\Saimpex-Kitchen-App` | Has Stephy's **uncommitted base-URL edit**. The PR branch already uses `…/api/kitchen/` without `/public`, so the edit can be dropped. |
| Phone APK (vendor) | `build/app/outputs/flutter-apk/` in the vendor worktree, release **1.0.10+12** | Installed on the Samsung M11. Build number 12 was needed because the phone had build 11, and Android refuses downgrades. |
| Before/after screenshots | `test-day-screenshots/2026-12-01/` (this repo, untracked) | 18 images, listed in §5. |
| Kitchen test report (doc) | https://claude.ai/artifact/KVpDYJDTFJhpLDSM5TiiBp | Private until shared from its Share menu. |

**Building a vendor release from a worktree:** copy `android/key.properties` and `playstore_key` from the main checkout into the worktree, build, then delete the copies. Both are git-ignored.

**Kitchen app tools:**
- intl_utils isn't a kitchen dependency, so generate strings with `dart pub global run intl_utils:generate`.
- Use Flutter at `D:\Downloads\flutter_windows_3.44.4-stable`.

---

## 2. Asana tasks assigned to Stephy RN (Saimpex_V2 project): status

| Asana task | Status | Where |
|---|---|---|
| Vendor: home doesn't refresh order status or tab counts | ✅ Fixed. The home listens to the backend's live Pusher event `vendor.order.status` on `saimpex-vendor-order` (filtered by `vendor_user_id`), and the 30 s check reloads the counts. Phone: a customer cancel left Pending within ~3 s. | #153 `ec6004c`; tab counts on every tab `c41ffe7` |
| Vendor: home top should scroll; hide oversized auto-accept | ✅ Fixed. Only the top bar is fixed. The Auto-Accept card is removed; its switch is in **Settings › Business settings › Store availability**, plus one slim line on the home while it's on. **"Mark as busy" was not touched**: it stays on the My Restaurant screen (decided). | #153 `89f412c` |
| Vendor: failed accept closes spinner without an error | ✅ Fixed. A failure popup shows the server's reason, e.g. "Order not found or already accepted" (seen on the phone). Reject / Ready / Prepare work the same way. | #153 `e0650b6`, `417797e` |
| Vendor: pop-ups don't close after an action | ✅ Success popups close themselves after 2.5 s; failure popups stay. Every × now has a 40–44 px tap area (~30 files). | #153 `e0650b6`, `c943d43`, `644b502` |
| Vendor: no printer shows a raw "platform exception" | ✅ "Printing failed. Check that the printer is on and paired." (EN/FR/AR), on home, View All, order details and Accept & Print. | #153 `cbdb03f` |
| Mobile apps: add Firebase Crashlytics | ✅ **Vendor:** wired in (Gradle plugin + error handlers), release builds only. ✅ **Kitchen:** on since 1 Dec 17:00 (#27 `32a58f3`, google-services.json added; starts on the phone). Enable Crashlytics in the Firebase console for the kitchen app (§4b-4). ❌ **Customer and delivery apps:** not done (other repos, other owners). | #153 `01e0efb`, #27 `218014b` |
| Vendor: replace the leftover template view icon | ❌ **Not done: the icon couldn't be identified.** Template food images (Burger.jpg, Soups.png…) and `profile_mypoints_icon.png` are in `lib/assets/images` but used nowhere. No eye/view icon looks like a leftover. **Needed: a screenshot of the screen showing it.** | — |
| Log the vendor bugs with before/after screenshots | ⚠️ Partly. Screenshots are in `test-day-screenshots/2026-12-01/` (§5). Not yet posted to Asana (the Claude in Chrome extension wasn't connected). | — |
| New-order alert only on the latest logged-in phone, not on web | ❌ **Backend.** The server keeps one push token per user (`users.fcm`) and each login overwrites it; logout empties it. Needs a per-device token table. Nothing in the app can fix it. | backend |
| Kitchen: grouping key merges portions (#148) | ⚠️ The kitchen app already keeps Full/Half apart (`item_grouping_test`). The server's `group_key` is still wrong: backend issue #148 is **open**. | backend |
| Arabic/French FAQ & refund text garbled (#148) | ❌ Backend data, #148 open. | backend |
| Share test report (customer, kitchen, delivery) | ⚠️ Kitchen report done (doc link above). Customer and delivery apps not tested. | — |
| Demo data: portions/extras at food.01, French name for Garden Salad, driver records, OTP test numbers | ❌ Praveen / Admin. | data |

---

## 3. Other fixes on the PRs (found while testing)

**Vendor #153:**
- **A customer's cancellation rang "New order!"**: the backend sends cancellations with the new-order type `other_order_request`. Pushes with status 10 or cancel wording (EN/FR/AR) now only refresh the list. Test: `test/push_kind_test.dart`. (`b253926`)
- **Clean error messages everywhere:** 135 raw-error displays replaced; never an API path.
  - `lib/utils/app_error.dart`: `friendlyError()`, `serverMessage()`.
- **Loaders** stop after 30 s and show Retry (`LoadingTimeout`, `ErrorRetryView`).
- **Offline:** one shared 10 s wait, so "No internet" + Retry appears in ~18 s.
- **Crash screen** with Retry.

**Kitchen #27:**
- **P0: Prepare started a different order.** The card order and the button's list order differed. Fixed, with a test. (`372a859`, `fae5871`)
- A **pre-order card** had no order number. (`6b6a3b5`)
- **Prepare** no longer waits for the printer; a failed print says so. (`d2f1f51`)
- A **refused Prepare/Ready** says why. (`2ae9d56`)
- **Same error handling as the vendor app:** clean messages, 30 s loader limit, Retry, 10 s offline wait, logs without token/password. (`54df9ac`, `eb73abd`)

**Checks:**
- Vendor: analyzer 0 errors, **78 tests pass** (75 + 3 push tests added at 16:10, see §4b-2).
- Kitchen: 0 errors, **45 tests pass**, profile build OK.

---

## 4. Not checked on the phone yet

- Vendor build 12: live refresh triggered by a **kitchen** Prepare/Ready (only a customer cancel was tested).
- A real Crashlytics report reaching the Firebase console.
- The **fixed-height** failure popup after the height fix (the old full-height one is in the screenshots). Since live refresh landed, a cancelled order leaves the screen before Accept can be tapped. Reproduce with two devices accepting the same order.
- Kitchen: the grocery.08 refusal (needs its password typed on a device), portions/extras (no demo data), the alarm sound (kitchen sounds were off on the test phone), Bluetooth printing (no printer).

---

## 4b. Checked later (1 Dec, 15:55)

- **Success popup auto-close: PASS** on build 12 (ORD-001593). Shown ~7.1 s after Accept (server reply time), gone by 10.5 s.

## 4b-2. Checked later (1 Dec, 16:00–16:25), signed test build 1.0.10+13

The test build is from #153 at `6773fdd`. It's only on the phone, not for Play.

- **Live refresh from the kitchen: PASS.**
  - Kitchen Prepare (ORD-001593, ORD-001583): Accepted → Preparing counts changed on the vendor home within 4–5 s, with no tap.
  - Kitchen Ready (ORD-001583): Preparing 05 → 04, also without a tap.
- **Found and fixed: kitchen Prepare / Ready rang "New order!"** (#153 `6773fdd`).
  - Cause: the kitchen sends these pushes with type `other_order_request`, the same as a customer cancel. A genuine new order is `new_order_request`.
  - Symptom: the app showed the "New order!" popup, and a system notification "A new order!", with the new-order ring, for an order that was already accepted.
  - Fix: `isNewOrderPush()` (`lib/utils/push_kind.dart`) never treats `other_order_request` as new. Both the popup and the notification use it.
  - The new-order notification text is now in the app language (it was English only).
  - Phone: kitchen Prepare now shows only the server's message ("Préparation de la commande commencée !"), with no popup. A real new order (ORD-001594) still rings.
  - 3 new tests. Totals: **78 tests pass**, analyzer 0 errors.
- **Failed-Accept popup (fixed height): PASS.** ORD-001594 was accepted by API first, then Accept was tapped on the phone. The popup is compact, says "Order not found or already accepted", and stays open until × is tapped.
- **Kitchen app refuses a grocery login: PASS.** grocery.08 gets "The Kitchen app is for restaurants only. Please use the SAIMPEX vendor app." in Arabic, on the phone. The kitchen app was then logged back in as food.01.
- **Screenshots added** to `test-day-screenshots/2026-12-01/`:
  - `vendor-kitchen-prepare-rang-new-order-before.png`
  - `vendor-kitchen-prepare-no-popup-counts-live-after.png`
  - `vendor-kitchen-prepare-notification-text-after.png`
  - `vendor-kitchen-ready-counts-live-after.png`
  - `vendor-failed-accept-popup-fixed-height-after.png`
  - `kitchen-grocery-login-refused-arabic.png`
- **New test data (food.01):**
  - ORD-001594 (Mint Tea + Thieboudienne, 400 MRU, cash) is **Accepted**.
  - ORD-001593 is in Preparing; ORD-001583 is Ready.
  - It was placed as the demo customer Aminata Sow by API, which sent a WhatsApp OTP to the demo number.
- **For the backend list:** the kitchen's Prepare / Ready pushes to the vendor should get their own type (e.g. `order_status_changed` with `status`), like cancellations.
- **Still not checked:**
  - a Crashlytics report in the Firebase console (needs console access);
  - kitchen portions / extras (no demo data);
  - kitchen alarm sound;
  - Bluetooth printing.

## 4b-3. Backend fixes rechecked on dev (1 Dec, 16:30–16:45)

The backend says the `BACKEND-requests-2026-12-01.md` items are solved. The behaviour is live on dev, but **`integration/v2` on GitHub has no commit after 12 Nov** and no December changelog entry. Ask the backend to push and log the changes.

| Request | Result on dev |
|---|---|
| 1. Push tokens per device | ✅ **Fixed.** A second "device" logged in through the API with a dummy token, and the phone still got the next push (ORD-001594 Ready). After that device logged out, the phone still got the next one (ORD-001587 Ready). A kitchen login doesn't silence the phone either. Screenshots: `push-per-device-…`. Web panel push not checked. |
| 2. Cancel / kitchen pushes typed as new order | Can't see the push data from here. The app no longer depends on it (#153 `6773fdd` treats `other_order_request` as an update). |
| 3. #148 FAQ / refund text | ❌ **Still garbled.** `getFaqs` question_ar / answer_fr and `getRefundPolicy` _ar are double-encoded. Cancellation policy is fine. #148 is still **open**. |
| 3. #148 group_key | Not checkable: food.01 still has no dishes with portions. |
| 3. #148 actions scoped to the restaurant | Not tested: acting on another vendor's order on dev was blocked as unsafe. The backend should confirm it. |
| 4. Raw exception text | Not reproducible from outside. |
| 5. Refusals as HTTP 200 + `status:false` | ✅ **Fixed.** Now **HTTP 409** with `message_en/fr/ar` and `data.status`: "This order is already ready. Please refresh." (kitchen), "This order is already accepted. Please refresh." (vendor accept). Both apps read the reason from 4xx replies (`app_error.dart`), so they still show it. |
| 6. Demo data | ❌ **Not done.** Garden Salad has no FR/AR name; no portion dishes at food.01; ORD-001541 / -001500 / -001489 are still Ready. |

**One unexplained miss.** At 16:40 the phone got no push, right after a vendor API login sent **no** `fcm` field. It worked again after the app was reopened, and could not be repeated with a kitchen login. Worth asking the backend whether a vendor login without `fcm` replaces the device's token with an empty one.

## 4b-4. Kitchen Crashlytics switched on (1 Dec, 17:00)

- Stephy added `google-services.json` (Firebase project `saimpex-kitchenapp`, package `com.saimpex.kitchen`). It's committed on kitchen #27 as `32a58f3`; it's client config, and the vendor repo also keeps its file in git.
- **Phone, release build:** "Initializing Firebase Crashlytics 20.0.3", then "FirebaseApp initialization successful". The app runs normally as food.01.
- **To do in the Firebase console:** Crashlytics → **Enable** for the kitchen app. Until then the SDK logs "Settings request failed" (404) and reports may not arrive. After enabling, check that the first release crash shows up.
- The kitchen PR now needs this file in the worktree for future builds. It's in git, so nothing to copy.

## 4b-5. Vendor app, 2 Dec: time zone + test report (`Saimpex_V2_Bugs_By_Developer.pdf`)

New PRs, all based on #153 (merge #153 first). Each is on its own branch.

| PR | Bug | Fix | Phone |
|---|---|---|---|
| #154 `fix/mauritania-time` | [HIGH] order time 5h30 off vs customer app; BUG-032 pre-order time | All times in Mauritania time (GMT), never the phone's zone: `toMauritaniaTime()`, `mauritaniaNow()` (`lib/utils/utils.dart`). Same rule as admin PR #63. | ✅ Phone on India time: ORD-001623 server 19:06Z → 07:06 PM (card, details, timeline); pre-order ORD-001587 01/12 10:34 = driver app. |
| #155 `fix/vendor-reject-wording` | BUG-082 | Reject toast "Order rejected" (EN/FR/AR) instead of "Order cancelled successfully". | ✅ 2 Dec 10:36: Reject on ORD-001629 → "Order rejected". |
| #156 `fix/vendor-push-language` | BUG-081 | App sends its language at login, on language change (`POST updateLanguage`) and at start; the server sends pushes in `users.preffered_locale`. | ✅ 2 Dec 10:35: new-order push for ORD-001629 arrived in English ("New order #ORD-001629 received."). |
| #157 `fix/home-pinned-tabs-only` | BUG-072 | Search + status tabs pinned under the top bar while orders scroll. | ✅ Screenshots in `test-day-screenshots/2026-12-02/`. |

Checks: analyzer 0 errors, **80 tests pass** (PC on India time).

**Not app fixes:**
- **BUG-028 (accept timeout):** the server cancels unaccepted orders after **24 h** (`orders:cancel-unaccepted --hours=24`, hourly). ORD-001580 at ~6 h was within that. A shorter timeout is a product decision for Praveen.
- **Earnings "View all":** still the same. It opens the full earnings orders list with the selected filter (`EarningsAllOrdersScreen`). The task says "need to discuss", so nothing was changed.
- **Template view icon:** still not identified. A screenshot is needed.
- **Kitchen app has the same time bug** in one place: the pre-order pill and "Start at" use `toLocal()` (`lib/model/*OrdersModel.dart`). It isn't in the test report and wasn't changed.

**Status of the earlier vendor tasks (all on #153):** failed Accept error, home top scroll + Auto-Accept hidden ("Mark as busy" untouched), pop-ups closing, printer message, home refresh and tab counts, Crashlytics (vendor). All are done and checked on the phone on 1 Dec.

**Round 2 test report (`Saimpex_V2_Round2_Bugs_By_Developer.pdf`, 2 Dec): one vendor app bug.**
- **R2-BUG-059, "Accept two pending orders in a row":**
  - **Stale list:** already fixed by #153 (the accepted card is removed at once, then a quiet reload) plus #157 (tabs pinned). The tester used the older 1.0.10 build.
  - **Phone ✅ (build with #153–#157):** ORD-001647 accepted, ORD-001648's card stayed under the tabs and was accepted right away. Pending emptied, Accepted 02. Screenshots: `vendor-accept-two-*.png`.
  - **"No prep-time choice on Accept":** not built. `acceptRestaurantOrder` takes only `order_id`, and the scope sets prep time per item and per vendor (default), not at Accept. A product question for Praveen.
- **Other vendor-related items in the updated report:**
  - **No push in the background (E2E-07-06):** works now. ORD-001629's new-order push arrived with the app in the background on 2 Dec.
  - **Accept timeout:** server rule, 24 h.
  - **food.01 login failing:** that's vendor web, not the app. food.01 has its own password.
- **Test orders added on 2 Dec (food.01, demo customer):** ORD-001629 (rejected), ORD-001647 and -001648 (Accepted). Cancel them from Admin if they get in the way.

## 4b-6. State at end of 2 Dec (read this first next time)

**Merged into `main` and pushed (2 Dec, `08e8f5a`), with Stephy's OK and without Praveen's review:**
- PRs merged: #143–#155, #157, #158, #159.
- #156 was closed as a duplicate of #158 (same push-language fix; Stephy chose #158).
- Checks on the merged code: analyzer 0 errors, 80/80 tests.
- Conflicts fixed while merging:
  - `pharmacy/view/order_details_screen.dart` imports: both kept.
  - #147 called `serverTimeToLocal`, which #154 renamed. #154 keeps it as a deprecated alias of `toMauritaniaTime`.
- `main` is version **1.0.10 (11)**. The next Play upload needs a higher version code; check Play Console for the last one used.
- `test/rc-2026-12-02` is the combined test branch from before the merge (version 1.0.11+16). It's no longer needed.

**Open:**
- **#160 `fix/working-hours-tap-day` (R3-BUG-015, Round 3 report):**
  - Bug: tapping a day in Working Hours (restaurant / grocery / local store) did nothing. Days with time slots had only a delete icon, and closed days had no edit at all.
  - Fix: the whole day row now opens "Edit Working Hour".
  - Analyzer clean. **Not yet checked on the phone.**
  - Test: My Restaurant → Working Hours, tap a day with slots and a closed day ("-"), change the hours, save.
- **The merged `main` hasn't been run on the phone.**
  - The phone has a Play-key test build, code 15.
  - **The vendor Play upload key `playstore_key` is missing** from `D:\Sigosoft\Flutter\Saimpex_vendor-App`; `android/key.properties` still points to it. Find the backup, or no Play update can be signed.
  - A debug-key test build can only be installed after uninstalling the phone's app. Ask Stephy first.
- **Decisions needed (Praveen):**
  - Earnings "View all" (task says "discuss");
  - prep-time choice on Accept (R2-BUG-059, not in scope or API);
  - accept timeout (server cancels after 24 h; shorter?);
  - template view icon: needs a screenshot to identify it.
- **Not testable here:** iOS (needs a Mac), Bluetooth printing (needs a printer), a real barcode scan.

**Phone state:**
- Samsung M11 on Asia/Calcutta time, connected by USB.
- Vendor app: test build 1.0.10 (code 15, Play key) logged in as food.01, English.
- Kitchen app: test build 1.0.4 (code 7, kitchen key) logged in as food.01. The Play copy was uninstalled with Stephy's OK.

## 4c. For the backend team

**`BACKEND-requests-2026-12-01.md`** (repo root) is ready to send. It covers:
- per-device push tokens (alert on every device and the web panel; logout clearing all)
- a separate push type for cancellations
- #148: group_key, order actions not scoped to the restaurant, garbled FAQ
- raw exception text in replies
- 200 + `status:false` replies
- demo data and the kitchen Firebase registration
- the earlier drafts still to confirm

## 5. Screenshots (`test-day-screenshots/2026-12-01/`)

| File | Shows |
|---|---|
| vendor-tabcounts-before-only-selected-tab.png / …-after-all-tabs.png | Tab badges before / after |
| vendor-home-before-fixed-top-autoaccept-card.png | Home before: fixed top, Auto-Accept card |
| vendor-home-after-no-autoaccept-card.png, vendor-home-after-top-scrolls.png | Home after |
| vendor-failed-accept-popup-full-height-then-fixed.png | Failed Accept now explains itself (this shot is the first version, before the height fix) |
| vendor-live-refresh-after-cancel-removed-in-3s.png | Customer cancel left Pending without a refresh |
| vendor-success-popup-x.png, vendor-reject-sheet-x.png | Popups whose × was tested off-centre |
| vendor-offline-retry.png, kitchen-offline-retry.png | "No Internet Connection" + Retry |
| kitchen-prepare-wrong-order-before.png / …-right-order-after-and-print-failed-toast.png | P0 Prepare before / after |
| kitchen-preorder-no-number-before.png / …-number-after.png | Pre-order card before / after |
| kitchen-grouped-items.png, kitchen-arabic.png, kitchen-overrun-banner-french.png | Retest evidence |

**Before shots that don't exist:** raw "platform exception", silent failed Accept, popups not closing, home not refreshing. Getting them would need an older build, and Android refuses to install a lower build number over the current one.

---

## 6. Next steps, in order

1. Praveen reviews and merges **#153** (vendor) and **#27** (kitchen). Expect `.arb` conflicts: keep both key sets, then regenerate.
2. Get a screenshot of the **template view icon** from whoever reported it, then replace it.
3. Register the kitchen app in **Firebase** and add its `google-services.json` (turns Crashlytics on).
4. Post the before/after screenshots on the Asana tasks.
5. **Backend (Praveen / Kiran)**: send them `BACKEND-requests-2026-12-01.md`:
   - Push tokens per device: the new-order alert on all devices and web; logout clearing every device.
   - #148: group_key, FAQ/refund text.
   - A separate push type for customer cancellations.
6. **Admin / demo data:** portions and extras at food.01; French names; driver records; OTP test numbers; clean up the stale Ready orders ORD-001541 / -001500 / -001489.
7. Crashlytics for the **customer and delivery apps** (their owners).

**Test data left on dev (food.01):**
- ORD-001573, -001578, -001579 and -001582 are in Preparing / Ready.
- ORD-001583 and -001587 are Accepted (-001587 is a pre-order with a voice note).
- ORD-001588, -001589, -001591 and -001592 were cancelled by the customer.

Cancel the rest from Admin if they get in the way.

**Phone state:** Samsung M11, display density 300 (normal), Wi-Fi and mobile data on. It's logged in to the vendor app and the kitchen app as food.01.
