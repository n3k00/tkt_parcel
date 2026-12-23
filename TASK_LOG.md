# Task Log

## Android startup-dialog validation release (1.0.24+27)

- Bumped only the version from 1.0.23+26. Verified the release Dart source
  matches the current app source; all 89 tests passed again. Built the signed
  prod APK, verified package/versionCode 27/versionName 1.0.24, installer
  permission, and prior certificate continuity.
- Published `v1.0.24+27` as latest in the Android release channel. Verified
  public latest metadata and `tkt-parcel-prod.apk` size (89,953,331 bytes)
  and SHA-256 against the local APK. Retained the signed 1.0.23+26 base APK.
- To test: fully close and reopen production 1.0.23+26, reach Home online,
  check Update Now/Later, and verify upgrade to 1.0.24+27 with retained data.
  No manual device installation, database or behavior change.
- Operator subsequently reported that the launch dialog appeared and the
  in-app update succeeded. The connected ADB device still reports 1.0.21+24;
  independently confirming the reported updated device and data retention
  for this specific update remains pending.

## Android startup-check release (1.0.23+26)

- Pushed the startup-check implementation as `391778e`. Bumped to 1.0.23+26
  and built the signed prod APK from the verified isolated release source.
- Analyzer passed before the version bump; all 89 Flutter tests passed again.
  APK identity, versionCode 26, versionName 1.0.23, install permission and
  production signing certificate continuity verified.
- Published latest `v1.0.23+26` with `tkt-parcel-prod.apk` (89,953,331 bytes).
  Verified public latest-release metadata, asset size and SHA-256 against the
  local APK. Retained the prior 1.0.22+25 APK separately.
- No database or manual device installation changes. Startup dialog requires
  real-device validation with a newer available version. Users on 1.0.22 or
  older may need Settings > App Update to install this release first.

## Check for app updates on every fresh launch

- Removed the persisted 24-hour automatic-update limit. Home checks once per
  root Riverpod app session; a fresh app launch checks again even on the same
  day. Returning from another screen does not repeat the automatic request.
- Update Now passes the already checked release to the download screen and
  starts download after explicit user approval; Later remains available.
  Settings > App Update still runs manual checks independently. Offline/check
  failures remain non-blocking. Added bounded response/body wait for checks.
- Focused tests cover new launches, duplicate/concurrent checks, offline retry
  on a fresh launch/manual check, and direct/manual download screen behavior.
  All 8 focused tests and all 89 Flutter tests passed; analyzer found no issues.
- No database, version bump, APK build, GitHub publish or commit/push changes.
  Real-device startup prompt verification remains pending.

## Android updater validation release (1.0.22+25)

- Operator confirmed 1.0.21+24 works on the connected production test install
  and requested publication of 1.0.22+25 to exercise in-app updates.
- Bumped only the version; built signed prod APK using the same verified
  release source and certificate. All 84 Flutter tests passed again. Package,
  versionCode 25, versionName 1.0.22, install permission and signature verified.
- Published `v1.0.22+25` as latest in `n3k00/tkt-parcel-releases`, with asset
  `tkt-parcel-prod.apk` (89,953,331 bytes). Verified unauthenticated latest API
  and SHA-256 against the built APK.
- At publication, the connected device still ran 1.0.21+24; no manual install,
  uninstall or database change was performed.
- Operator subsequently reported successful Automatic Update installation and
  retained data. Independent ADB confirmation remains pending: the connected
  device still reports 1.0.21+24. Verify the updated device's installed version
  and remaining release smoke checks before broader distribution.

## Android updater-enabled release candidate (1.0.21+24)

- Bumped `pubspec.yaml` to `1.0.21+24` and built the signed production APK
  from `a9b17eb` plus the version bump in an isolated release copy, excluding
  only the test-only integration plugin. The source retains integration tests.
- `flutter analyze --no-pub` and all 84 Flutter tests passed. The prior public
  Supabase key was accepted by the live project; no credentials were changed.
- Verified APK package `com.theinkhathu.parcel`, versionCode 24, versionName
  1.0.21, install-package permission, v2 signature, and certificate continuity
  with 1.0.20+23. Artifact: `build/app/outputs/flutter-apk/app-prod-release.apk`.
- No connected device; manual in-place install, existing parcel/settings
  retention, login/printing, and real updater download/install remain pending.
- Subsequent device check: connected Android phone had only TKT Parcel Dev
  (1.0.18+21), not the production package. No APK was installed or removed;
  the production in-place upgrade test remains pending.
- On operator request, installed the signed 1.0.21+24 production APK alongside
  the Dev app on the connected phone and launched it successfully. Verified
  the production activity resumed, and the separate Dev package retained its
  original version, data directory and first-install time. This was a fresh
  production install, not an in-place production upgrade. Login and updater
  interaction remain pending.
- No database changes, GitHub Release publication, or version-bump commit/push.

## Android optional updater

- Created public `n3k00/tkt-parcel-releases` repository for Android APKs,
  separate from Windows releases. No APK or GitHub Release published.
- Added production-only daily update check, Settings update screen, GitHub
  release version/asset parsing, APK download/progress, SHA-256 and size checks,
  and Android installer handoff. No database, version bump, or build changes.
- Verified `flutter pub get`, `flutter analyze --no-pub`, focused update
  metadata tests, and the full Flutter test suite (84 passed). Physical
  install/update remains untested.
- Next: install updater-enabled signed APK manually on a test device, publish a
  newer verified signed APK, and test in-place update plus data retention.

## 2026-12-11 - Reconcile Gate driver rollout docs

- Updated project docs to reflect the live Gate picker and nullable-driver migrations. The signed 1.0.20+23 candidate still needs update-install/login/picker validation on a production Gate device.
- No APK build, device install, or database change in this documentation pass.

## 2026-12-10 - Build nullable-compatible Parcels candidate

- Bumped to `1.0.20+23` and verified release package and certificate against
  the prior production APK. Analyzer and 2 focused tests passed.
- Built from `fb1cebc` with the version bump in an isolated release copy that
  excluded the test-only integration plugin. Retained the test setup in source.
- Gate rollout awaits the staged picker RPC. No live migration, device
  upgrade, commit, or push was performed.

## 2026-12-10 - Run Gate picker on the Android device

- `flutter test integration_test/gate_picker_test.dart -d <device> --flavor fixture`:
  both Gate Ledger and Gate Incoming native tests passed. Assigned driver
  appeared; the active unassigned driver did not.
- Uses fixture provider overrides rather than Supabase. The fixture debug
  APK uses a separate package ID from both Dev and production.

## 2026-12-10 - Gate assigned-driver picker

- Gate Ledger and Incoming share a fail-closed picker fed by the staged
  assigned-driver RPC. Kept unassigned Driver decoding for display.
- Static analysis and both focused fixture tests passed. Dev debug APK built.
- No live DB change, production APK, or device UI test.

## 2026-12-10 - Stage nullable Gate Driver compatibility

- Gate Driver decoding now accepts NULL `vehicle_no` and displays an unassigned placeholder. No local or live database change.
- Verification: `flutter analyze --no-pub` and `flutter test --no-pub test/gate_driver_null_vehicle_test.dart` passed.
- Next: deploy a compatible client build before the separate server migration. No production APK was built in this stage.

## Current Status
TKT Parcel is an offline-first Flutter parcel voucher app focused on Android counter operations. It uses Riverpod for state management and Drift/SQLite for local parcel data. The project has durable context documentation in `PROJECT_CONTEXT.md` and database-specific notes in `DATABASE_NOTES.md`.

Latest release candidate: `1.0.19+22` signed production APK with Voucher Print Speed built and signature/package/version verified. Installing over an existing production app and confirming local-data preservation remains unverified because no Android device was connected for this build.

## Completed Work
- Operator reported that Fast `1024/4` on XP-P323B printed a complete terms voucher and three complete repeat reprints faster without a printer stall. Bumped release to `1.0.19+22`, built signed prod APK at `build/app/outputs/flutter-apk/app-prod-release.apk`, verified APK signature v2 and package `com.theinkhathu.parcel` versionCode `22` / versionName `1.0.19`. Signing certificate fingerprint matches the prior release candidate. Update-install/local-data retention on an existing production device remains unverified.
- Added device-local Voucher Print Speed presets in Printer Settings: Stable `180/12` default, Balanced `512/6`, Fast `1024/4` (bytes/ms). Voucher first print, reprint, and retry read this setting; TSPL labels stay unchanged. `flutter analyze`, 79 tests, and Android dev debug APK build passed. Physical XP-P323B full voucher plus three repeat reprints still require operator validation. No version bump or new production build for this feature.
- Prepared production update `1.0.18+21` after operator-confirmed real-device receiver/account/printer checks. `flutter build apk --release --flavor prod -t lib/main_prod.dart` with the production publishable key succeeded; APK signature v2, package `com.theinkhathu.parcel`, versionCode `21`, and versionName `1.0.18` were verified. The APK is `build/app/outputs/flutter-apk/app-prod-release.apk`. Update-install over an existing production app and local-data preservation remain unverified because no Android device was connected. No database migration is required.
- Fixed Receiver suggestion account-switch leakage: name/phone controllers clear on account ID change, and async results require the same active staff profile/account. Local phone search now accepts common `+`, `/`, and `.` formatting in addition to existing separators. Targeted tests, full `flutter analyze`, all 77 tests, and Android dev debug APK build passed. Real-device account-switch and printer checks remain for release validation.
- Replaced Receiver autocomplete's full-history stream watch with a debounced, branch-scoped local Drift lookup that returns at most five distinct receiver pairs. Stale async results are ignored and search failure does not block manual entry. No schema migration or server change. Full `flutter analyze` and 77 tests passed; real-device latency check remains.
- Updated `pos_printer_kit` from the old connection-fix branch to upstream root-package commit `d984b825b6337738b687c645a9b3485cfce81877`. `flutter pub get`, full `flutter analyze`, all 79 tests, and Android dev debug APK build passed. Real-printer scan/connect, receipt printing, and each label size still need operator verification before production release. No version bump or production build was made.
- Added Receiver Name/Phone suggestions on Create Parcel from branch-visible local parcel history. A selected name/phone pair fills both receiver fields; typing alone never replaces either field. Duplicate pairs collapse, while same-name/different-phone pairs remain separate. No database schema or Supabase changes.
- Verified receiver suggestion matching, limits, and field auto-fill with four targeted tests; targeted `flutter analyze` and `git diff --check` passed. Real-device keyboard/suggestion interaction remains to be checked.
- Removed unconditional Create Parcel form reset from Home mount. Form state now tracks signed-in user ID, and login/sign-out invalidates the draft; voucher completion keeps its existing reset/recovery behavior. Drafts are still memory-only across app process termination.
- Verified the form-reset change with six app/drawer/voucher widget tests, targeted Dart analysis of changed files, and `git diff --check`; all passed. Real-device draft preservation across profile refresh still needs operator verification.
- Split / Correct Voucher Reference offers case-insensitive `kg`-boundary parcel type suggestion chips from the parent; original reference text and server data stay unchanged.
- Refined split suggestions to show only unused parent segments: previous child parcel types and chips selected in the current dialog are excluded case-insensitively. Selecting multiple chips appends to the editable child Parcel Type; original reference text remains visible.
- Split suggestion visibility now follows the current editable Child Parcel Type text rather than a permanent clicked-chip list. Deleting or changing a selected segment restores its chip, while previous-child segments remain excluded.
- Expanded weight-only `kg` segments in Split / Correct suggestions using the preceding named-item prefix (for example, `ဂျပ်20kg19.5kg` suggests `ဂျပ်20kg` and `ဂျပ်19.5kg`). A later named segment updates the prefix; the stored parcel type remains unchanged.
- Added parent cash advance to the Split / Correct Voucher Reference card as selectable text; child input still starts at zero and remains independently editable. No database changes.
- Added a `75 x 100 mm` label preset using the existing portrait shipping-label design, a 600 x 800 px capture canvas, matching TSPL dimensions, and independent per-size settings; existing presets remain unchanged.
- Verified the label change with 23 focused tests and `flutter analyze` (no issues). Physical 75 x 100 mm printer output still needs a real-device test.
- Fixed portrait label overflow observed on-device at 75 x 90 mm with large saved font/spacing settings. The portrait content measures its natural height and scales down to the selected paper canvas when needed; added dense-settings overflow tests for both 75 x 90 and 75 x 100 mm.
- Parcel Detail Split Children section now shows parent, split, and remaining quantities alongside each child's existing status color, quantity, charges, and driver.
- Polished Split Children comparison: wrapping quantity summary, larger color-only status marker with tooltip, quantity/charges on one line, and driver on its own line with an explicit unassigned fallback. No database changes.
- Created `PROJECT_CONTEXT.md` for future Codex threads.
- Created `DATABASE_NOTES.md` for Drift schema and migration guidance.
- Created `RELEASE_CHECKLIST.md` for final MVP release readiness checks.
- Updated release readiness basics: `pubspec.yaml` description now describes TKT Parcel, release builds no longer fall back to debug signing, and README documents Supabase dart-define usage plus the no-service-role-key rule.
- Bumped production release version to `1.0.10+13`.
- Fixed backup restore reliability by deleting SQLite sidecar files (`-wal`, `-shm`, `-journal`) during database replacement and allowing older schema v1 backups to restore so Drift can migrate them.
- Fixed Total Charges UI validation to accept `0` while still rejecting empty, invalid, or negative values.
- Created Supabase project `tkt-transport-system` / `bcfxcbkezjopwlgsaszb` in `ap-southeast-1`.
- Applied Supabase backend schema and verified initial branch/counter prototype.
- Hardened live Supabase table grants for production readiness: removed `anon` table privileges and removed destructive/broad table privileges from `authenticated`, leaving only app-required SELECT/INSERT/UPDATE grants under RLS.
- Added Supabase Auth/RLS backend model with `staff_profiles`, branch-scoped policies, admin access policies, private RLS helper functions, and authenticated parcel counter RPC.
- Changed Supabase tracking ID format to server-generated `CITY-YYMMDD-NNNN`; counters are scoped by `city_code + service_date`.
- Updated local tracking ID helper and local counter preview logic to match `CITY-YYMMDD-NNNN` and city/date scope.
- Changed tracking prefix semantics: `CITY` now means issuing branch/account city code, not selected From Town. Example: Lashio account + Taunggyi From Town prints `LSO-YYMMDD-NNNN`.
- Added Flutter Supabase client initialization, staff login gate, account screen/sign out flow, and branch profile fetch.
- Fixed login/sign-out navigation so successful authentication returns to the root `AuthGate` instead of bypassing staff profile checks by opening Home directly. Added a simple auth splash/loading screen and polished the staff login UI.
- Added Supabase branch contact fields (`branches.address`, `branches.phone_numbers`), allowed staff to update their own branch contact fields, moved voucher header contact editing into Account / Branch Profile, and made voucher header setup prefer branch contact fields.
- Added Supabase `towns` master schema and seed list for 33 active route towns. `ခိုလန်` is normalized to `ခိုလမ်`; town master data is separate from `branches`.
- Updated Android To Town handling to fetch active Supabase towns ordered by `sort_order` and cache them in SharedPreferences for offline fallback. Removed Settings > To Town management entirely.
- Added Account / Branch Profile refresh/status UX: it shows last server load time, supports manual refresh, and save success now means branch contact data was saved and refreshed from the server.
- Hid local voucher header text editing from Settings; local `businessAddress` and `businessPhone` remain fallback/legacy values only. Receipt settings preview and label settings test print now prefer branch contact fields when available.
- Implemented server-first official voucher creation: `Print and Save` calls Supabase `create_parcel_with_counter(...)`, receives the official `tracking_id`, repaints the voucher, saves the synced parcel locally, and then prints.
- Decided that if server parcel creation succeeds but local save/print fails, the server-created parcel remains the source of truth; the operator should refresh Parcel History and reprint the same official tracking ID.
- Implemented server-to-local pull sync for visible Supabase parcels. Home silently refreshes from server, and Parcel List supports pull-to-refresh. Pull sync does not upload old local-only parcels.
- Changed pull sync to incremental mode: first sync fetches all RLS-visible parcels, stores max successful server `updated_at` in SharedPreferences key `parcel_pull_last_synced_at`, and later pulls fetch only rows where `updated_at` is newer than that cursor.
- Changed new-device initial parcel pull to latest-first paging. First sync now fetches only the newest visible Supabase page, tracks `parcel_pull_last_synced_at` for future incremental refreshes, and tracks `parcel_pull_oldest_loaded_at` for Parcel History's Load Older backfill.
- Fixed branch-account switching on one device by scoping the incremental parcel pull cursor per signed-in Supabase user. A Tachileik sync cursor no longer prevents the first Lashio pull from downloading older Lashio parcels.
- Fixed Parcel History search focus loss when a query returns no results. Search supports tracking ID, receiver name, and receiver phone, and the search field stays focused while the result list changes.
- Fixed To Town settings refresh behavior so adding/deleting destination towns refreshes the Parcel Create form town picker.
- Updated Parcel History status indicators: list item status bar now uses `received = red`, `dispatched = amber/yellow`, `arrived = green`, and `claimed = blue`; `cancelled` remains deferred for a later workflow.
- Added Parcel List AppBar status filtering for `All`, `Received`, `Dispatched`, `Arrived`, and `Claimed`. `Cancelled` is intentionally not exposed yet.
- Made saved parcel history/detail/reprint more offline-friendly: staff profile is cached after a successful load for local branch filtering, and voucher reprint falls back to local setup if branch profile refresh is unavailable.
- Printer connection uses the package default `PrinterConnectPage`; custom connect UI was tried and rejected. Keep the default UI unless explicitly requested.
- Updated `pos_printer_kit` dependency to Git branch `codex/fix-printer-connection-hangs` with path `packages/pos_printer_kit`; the package/core layer handles connection retry and disconnect-before-connect behavior.
- Existing app structure includes parcel creation, voucher preview/reprint flows, settings, sync placeholders, and printer/printing feature areas.
- Existing database structure includes parcels, parcel events, and towns with `schemaVersion = 4`.
- Existing commands are documented for Flutter run/build/test and Drift code generation.
- Prepared production release `1.0.10+13` after moving To Town choices to Supabase town master and removing Settings To Town management.
- Added the Supabase gate-branch foundation without deleting or renaming existing branch data: `branches.branch_type` (`main | gate`), `gate_llm` / `LLM` / လွိုင်လင်, and `gate_kgt` / `KGT` / ကျိုင်းတုံ. Seeded current-day zero counters for `LLM` and `KGT`; future daily counters are created automatically by the existing voucher RPC.
- Updated Android staff profile fetch/cache mapping with `branches.branch_type`. Gate accounts now see Drawer entries for Main Ledger and Incoming Parcels. These screens are routed empty states only; gate transaction RPCs and operational UI remain a separate implementation phase.
- Changed Android From Town handling to use active Supabase `branches`, cached in SharedPreferences for offline fallback. The signed-in account branch is auto-selected on form load. Removed Settings > From Town local-default management; To Town continues to use Supabase `towns`.
- Implemented Android gate operations as separate Supabase-backed workflows: `gate_ledger_mains`, `gate_ledger_entries`, `gate_incoming_mains`, and `gate_incoming_entries`, with own-branch RLS and authenticated transactional RPCs. Gate Main Ledger supports driver selection, tracking-ID attach, soft remove, and settle-to-dispatched. Gate Incoming supports driver selection, existing dispatched parcel attach-to-arrived, manual parcel entry, unpaid manual-entry edit, soft remove, claim-note-required pickup, and irreversible gate-user driver-payment locking.
- Fixed gate tracking-ID prompt dialog controller lifecycle. Incoming and Main Ledger prompts now own and dispose their `TextEditingController` inside the dialog widget after route removal, avoiding the Flutter `TextEditingController was used after being disposed` assertion.
- Updated Gate Incoming list scanning UX: list rows now lead with receiver name and receiver phone instead of tracking ID. Tapping any row, including claimed rows, opens details for tracking ID/manual source, destination, payment, charges, cash advance, status, note, and claim note. Remove stays in the action menu and requires confirmation before the backend call.
- Polished Gate Incoming payment display without changing backend values: UI labels show `ငွေတောင်းရန်` for `unpaid` and `ငွေရှင်းပြီး` for `paid`. Entry details now show Receiver Name as an explicit field and hide the internal Entry Type field.
- Fixed Gate Incoming existing-parcel remove semantics: removing an unclaimed existing parcel from an unpaid incoming list soft-removes the entry and rolls the parcel master status back from `arrived` to `dispatched`, allowing the tracking ID to be attached again. Manual parcel removal remains entry-only.
- Added Gate Incoming tracking-ID confirmation flow: a read-only authenticated preview RPC validates the parcel and returns receiver/payment details without changing status. Android shows those details and calls the attach RPC only after the operator presses `Confirm Attach`.
- Gate Incoming tracking-ID lookup and confirm-attach failures now use blocking error dialogs instead of transient snackbars, so operators can read why a parcel was not found or could not be attached.
- Replaced raw Supabase/PostgREST text in Gate Incoming tracking-ID dialogs with operator-friendly Myanmar messages for missing parcels, invalid lifecycle status, claimed parcels, duplicates, paid-list locks, missing lists, and gate-account access errors. Unknown failures show a retry/network-check message.
- Polished the Gate Incoming Manual Parcel dialog: grouped receiver/payment/note sections, added field icons and spacing, made amount inputs responsive on narrow screens, and added visible required/non-negative validation feedback.
- Fixed Manual Parcel dialog runtime assertions introduced during polish: removed `LayoutBuilder` from AlertDialog intrinsic sizing, kept amount inputs in a stable vertical layout, and set the multiline note field to `TextInputType.multiline`.
- Polished the Gate Incoming Driver Payment dialog to match the manual-entry form: added a payment icon and short prompt, spaced inputs, multiline optional note, visible non-negative amount validation, constrained dialog width, and an icon-backed confirm action.
- Improved printer connect preflight UX: before opening the package default `PrinterConnectPage`, the app now shows blocking dialogs for missing/blocked Bluetooth, Nearby devices, or Location permissions and for Bluetooth being turned off. Permission-blocked cases offer an App Settings button; Bluetooth-off cases tell the operator to enable Bluetooth first.
- Added selectable parcel label size in Label Settings: `75 x 50 mm` and `80 x 60 mm`. The selected size is saved locally and now drives label preview ratio, hidden capture pixel size, and TSPL label print width/height for reprint and label test print flows.
- Split parcel label layouts by stock size: `75 x 50 mm` remains compact text-only, while `80 x 60 mm` now uses a text + right-side QR layout with tracking ID under the QR. The 80 x 60 layout keeps address to one line, allows phone to wrap to two lines, and shows Address and Qty as separate rows.
- Tightened the `80 x 60 mm` label preview spacing after real preview review: removed the large visual gap between Address and Qty, added an 80 x 60 widget regression test, and moved label/voucher debug logs behind debug-only assertions where changed.
- Adjusted the `80 x 60 mm` label details so Address and Qty no longer share one row.
- Updated Label Settings padding behavior so Top, Horizontal, and Row Gap all start at `0` for every label size, including `80 x 60 mm`. The settings sliders now match the renderer's effective range so changes visibly affect preview/print output.
- Added additive Supabase `drivers.sql` for Android gate workflows. It creates the shared `public.drivers` table if missing, enables RLS, allows active gate users to read active drivers, allows admin-side insert/update, and grants no delete policy.
- Made `create_parcel_with_counter(...)` idempotent by `client_parcel_id`: retrying the same client parcel returns the existing server parcel without incrementing the counter again.
- Improved voucher print/save recovery UX. If the server creates an official tracking ID but local save/print does not finish, the app tells the operator to refresh Parcel List and reprint that tracking ID; duplicate local tracking retries reuse the existing local parcel when available.
- Removed the source-code fallback Supabase anon key. Future run/build commands must pass `SUPABASE_ANON_KEY` with `--dart-define`.
- Replaced broad `app_private` function execute grants with explicit grants for the app-private helper and gate RPC functions.
- Hardened ZIP backup restore by rejecting absolute or parent-directory image paths before extraction.
- Accepted Progressive Split Voucher / Child Parcel direction. Child tracking IDs use `PARENT-A`, `PARENT-B`, `PARENT-C`; each split call creates one child voucher from remaining parent quantity; parent status is `partially_split` while quantity remains and `split` when fully consumed; child rows copy sender/receiver/from/to, allow editable parcel type and remark, keep parent payment status, and use manual non-negative charges/cash advance. Metadata includes `parent_parcel_id`, `split_index`, `split_count`, `split_created_at`, and `split_created_by`.
- Updated Supabase Split Voucher schema/RPC design in `supabase/schema.sql`: `parcels.status` supports `partially_split` and `split`, split metadata columns are present, and `split_parcel(parent_id, splits)` now accepts exactly one child row per call, auto-assigns the next child suffix, rejects over-splitting beyond parent quantity, and marks the parent `split` only when fully consumed. Android gate ledger/incoming RPCs now explicitly reject both `partially_split` and `split` parent tracking IDs.
- Updated `supabase/split_voucher_test.sql`, a rollback-only Supabase verification script for progressive qty-4 parent -> A=2, B=1, C=1 split, manual charges/cash advances, unique child tracking IDs, over-split rejection, split-parent ledger attach rejection, and child ledger attach success.
- Applied live Supabase SQL for Split Voucher support after creating a data-only JSON backup. `schema.sql`, `drivers.sql`, and `gate_operations.sql` applied successfully; `verify.sql` passed; `split_voucher_test.sql` passed with rollback leaving no `split-test-%` rows behind.
- Re-applied/verified live Supabase progressive split support on 2026-08-14 after local public-schema backups. `schema.sql`, `gate_operations.sql`, `verify.sql`, and rollback-only `split_voucher_test.sql` ran successfully; no `split-test-%` rows remained after rollback.
- Fixed Supabase SQL grant hygiene after the live split apply exposed a cross-app issue: `schema.sql` and `gate_operations.sql` no longer use broad `revoke execute on all functions in schema app_private`, because that can remove Windows app private RPC grants. They now revoke only the TKT Parcel private functions they own before granting the required app access.
- Added Android local model support for server-created split vouchers: `ParcelStatus.split`, `ParcelStatus.partiallySplit`, local Drift schemaVersion `4`, nullable local parcel split columns (`parent_parcel_id`, `split_index`, `split_count`), Supabase pull mapping for those fields, and repository tests for local split metadata persistence.
- Revised Android Parcel Detail/Reprint Split Voucher UI for progressive one-child-at-a-time split. The app fetches server-calculated remaining quantity before opening the dialog, validates child qty against remaining qty, validates non-negative charges/cash advance, asks for confirmation, and sends one child row in `p_splits`.
- Updated Android Split Voucher dialog to show parent and previous child parcel types as a Reference card. The new Child Parcel Type field is intentionally blank and required before review/confirm can proceed.
- Fixed Split Voucher dialog amount entry layout so Qty and Charges are no longer squeezed into one row; each field now gets full dialog width for easier typing on real devices.
- Allowed quantity-1 parent vouchers to use the Split / Correct Voucher flow for corrected charges. When only one quantity remains, the child qty is fixed at `1`, while charges, cash advance, parcel type, and remark remain operator-entered.
- Added Parcel History QR scan-to-open. The QR button beside search opens a camera scanner, extracts normal and split-child tracking IDs, searches the current account/admin-visible local history only, and opens voucher reprint/detail when found.
- Changed Parcel History split display behavior: normal list shows parent/master vouchers only, child tracking search maps back to the parent row, parent detail shows Split Children with color-only status indicators and driver/qty/charges, and child rows open their own reprint/detail screen.
- Polished Parcel History search actions: the search field now shows a compact QR icon only when empty, and changes to a clear X action when text is present.
- Pinned Parcel History search above the scrollable list and replaced the QR glyph with a quieter custom scan-frame icon.
- Bumped production release version to `1.0.14+17` for the Parcel History QR/search polish and split-child display update.
- Updated voucher terms compensation wording from `၁၀` times transport fee to `၅` times transport fee, and bumped production release version to `1.0.15+18`.
- Updated the `75 x 50 mm` label layout to include a right-side tracking-ID QR code while keeping the tracking ID text off the label.
- Bumped app version to `1.0.16+19` after making Split/Correct Voucher reference text selectable.
- Strengthened offline Parcel History UX: saved account-scoped last successful pull completion time, displayed last-sync status and refresh progress below search, and added receiver-phone copy on Parcel Detail/Reprint. No Drift schema change was required.
- Added a third parcel label preset, portrait `75 x 90 mm`, without changing the existing `75 x 50` or `80 x 60` designs. The new shipping-label layout prints business phone plus local voucher date, receiver/phone/To, two-line parcel type, normal Qty, optional two-line Note, QR, and tracking ID; Settings preview/test print and actual reprint use the same data and TSPL dimensions.
- Reworked the `75 x 90 mm` label after real-device review: it now uses the full fixed canvas, protects the Myanmar title from clipping, keeps business phone/date and all row captions readable, limits Note to two lines, and reserves a balanced QR/tracking footer. Replaced the cramped three-way size segmented control with a full-width dropdown. Verified with the bundled Myanmar font at `600 x 720`, seven focused label tests, `flutter analyze`, and a dev debug APK build. No database schema change.
- Fixed non-responsive `75 x 90 mm` font controls. Removed the renderer's second, narrower font clamp and made the settings screen expose the exact safe renderer ranges (`Title 36-58`, `Subtitle 14-21`, `Body 20-31`). Added a widget test proving minimum and maximum selections reach the rendered Text styles; all eight focused label tests pass. No database schema change.
- Added a separate Label Settings `Field Labels` font-size control for Receiver, Phone, To/Address, Parcel Type, Qty, and Note captions across label presets. Body/value text remains independently adjustable; the setting is persisted in SharedPreferences and does not change Drift or Supabase schema.
- Fixed the `75 x 90 mm` Row Gap control. Removed the hidden renderer clamp that collapsed most slider values into a `6-9` range and aligned Settings/renderer to an effective `0-12` range so every step changes preview and print spacing.
- Bumped the production app version to `1.0.17+20` after real-device confirmation of the independent Field Labels font control and corrected `75 x 90 mm` Row Gap behavior.
- Added independent SharedPreferences label profiles for `75 x 50`, `80 x 60`, and `75 x 90`. Changing the size dropdown loads that size's saved font, padding, and row-gap values; legacy shared values remain a non-destructive fallback for profiles that have not been saved yet.
- Increased the adjustable `75 x 90 mm` font maxima for larger tablet/print tuning: Title `72`, Subtitle `28`, Body `38`, and Field Labels `30`. Settings, persistence normalization, and renderer clamps use the same ranges.
- Added local categorized diagnostic logging for printer, Supabase parcel operations, and sync failures. Logs retain the newest 200 JSONL entries, redact key/JWT-shaped secrets, expose user-friendly error messages, and can be filtered, copied, or cleared from Settings -> Diagnostic Logs.
- Verified diagnostics and the existing label-settings changes with 25 focused tests, `flutter analyze`, and `git diff --check`; all passed. No database or schema changes were made.

## Known Issues
- Requested Gradle Groovy files `android/app/build.gradle` and `android/build.gradle` are not present; project appears to use Kotlin DSL Gradle files.
- Manual/background sync for existing pending local parcels is not implemented by design; old local-only parcels should not be blind-synced.
- Current production APK readiness: `1.0.17+20` production APK built successfully after real-device label settings verification. APK manifest reports version name `1.0.17`, version code `20`, and APK Signature Scheme v2 verification passes.
- Authenticated parcel RPC still needs real-device verification from the Flutter print/save flow.
- Bluetooth printer connect should be retested on a real Android device after the `pos_printer_kit` branch update; if it still returns native `connect_failed` / `result status connect: false`, next investigation should stay in package/native connection behavior without replacing the package connect UI.
- `80 x 60 mm` label stock still needs real XP-420B Bluetooth test output verification, including gap alignment and whether calibration is needed.
- Resolved the only active duplicate driver vehicle number on live Supabase. `1N-2101` now keeps `နန်းခမ်းလူ(ပီခေါင်ညီမ)` active and marks `ပီခေါင်` inactive. Added live partial unique index `drivers_active_vehicle_no_unique_idx` so active drivers cannot share the same normalized `vehicle_no`; inactive historical duplicates remain allowed.

## Next Tasks
- Confirm current release goal: local APK, internal testing, Play Store, or continued MVP development.
- Decide whether to create `CODEX_RULES.md` as a separate permanent rules file.
- Fix project metadata such as `pubspec.yaml` description.
- Review release signing behavior before any production APK release.
- For database changes, follow `DATABASE_NOTES.md`: update schemaVersion, add migrations, regenerate Drift code, and run tests.
- Real-device test new parcel print/save against Supabase and confirm server row, local row, printed tracking ID, and counter increments.
- Test two devices printing at the same time and confirm server tracking IDs do not duplicate.
- Test second-device login and confirm pulling down on Parcel List downloads the branch/admin-visible server parcels into local history.
- Test offline Parcel History, parcel detail, and reprint after at least one successful login/profile load and server pull.
- Verify login on a real Android device for admin, Taunggyi, Lashio, and Tachileik accounts.
- Retest login with an Auth user that has no active `staff_profiles` row and confirm it stays on the account setup/no-access view instead of reaching Home.
- Review Windows `TKT Transport Ledger` Beta 1 before depending on it operationally: Inventory and Reports are still placeholder/mock-backed areas, while Home/Main Ledger and Driver are the main Supabase-backed beta workflows.
- Create Supabase Auth users and `staff_profiles` rows for `gate_llm` and `gate_kgt`, then real-device test gate login and `LLM/KGT` voucher creation.
- Real-device test Android gate Main Ledger and Incoming Parcels with `kyaingtong@tkt.com`, including attach guards, settle locks, manual entry, claim note, and driver payment lock.
- Apply progressive split SQL to live Supabase after backup/export, then run `verify.sql` and `split_voucher_test.sql`.
- Real-device test Android Parcel Detail Split Voucher flow with a received parent voucher: create A/B/C child rows progressively, confirm parent becomes `partially_split` then `split`, confirm children appear in Parcel History, and confirm child vouchers can be reprinted.
- Real-device test Parcel History QR scan-to-open, including camera permission, normal voucher IDs, split child IDs opening child detail directly, not-found dialogs, and branch-account visibility.
- Keep driver vehicle number uniqueness active-only. Inactive historical duplicate `vehicle_no` rows may remain for history.

## Decisions
- Receiver autocomplete is limited to branch-visible local parcel history. Name or phone input can suggest existing name/phone pairs; selection fills both fields. No sender autocomplete, Supabase search, or schema change.
- Use Riverpod/provider/repository/service patterns for new work unless architecture changes are explicitly requested.
- Keep Codex changes minimal and task-focused.
- Do not refactor unrelated files.
- Do not inspect the whole project for routine tasks; inspect only relevant files.
- Do not edit generated Drift files manually; use build_runner generation.
- Never delete/drop/remove database objects or data without explicit approval. Do not run destructive SQL such as `DROP TABLE`, `DROP COLUMN`, `TRUNCATE`, broad `DELETE`, or destructive migration steps unless the user specifically approves the exact operation.
- Architecture, database schema, and release process changes require confirmation before broad edits.
- Supabase Auth/RLS model: staff users see their own branch, admins see all branches, one staff account may be used on two devices.
- Supabase public app tables must not grant app roles destructive table privileges such as `DELETE` or `TRUNCATE`; app access should remain minimal and RLS-scoped.
- Branch voucher header contact fields live on Supabase `branches.address` and `branches.phone_numbers`; staff update their own branch profile from Account. Local voucher header address/phone remains fallback/legacy data only.
- Town master data belongs in Supabase `towns`, not `branches`. Branches remain login/account/counter/voucher-header offices; towns are parcel route/destination choices.
- `branches.id` is a stable text integration key. Keep existing `source_tgi`, `source_lso`, and `source_tcl` IDs unchanged. Gate IDs are `gate_llm` and `gate_kgt`; no `parent_branch_id` is required.
- Android To Town choices must come from Supabase `towns` sorted by `sort_order`; do not reintroduce device-local To Town add/delete/read-only management UI in Settings.
- Android From Town choices must come from active Supabase `branches`; do not reintroduce device-local From Town management UI in Settings.
- Android gate operation tables stay separate from Windows ledger tables. Gate users may read active drivers but add/edit drivers only from Windows/Admin.
- Supabase driver setup for Android is additive and non-destructive. `drivers.sql` must not delete driver data and should not grant delete access. Gate users read active drivers only; admin users may insert/update drivers.
- Supabase app-private SQL must use explicit function grants, not `grant execute on all functions in schema app_private`.
- Supabase anon key must be supplied by dart define or local environment and must not be committed in source.
- Login success must return to the root `AuthGate`; do not navigate directly from `LoginScreen` to `HomeScreen`, because staff profile access must be checked first.
- Server-side tracking IDs must be generated by the authenticated `create_parcel_with_counter` RPC to avoid duplicate counters across devices.
- Split child tracking IDs must be generated by the authenticated Supabase `split_parcel(parent_id, splits)` RPC, not locally. Format is `PARENT-A`, `PARENT-B`, etc.
- `create_parcel_with_counter(...)` must remain idempotent by `client_parcel_id` so app retries do not create a second tracking ID or increment the counter twice.
- Tracking ID format is `CITY-YYMMDD-NNNN`; `CITY` is the issuing branch/account city code, not necessarily selected From Town. Do not use account code in new server-generated tracking IDs.
- `parcels.cityCode` / Supabase `parcels.city_code` stores the issuing branch city code for new official parcels. Use `fromTown` for the selected parcel origin town.
- Official voucher printing requires a server-issued tracking ID. The app should repaint the voucher with the server ID before capture/print.
- Split parent vouchers are reference rows once any child exists. Parent status may be `partially_split` or `split`; ledger/incoming workflows must use child tracking IDs.
- New official parcel creation remains online-only. Saved Parcel History, detail, and reprint should use local Drift data and work offline where possible.
- Parcel History QR scan-to-open is local/offline after prior sync and must respect the current signed-in account/admin branch visibility. Do not open another branch's cached local row for non-admin users.
- Parcel History normal list should stay parent/master-only for split vouchers. Child vouchers live under the parent detail Split Children section; child status is shown by color indicator only, not status text.
- If save/print fails after server creation, do not delete the Supabase parcel and do not create a replacement ID. Recover by pulling Parcel History and reprinting the existing official parcel.
- Do not blind-sync old local-only printed parcels. Old printed/local-only parcels remain local history only.
- Server official tracking starts with new parcels created through `create_parcel_with_counter(...)`.
- Pull sync direction is server -> local only. It may insert/update server-created parcels on a device, but it must not upload old local-only history.
- Pull sync cursor is account-scoped and updates only after server rows are parsed and local upserts complete. If fetch/parse/upsert fails, keep the previous account cursor so the next refresh can retry the same server changes.
- Real-time sync is deferred. Prefer manual/silent pull refresh first; add realtime later only if operations need live dispatch/status updates across devices.
- Parcel History status colors are UI-only indicators; do not change database status values just to change colors. Current active filters are search text, date, and status.
- Printer connect page should remain the `pos_printer_kit` default `PrinterConnectPage`; use app permission helper before opening it.
- Printer connection retry/disconnect-before-connect logic belongs in `pos_printer_kit` core/native layer, not in a custom app connect UI.
- Release builds must use a real release keystore. Do not ship a production APK signed with the debug key.
- Never put a Supabase service-role key in Flutter source, dart defines, assets, or release scripts.
