# Release Checklist

## Current Candidate (1.0.24+27) - startup-dialog validation

- Version-only signed `v1.0.24+27` published as latest; local APK:
  `build/app/outputs/flutter-apk/tkt-parcel-prod.apk`. Package, versionCode 27,
  versionName 1.0.24, installer permission, signature continuity, public asset
  size and SHA-256 verified. All 89 tests passed again.
- Start from `1.0.23+26` (retained signed base APK), fully close and reopen the
  app, reach Home online, verify the automatic prompt, Later, Update Now and
  retained data after installation. Manual check remains available.
- Operator reported the startup dialog appeared and the update succeeded.
  Independent installed-version check and post-update data retention for this
  update remain pending; connected ADB device still reports 1.0.21+24.
  No database or behavior change.

## Candidate (1.0.23+26) - startup-check release

- Signed `v1.0.23+26` was published. Retained base APK:
  `build/app/outputs/flutter-apk/tkt-parcel-1.0.23+26-prod.apk`. Package, versionCode 26,
  versionName 1.0.23, installer permission, signature continuity, public asset
  size and SHA-256 verified. Analyzer and all 89 tests passed.

- Verify two fresh launches on the same day detect a newer release, Later
  preserves normal use, Home navigation does not repeat the prompt, and
  Update Now starts the checked APK download. Settings manual check must
  still work. Offline launch must remain usable.
- On-device startup dialog verification remains pending; install 1.0.23 first
  and test against a later newer release. No database changes.

## Candidate (1.0.22+25) - controlled updater validation

- Published signed `v1.0.22+25` to the Android release channel for testing.
- Retained APK: `build/app/outputs/flutter-apk/tkt-parcel-1.0.22+25-prod.apk`. Production
  package, versionCode 25, versionName 1.0.22, signature continuity and update
  permission verified. All 84 tests passed; no business logic/schema changes.
- Public GitHub latest-release metadata, exact asset size and SHA-256 verified.
- Operator reported successful in-app update and data retention. Independent
  ADB confirmation remains pending because the connected device still reports
  1.0.21+24. Verify the updated device and login/printing smoke checks before
  wider rollout.

## Candidate (1.0.21+24) - updater base

- Retained signed base APK: `build/app/outputs/flutter-apk/tkt-parcel-1.0.21+24-prod.apk`.
- Package `com.theinkhathu.parcel`, versionCode 24, versionName 1.0.21,
  install permission, v2 signature, and prior signing certificate verified.
- Analyzer passed; all 84 Flutter tests passed.
- First install must be an in-place manual upgrade on an existing production
  device. Check retained parcels/settings, login, printer operations, and
  Settings > App Update. Then test a newer signed release via the updater.
- No GitHub Release has been published; do not distribute broadly until the
  device upgrade and updater workflow pass. No database changes.

## Candidate (1.0.20+23) - Gate device smoke test pending

- Signed APK includes nullable driver reads and the active-assignment picker.
- For updater-enabled releases, publish only after an in-place install test:
  use a `vVERSION+BUILD` tag and `tkt-parcel-prod.apk` asset in the separate
  Android release repo. Confirm Settings update check, APK verification,
  Android install confirmation, and retained local parcels/settings.
- Package, version and certificate continuity verified; device upgrade was
  not run. Targeted widget tests and analyzer passed.
- `list_gate_assigned_drivers` is live and passed the Gate database-context
  check. Test login and the picker on a Gate device before wider distribution.

## Current Candidate (1.0.19+22)
- Signed production APK built at `build/app/outputs/flutter-apk/app-prod-release.apk`; package ID, versionCode/versionName, and APK signature verified. Signing certificate matches the prior release candidate.
- Full analyzer and 79 tests passed before the version bump; operator reported Fast XP-P323B terms voucher and three repeat reprints completed faster without a stall.
- Still required before distribution: install over an existing production app, confirm retained parcels/settings, then spot-check login and printing. No device was connected during this release build. Dev and prod keep separate local print-speed settings; select Fast in prod explicitly.

## MVP Scope
- Android counter app for staff parcel voucher creation.
- Staff login through Supabase Auth and active `staff_profiles`.
- Official tracking ID comes only from Supabase `create_parcel_with_counter(...)`.
- Voucher print flow repaints with the server tracking ID before printing.
- Parcel History supports server-to-local pull refresh and local search.
- Branch contact address/phone is managed from Account / Branch Profile.

## Pre-Release Code Checks
- Run `flutter analyze`.
- Run `flutter test`.
- Confirm `pubspec.yaml` description/version/build number are release-ready.
- Confirm release signing uses a real release keystore and does not fall back to debug signing.
- Confirm app flavor and Supabase dart defines point to the correct project.
- Confirm no debug-only credentials or service-role keys are included in the app.

## Supabase Checks
- Confirm project: `tkt-transport-system` / `bcfxcbkezjopwlgsaszb`.
- Confirm required branches exist with correct `city_code`, town name, address, and phone numbers.
- Confirm staff Auth users exist and each active staff user has a matching `staff_profiles` row.
- Confirm branch staff can only see/create their own branch parcels.
- Confirm admin can see all branch parcels.
- Confirm `create_parcel_with_counter(...)` returns `CITY-YYMMDD-NNNN`.
- Confirm counters are scoped by `city_code + service_date`.
- Confirm `anon` has no table privileges on app backend tables.
- Confirm `authenticated` does not have destructive table privileges such as `DELETE` or `TRUNCATE`.
- Confirm `app_private` does not use `grant execute on all functions`; only explicit function grants are allowed.
- Confirm no destructive SQL is used during release checks.

## Device Login Checks
- Login as Taunggyi staff and confirm Home opens.
- Login as Lashio staff and confirm Home opens.
- Login as Tachileik staff and confirm Home opens.
- Login as admin and confirm account access is valid.
- Login with a user that has no active `staff_profiles` row and confirm Home is blocked.
- Sign out and login as a different branch on the same device; confirm cached parcels from the previous branch are not shown.

## Parcel Creation Checks
- Create and print a parcel from each branch account.
- Confirm the printed voucher tracking ID matches the Supabase row tracking ID.
- Confirm tracking prefix uses issuing branch city code, not selected `fromTown`.
- Confirm two devices using the same account can print without duplicate tracking IDs.
- Confirm server-created parcel is saved locally after successful print/save flow.
- If physical print fails after server creation, confirm Parcel History refresh can find the official parcel for reprint.

## Parcel History Checks
- Pull down on Parcel History and confirm server parcels sync into local history.
- Confirm incremental pull sync fetches new server rows after first sync.
- Search by tracking ID.
- Search by receiver name.
- Search by receiver phone, including partial last digits.
- Confirm search field keeps focus when no rows match.
- Confirm branch staff only sees their own branch parcels.
- Confirm admin sees all visible branch parcels.

## Branch Profile Checks
- Open Account / Branch Profile and confirm address/phone load from server.
- Confirm `Last loaded from server` status is shown.
- Refresh branch profile and confirm success message.
- Save branch address/phone and confirm `Branch profile saved and refreshed`.
- Print a voucher and confirm header uses branch address/phone.

## Printer Checks
- Confirm Android Bluetooth/Nearby permissions are granted.
- Open printer connect page through the package default connect page.
- Scan and connect to the target printer.
- Print a test label/settings sample if needed.
- Print a real voucher and confirm Myanmar text, QR, tracking ID, and layout are readable.
- If connect fails, retest at the package/core layer; do not replace the default connect UI without approval.

## Build Checks
Run dev APK for internal testing:

```powershell
flutter build apk --debug --flavor dev -t lib/main_dev.dart
```

Run prod APK when release config is confirmed:

```powershell
flutter build apk --release --flavor prod -t lib/main_prod.dart --dart-define=SUPABASE_URL=https://bcfxcbkezjopwlgsaszb.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PROD_ANON_KEY
```

## Go / No-Go
Release is blocked if any of these fail:

- Authenticated staff cannot login.
- Staff can see another branch's parcels.
- Official tracking IDs duplicate across devices.
- Printed voucher tracking ID differs from the Supabase tracking ID.
- Parcel History cannot recover/reprint a server-created parcel after print failure.
- Printer cannot reliably connect on the target Android device.
- Release APK uses wrong Supabase project or wrong signing configuration.
