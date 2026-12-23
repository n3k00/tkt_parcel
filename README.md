# TKT Parcel

## Optional Android Updates

Android production releases use the separate public
[`n3k00/tkt-parcel-releases`](https://github.com/n3k00/tkt-parcel-releases)
repository. Settings > App Update checks manually. On a fresh app launch,
Home checks once and offers Update Now/Later when a newer release is available;
choosing Update Now opens the download flow. No persisted 24-hour limit.
For each verified release, use tag `vVERSION+BUILD` (for example,
`v1.0.21+24`) and upload the signed prod APK as `tkt-parcel-prod.apk`.
GitHub's asset SHA-256 digest and size are checked before the Android installer
opens. The user must confirm installation. Dev/fixture builds never update.

The first updater-enabled APK must be installed manually. Test an update over
an existing production install and verify local data/settings before wider
distribution. Do not upload a signing key, secret, backup, or untested APK.

Gate dispatch selection uses active assigned vehicles only. The picker
uses the live server RPC listed in `DATABASE.md`.

Driver compatibility rollout: Gate Driver reads can display a Driver with no assigned vehicle. The Gate picker and nullable-driver server migrations are live. A signed 1.0.20+23 candidate exists, but Gate device update/login/picker validation is pending before wider distribution.

Offline-first Flutter parcel voucher app for Android.

## Run

Use the flavor-specific entrypoint when running the app.

### Dev

```powershell
flutter run --flavor dev -t lib/main_dev.dart
```

### Prod

```powershell
flutter run --flavor prod -t lib/main_prod.dart
```

### Default

```powershell
flutter run
```

`flutter run` uses [main.dart](C:\projects\Thein Kha Thu Transport System\TKT Parcel\lib\main.dart), which defaults to `prod` unless `APP_ENV` is passed with `--dart-define`. Supabase auth/sync requires `SUPABASE_ANON_KEY` to be passed with `--dart-define`.

## Build

### Dev APK

```powershell
flutter build apk --debug --flavor dev -t lib/main_dev.dart
```

### Prod APK

```powershell
flutter build apk --release --flavor prod -t lib/main_prod.dart
```

## Release Signing

1. Create a release keystore:

```powershell
keytool -genkeypair -v -keystore keystores\\tkt-parcel-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias tktparcel
```

2. Copy [key.properties.example](/C:/projects/Thein%20Kha%20Thu%20Transport%20System/TKT%20Parcel/android/key.properties.example) to `android/key.properties`

3. Fill in the real signing values:

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=tktparcel
storeFile=../../keystores/tkt-parcel-release.jks
```

4. Keep `android/key.properties` and the keystore file private. Both are gitignored.

5. Build the signed prod APK:

```powershell
flutter build apk --release --flavor prod -t lib/main_prod.dart
```

Release builds fail if `android/key.properties` is missing, incomplete, or points to a missing keystore. Do not ship a production APK signed with the debug key.

## Supabase Configuration

The app reads Supabase config from dart defines. The project URL may default to this repository's production project, but the anon key has no source-code fallback and must be passed at run/build time.

```powershell
flutter build apk --release --flavor prod -t lib/main_prod.dart --dart-define=SUPABASE_URL=https://bcfxcbkezjopwlgsaszb.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PROD_ANON_KEY
```

Only the public anon key belongs in the app. Never add a Supabase service-role key to Flutter source, dart defines, assets, or release scripts.

For Android gate workflows, apply Supabase SQL in order: `schema.sql`,
`drivers.sql`, then `gate_operations.sql`.

## Notes

- `dev` app name: `TKT Parcel Dev`
- `prod` app name: `TKT Parcel`
- Android dev flavor uses application id suffix `.dev`
- After major widget/config changes, prefer `Hot Restart` over `Hot Reload`
- Database safety rule: never delete/drop/remove database objects or data without explicit approval. Avoid destructive SQL such as `DROP TABLE`, `DROP COLUMN`, `TRUNCATE`, or broad `DELETE`.
- Official tracking IDs are server-generated only. New parcel print/save must call Supabase `create_parcel_with_counter(...)`, repaint the voucher with the returned tracking ID, save locally, then print.
- If Supabase parcel creation succeeds but local save or print fails, keep the server parcel. Refresh Parcel History and reprint the existing official tracking ID instead of deleting or recreating it.
- Tracking ID prefix is the issuing branch/account city code, not the selected From Town. Example: Lashio account printing Taunggyi From Town uses `LSO-YYMMDD-NNNN`.
- Do not blind-sync old local-only printed parcels. Old local-only parcels remain local history unless a separate legacy import plan is approved.
- Printer connection uses the default `pos_printer_kit` connect page. Open it through the app permission helper; do not replace the connect UI without explicit approval.
- Label Settings supports `75 x 50 mm`, `80 x 60 mm`, and portrait `75 x 90 mm` label stock. The selected size controls label preview, captured image size, and TSPL print width/height.
- `75 x 50 mm` and `80 x 60 mm` labels use compact layouts with a right-side tracking-ID QR; the 75 x 50 layout omits tracking ID text.
- `75 x 90 mm` labels use a portrait shipping layout with date, receiver details, parcel type, optional note, QR, and tracking ID. The settings screen uses a full-width size dropdown so all three choices remain readable on phones.
- `pos_printer_kit` is pinned to upstream Git commit `d984b825b6337738b687c645a9b3485cfce81877` at the repository root. Do not float this dependency on `main`; test Bluetooth scan/connect plus receipt and label printing on real printers before a production release.

## Verification

```powershell
flutter analyze
flutter test
```
