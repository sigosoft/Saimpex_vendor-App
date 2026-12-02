
## 5. Kitchen app: Abhinav's test report, retest and fixes (afternoon)

- **Cause of the "fixed" bugs coming back:** the report's fixes (build `kitchen-48ea61c`) live on `fix/v2-dev-server` (66 commits) and were **never merged into `master`**. Today's first kitchen build was from `master`.
- **New branch `fix/report-bugs`** (pushed, no PR). It contains:
  - `fix/v2-dev-server`
  - `master` (release signing, 1.0.3+5)
  - today's error handling
  - the fixes below.
  - Built in the worktree `D:\Sigosoft\Flutter\Saimpex-Kitchen-App-report`, so Stephy's uncommitted base-URL edit in the main kitchen checkout stays untouched. That edit is no longer needed: this branch already uses `…/api/kitchen/` without `/public`.
- **Fixed today:**
  - P0 Prepare started a different order (`372a859`, test `fae5871`).
  - Pre-order card had no order number (`6b6a3b5`).
  - Prepare waited for the printer and a failed print was silent (`d2f1f51`).
- **Retested on the phone, all PASS:**
  - timer colours and overrun alarm banner
  - pre-order "start at"
  - voice note
  - live sync both ways
  - K-B3, K-B4, K-B6
  - first-open language
  - FR and AR
  - Articles grouping
  - offline Retry
- **Test report (Claude Doc):** https://claude.ai/artifact/KVpDYJDTFJhpLDSM5TiiBp (private until shared).

## 6. Test-report fixes, vendor + kitchen (afternoon, 1 Dec)

- **Vendor PR [#153](https://github.com/sigosoft/Saimpex_vendor-App/pull/153)**, branch `fix/vendor-test-report`, worktree `D:\Sigosoft\Flutter\Saimpex_vendor-App-fixes`.
  - It also contains `fix/status-tab-counts-always`, `fix/dialog-close-buttons` and `fix/error-handling`; merge #153 instead of those three.
  - Fixes:
    - live home refresh: Pusher `vendor.order.status` on `saimpex-vendor-order`, plus the 30 s check
    - scrolling home; Auto-Accept moved to Business settings
    - failure popup with the server's reason
    - success popups close by themselves after 2.5 s
    - clean "Printing failed" message
    - Crashlytics wired in
    - cancel push no longer rings "New order!"
  - Analyzer: 0 errors. Tests: 75 pass. Release build 1.0.10+12 installed on the phone. Build number 12 was needed because the phone had build 11.
- **Kitchen PR [#27](https://github.com/sigosoft/Saimpex-Kitchen-App/pull/27)**, two new commits:
  - refused Prepare/Ready now shows the reason
  - Crashlytics ready but **off until `android/app/google-services.json` is added**: register `com.saimpex.kitchen` in Firebase.
- **Not done:** "replace the leftover template view icon". No such icon was found; the exact screen is needed.
- **Backend:** send customer cancellations with their own push type; today they use `other_order_request`.
- **Not checked on the phone:**
  - live refresh from a kitchen action on build 12
  - the auto-close timing
  - a Crashlytics report reaching the console
- **Phone state:** an unasked Wi-Fi/data off was reverted at once (both on, Wi-Fi connected). Display density is 300.
