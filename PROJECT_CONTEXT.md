# Project Context

## Android App Updates

The production app checks public `n3k00/tkt-parcel-releases` GitHub Releases
for optional updates. Settings has a manual update screen. The current source
checks once per fresh app launch after reaching Home, without the previous
24-hour limit; returning to Home within the same app session does not repeat
the check. An optional Update Now/Later dialog reuses the checked release for
download. This startup-check change is included from signed `1.0.23+26`.
Latest published release `1.0.24+27` is a version-only release to validate
the startup prompt from `1.0.23+26`. Older versions may need a manual Settings
check; the base `1.0.23+26` APK is retained for the controlled test. The
operator reported that the startup dialog appeared and the update succeeded.
Independent installed-version and post-update data verification remain pending.
Tags follow `vVERSION+BUILD` and the APK asset is named
`tkt-parcel-prod.apk`. The app verifies GitHub's asset SHA-256 and size before
opening Android's installer. Dev/fixture package IDs do not receive updates.
Signed updater-enabled production `1.0.21+24` is installed on the test phone.
The earlier `1.0.22+25` release was published for controlled updater
validation. The operator reported that the in-app update succeeded and
existing data was retained. Independent ADB verification is still pending:
the connected phone reports 1.0.21+24, so the reported updated device has not
been identified. No database change was needed.

## Driver compatibility rollout (2026-12-11)

The Gate Driver model tolerates a missing vehicle number and displays an unassigned placeholder. The Gate assigned-driver picker RPC, admin-only transport writes, and nullable-driver migrations are live. The signed 1.0.20+23 candidate includes the compatible picker, but a production Gate device update/login/picker smoke test remains pending. The local Drift schema is unchanged.

## Project Summary
TKT Parcel is an offline-first Flutter parcel voucher app, currently focused on Android counter operations. It creates parcel vouchers locally, stores parcel data in SQLite, supports voucher preview/reprint flows, and integrates with Bluetooth/thermal printer workflows.

## Tech Stack
- Framework: Flutter / Dart.
- State management: Riverpod (`flutter_riverpod`).
- Local database: Drift over SQLite (`drift`, `sqlite3`, `sqlite3_flutter_libs`).
- Code generation: `drift_dev` with `build_runner`.
- Local settings/storage: `shared_preferences`, `path_provider`.
- Printing/hardware: `pos_printer_kit` from GitHub, Bluetooth permissions via `permission_handler`, image-based printing helpers.
- Media/files: `image_picker`, `file_picker`, `image`, `archive`.
- QR rendering: `qr_flutter`.

## App Structure
- `lib/main.dart`: default entrypoint; bootstraps app config from dart defines.
- `lib/app/`: app shell, provider exports, and route generation.
- `lib/core/`: shared config, constants, services, theme, layout, errors, utilities, and extensions.
- `lib/data/`: local persistence, models, mappers, and repositories.
- `lib/data/local/database/`: Drift database, DAOs, table definitions, and generated database code.
- `lib/features/`: feature modules such as parcel, voucher, printer/printing, settings, sync, arrival, auth, dashboard, and dispatch.
- `windows/runner/`: generated/native Windows runner files.
- `android/`: Android app/build configuration and platform integration.

## State Management Pattern
This app uses Riverpod providers, not GetX. Repositories and services are exposed through providers, UI state is handled through Riverpod notifiers/providers, and feature screens consume state with Flutter/Riverpod widgets. Keep new state changes consistent with the existing provider/repository/service pattern unless architecture changes are explicitly requested.

## Database
The local database is Drift-backed SQLite. The main database file is `lib/data/local/database/app_database.dart`, with table parts for parcels, parcel events, and towns plus DAO parts for database access. Current `schemaVersion` is `4`.

Migration rules are defined in `AppDatabase.migration`: new installs create all tables and seed default towns; upgrades from older versions create towns, parcel sync/dispatch-related columns, and split voucher metadata columns if missing. For any schema change, update `schemaVersion`, add an `onUpgrade` migration, update table definitions, and regenerate Drift code.

Backup restore replaces `tkt_parcel.sqlite` and must remove SQLite sidecar files (`-wal`, `-shm`, `-journal`). Older schema v1 backups may not contain `towns`; restore should allow them so Drift can migrate and seed towns on reopen.

ZIP backup restore validates image entry paths before extraction and rejects
absolute or parent-directory paths. Keep this boundary check when changing
backup formats.

Generated database code lives in `lib/data/local/database/app_database.g.dart`. Regenerate it with:

```powershell
dart run build_runner build --delete-conflicting-outputs
```

## Printer / Hardware Integration
The project uses `pos_printer_kit` for printer integration and includes Bluetooth/storage permissions. Printer-related code is organized under `lib/features/printer`, `lib/features/printing`, and core printer services. Voucher/label printing appears image-based, which helps preserve Myanmar text rendering on thermal printers.

Label Settings supports selectable parcel label stock sizes: `75 x 50 mm`,
`80 x 60 mm`, portrait `75 x 90 mm`, and portrait `75 x 100 mm`. The selected size controls the label preview aspect ratio,
hidden image capture pixel size, and TSPL print command width/height in mm.
The `75 x 50 mm` label uses a compact text plus right-side tracking-ID QR
layout and intentionally does not print the tracking ID as text on the label.
The `80 x 60 mm` label uses a roomier layout with a right-side tracking-ID QR
code, one-line address value, two-line phone value, and separate Address / Qty
rows to keep the label easy to scan.
The `75 x 90 mm` label uses a portrait shipping-label layout with business
title, business phone and local `createdAt` date, receiver name/phone, normal
To and Qty rows, a grapheme-safe 36-character/two-line ellipsized parcel type, an optional two-line Note
section, and a real tracking QR with tracking ID text. When Note is empty its
section is hidden and the QR is allowed more space. `75 x 100 mm` uses the same
portrait design on a taller 600 x 800 px canvas with its own saved settings
profile and 75 x 100 mm print dimensions. Existing shorter label
layouts are unchanged. Both portrait sizes measure content height and scale
down within the paper canvas when large saved font/spacing settings would
otherwise overflow. The renderer uses the full fixed portrait canvas,
reserves a readable footer for the QR, and protects Myanmar title glyphs from
clipping. The four label sizes are selected from a full-width dropdown so the
labels do not wrap on narrow phone screens. The `75 x 90 mm` font sliders use
the same ranges as the renderer (`Title 36-72`, `Subtitle 14-28`,
`Body 20-38`, and `Field Labels 16-30`), so every slider step affects preview and print instead of being
silently overridden by a second clamp.
Label Settings also exposes a separate `Field Labels` font control for captions
such as Receiver, Phone, To, Parcel Type, Qty, and Note. Body/value text remains
independently adjustable, and the setting is stored in SharedPreferences only.
For `75 x 90 mm`, Row Gap uses the same effective `0-12` range in Settings and
the renderer, so every slider value changes both preview and printed spacing.
Each label size stores its own title, subtitle, body, field-label, padding, and
row-gap profile in SharedPreferences. Switching between `75 x 50`, `80 x 60`,
`75 x 90`, and `75 x 100` reloads that size's saved profile. Legacy shared label values are
retained as fallback when a size has not yet been saved, so upgrades do not
discard existing operator settings.
Because label sliders are shared across stock sizes, the `80 x 60 mm` render
path clamps extreme saved font/spacing values and scales down only if needed to
avoid print-preview overflow. Label Top, Horizontal, and Row Gap controls start
at `0` for every label size, including `80 x 60 mm`; the settings screen uses
the same effective range as the renderer so slider changes are visible in
preview and print.

Printer connect currently uses the package default `PrinterConnectPage`. Open it through `openPrinterConnectPage(...)` so Android Bluetooth/Nearby devices permissions are checked first. Avoid replacing the package UI unless explicitly requested. The app pins `pos_printer_kit` to upstream root-package commit `d984b825b6337738b687c645a9b3485cfce81877`, rather than floating on `main`. Real-printer scan/connect and receipt/label output still require device verification after this update.
Printer Settings has a device-local Voucher Print Speed preset: Stable `180 bytes / 12 ms` (default), Balanced `512 / 6`, or Fast `1024 / 4`. First voucher print, voucher reprint, and retry use the selected config. TSPL sticker labels are unaffected. Fast must be validated on the actual printer for complete, repeated output before use in production.

Official voucher printing is server-first for new parcels: the app must call Supabase `create_parcel_with_counter(...)`, receive the official `tracking_id`, repaint the voucher with that ID, save locally, and only then print. Preview/local draft IDs are not authoritative.

Create Parcel form state is account-scoped. Home remount/profile refresh must
not clear a draft in progress. Reset after the voucher save/print completion
flow (including server-created recovery cases), and invalidate the draft when
signing out or changing accounts. In-progress drafts are not persisted across
app process termination.

If Supabase parcel creation succeeds but local save or physical print fails, do not delete the server parcel or reuse the tracking ID. The recovery workflow is to refresh/pull Parcel History, find the server-created official parcel, and reprint that same tracking ID.

Split Voucher behavior: if one voucher's parcel quantity must be split
across multiple drivers, do not create unrelated replacement vouchers. The
accepted design is progressive split: each server `split_parcel(parent_id,
splits)` call creates one child voucher from the parent remaining quantity.
Example parent quantity 4 may become `PARENT-A` qty 2, later `PARENT-B` qty 1,
and later `PARENT-C` qty 1. Child tracking IDs use `PARENT-A`, `PARENT-B`, etc.
Example: `TGI-260814-0001-A`.

The parent row remains a reference/master row. When child total quantity is less
than parent quantity, parent status is `partially_split`; when child total
quantity equals parent quantity, parent status is `split`. Once any child exists,
the parent tracking ID must not be attached to ledger/incoming workflows; if the
remaining quantity is going on a vehicle, create another child voucher and use
that child tracking ID. Child vouchers are physical vouchers and follow the
normal parcel lifecycle. Child rows copy sender, receiver, from town, and to
town from the parent; child `parcel_type` and `remark` are editable, child
quantity is operator-entered but total child quantity cannot exceed parent
quantity, child charges and cash advance are manual non-negative values, and
child payment status stays the same as the parent. Split metadata columns are
`parent_parcel_id`, `split_index`, `split_count`, `split_created_at`, and
`split_created_by`. This is server-side only, not local-only. Current SQL also
rejects split parent tracking IDs in Android gate ledger/incoming flows; use
child voucher tracking IDs instead.

Android local model support is partially in place for server-created split
vouchers. Local Drift `Parcels` has nullable `parent_parcel_id`,
`split_index`, and `split_count` columns, `ParcelStatus.split` is supported,
and Supabase pull sync maps those three fields into local history. Android must
call the server `split_parcel(...)` RPC for actual split creation; do not
generate child tracking IDs locally. Android supports `partially_split` status
and Parcel Detail/Reprint Split Voucher UI creates one child voucher at a time
from server-calculated remaining quantity. The dialog validates child quantity
against remaining quantity, rejects negative charges/cash advance, and asks for
confirmation before sending a one-row `p_splits` array to the RPC. The split
dialog shows parent and previous child parcel types in a Reference card; the new
child Parcel Type input stays blank and is required so operators consciously
enter the child parcel type. The Reference card offers suggestion chips from
unused parent parcel type segments split after each case-insensitive `kg`
boundary, retaining any trailing text. Segments used by previous children or
selected in the current dialog are hidden. A weight-only segment beginning
with a number inherits the preceding named-item prefix; a later named segment
updates that prefix. Only the suggestion text changes, not stored parcel data.
Selecting chips appends to the
editable child Parcel Type value. If a selected segment is deleted or changed
in the input, its chip reappears; the original reference and stored parent
data remain unchanged. Parent vouchers with quantity `1` may also use this
flow as a correction voucher when the original charges were left as `0` or need
to be re-stated. In that case the child quantity is fixed at `1`, the operator
enters the corrected charges/cash advance/parcel type, and ledger/incoming
workflows must use the child tracking ID.

Server-to-local parcel pull sync is incremental after the first successful pull.
For a new signed-in account/device, the first pull intentionally fetches the
latest server parcels first instead of waiting for all historical rows. It loads
the newest page from Supabase, stores the max successful server `updated_at` in
an account-scoped SharedPreferences cursor key derived from
`parcel_pull_last_synced_at`, and stores a separate account-scoped
`parcel_pull_oldest_loaded_at` cursor for history backfill. Later refreshes for
that account fetch `updated_at > last cursor` only. Parcel History can load
older pages from the server with the oldest-created cursor. Never share sync
cursors across branch accounts on the same device.

Parcel History supports local filtering by tracking ID, receiver name, and receiver phone. Keep the search field mounted across empty/non-empty result states so typing a query that returns no rows does not drop keyboard focus.

Create Parcel offers receiver suggestions from the signed-in branch's local Drift parcel cache. Typing at least three characters in Receiver Name or three digits in Receiver Phone runs a debounced, branch-scoped, read-only SQLite query with `LIMIT 5`; opening the form no longer watches/loads the full parcel history for suggestions. Repeated identical pairs are collapsed, but matching names with different phone numbers stay separate. Selecting a suggestion fills both receiver fields; neither field is changed automatically while typing. This is local/offline and does not query Supabase or change the database schema.
Receiver text controllers clear when the signed-in account changes, and pending suggestion results from a previous account are ignored. Phone lookup normalizes common punctuation (`+`, `/`, `.`, spaces, hyphens, parentheses) in stored numbers before matching typed digits.

Parcel History also supports QR search/open. The QR scanner lives beside the
search field, reads voucher QR codes with the camera, extracts tracking IDs such
as `TGI-260814-0001` or `TGI-260814-0001-A`, searches only the current
account/admin-visible local history, and opens the voucher reprint/detail screen
when found. It does not query Supabase or bypass branch visibility. The search
field suffix shows one compact action at a time: QR scan when the query is
empty, or clear search when text is present. Parcel List keeps the search card
pinned at the top while only the parcel rows scroll, and the QR action uses a
quiet scan-frame icon instead of the heavier QR-code glyph.

Parcel History shows parent/master vouchers only. Split child vouchers are hidden
from the normal list to keep history readable. Typing a child tracking ID still
maps back to the parent row, while QR scanning a child tracking ID opens that
child voucher detail/reprint directly. Parent voucher detail shows a Split
Children section with parent/split/remaining quantity summary. Each child row
shows a color-only status marker, quantity, charges, and driver (or an
unassigned fallback); child rows tap through to their own reprint/detail screen.

Parcel History, parcel detail, and reprint are offline-capable for parcels already saved in the local Drift database. Creating a new official parcel remains online-only because it must call Supabase for the official tracking ID. If profile/server refresh fails while offline, the app may use the last cached staff profile to keep local branch filtering available.

Parcel History shows account-scoped last successful pull time below search and
shows visible progress while pull-to-refresh is running. The completed time is
stored in SharedPreferences separately from the server update cursor. Parcel
Detail/Reprint also provides a one-tap action to copy the receiver phone number.

Parcel form Total Charges UI accepts `0` as valid. Empty, invalid, or negative values are rejected; database and Supabase constraints allow non-negative total charges.

Voucher header branch contact information is server-owned: `branches.address` and `branches.phone_numbers` are the source of truth for voucher address/phone where available. Staff users edit these fields from Account / Branch Profile. Voucher preview/reprint, receipt settings preview, and label test preview/print prefer branch contact fields and fall back to local setup values only when branch fields are empty.

Account / Branch Profile shows when branch contact data was last loaded from the server. Staff can manually refresh branch profile data, and saving branch address/phone now refreshes the server profile before showing success.

Supabase `branches` is the source of truth for parcel From Town choices because
these are voucher-issuing offices/gates. Android pulls active branches and
caches them in SharedPreferences for offline fallback. The signed-in account's
branch town is auto-selected when the form opens, but users may choose another
active branch when needed.

Supabase `towns` is the central master for parcel To Town choices. It is
separate from `branches`; branches are login/account/counter/voucher-header
offices, while towns are route/destination master data. Android pulls active
destination towns ordered by `sort_order` and caches them in SharedPreferences
for offline fallback. Settings does not expose local From Town or To Town
management; Android users should not manage these values locally.

Tracking ID prefix is the issuing branch/account city code, not necessarily the selected `fromTown`. Example: a Lashio branch account printing a parcel with `fromTown = Taunggyi` should receive an `LSO-YYMMDD-NNNN` tracking ID.

Supabase `branches.id` is a stable text key used by related software and foreign
keys. Do not replace or rename existing IDs such as `source_tgi`, `source_lso`,
and `source_tcl`. `branches.branch_type` distinguishes `main` and `gate`.
Current gate branches are `gate_llm` / `LLM` / လွိုင်လင် and
`gate_kgt` / `KGT` / ကျိုင်းတုံ. Gate accounts can create vouchers using their
issuing branch city-code prefix. Android shows gate-only Drawer entries for
Main Ledger and Incoming Parcels.

Android gate operations are server-backed and intentionally separate from the
Windows ledger tables. Gate Main Ledger uses `gate_ledger_mains` and
`gate_ledger_entries`; it accepts existing tracking IDs only and settle marks
parcels as dispatched. Gate Incoming uses `gate_incoming_mains` and
`gate_incoming_entries`; it supports dispatched parcel tracking IDs and manual
roadside entries, claim-note-required pickup, manual-entry payment updates at
claim time, editable unpaid manual entries, and an irreversible gate-user
driver payment lock from unpaid to paid. Gate mutations use authenticated RPC wrappers from
`supabase/gate_operations.sql`.

Run Supabase SQL in this order for Android backend setup: `schema.sql`,
`drivers.sql`, then `gate_operations.sql`. `drivers.sql` is additive and
creates/enables RLS for the shared `public.drivers` master used by gate screens.
Android gate users can read active drivers; driver add/edit remains admin-side.

`create_parcel_with_counter(...)` is idempotent by `client_parcel_id`: if a
server parcel was already created for the same client parcel ID, the RPC returns
that existing row without incrementing the counter again. This protects retry
flows after local save/print failures.

Supabase app config must not hardcode the anon key. Pass `SUPABASE_ANON_KEY`
with `--dart-define` for run/build commands. App-private function access uses
explicit grants only; do not reintroduce `grant execute on all functions in
schema app_private` without a deliberate security review.

## Current Known Issues
- Requested Gradle paths `android/app/build.gradle` and `android/build.gradle` do not exist; this project appears to use Kotlin DSL Gradle files instead.
- Real-device release verification is still required before production: staff login, branch visibility, two-device tracking ID uniqueness, printer connection/printing, and Parcel History reprint recovery.

## Diagnostics
Printer, Supabase parcel operations, and server-to-local sync failures are
recorded in a rolling local JSONL diagnostic log under the app support
directory. The log retains the latest 200 entries, separates printer,
Supabase, and sync categories, and redacts Supabase key/JWT-shaped values.
Settings -> Diagnostic Logs allows operators/support staff to filter, copy, or
clear the local records. User-facing errors use operator-friendly messages;
technical exception details remain in the diagnostic screen for support.

## Coding Rules for Codex
- Do not refactor unrelated files.
- Make minimal, task-focused changes.
- Ask before changing architecture.
- For database schema changes, update `schemaVersion` and migrations.
- Never delete/drop/remove database objects or data without explicit approval. Do not use destructive SQL such as `DROP TABLE`, `DROP COLUMN`, `TRUNCATE`, broad `DELETE`, or destructive migration steps unless the user specifically approves the exact operation.
- For generated files, run `dart run build_runner build --delete-conflicting-outputs` after changing Drift tables/database definitions.
- Inspect only relevant files for each task; do not load the whole project at once.
- Prefer existing Riverpod/provider/repository/service patterns.
- Do not edit generated files manually unless there is a specific reason and the generator cannot be used.
- Do not blind-sync old local-only parcels to Supabase. Old printed/local-only parcels remain local history unless a separate legacy import plan is explicitly approved.
- New official parcels must be created through Supabase `create_parcel_with_counter(...)`; do not generate official tracking IDs on-device.
- Split voucher child parcels must be generated by server RPC only. Do not create split child tracking IDs locally.
- Never add a Supabase service-role key to Flutter source, dart defines, assets, or release scripts. The app may use the public anon key only.
- Do not hardcode the Supabase anon key in source. Use `--dart-define=SUPABASE_ANON_KEY=...` for run/build.
- Supabase public app tables should have RLS enabled, no `anon` table privileges, and only minimal `authenticated` table privileges. Do not grant `DELETE` or `TRUNCATE` to app roles.
- If local save/print fails after server parcel creation, keep the server parcel and recover by pull-refreshing Parcel History and reprinting; do not delete the server row or create a replacement tracking ID.
- Treat `parcels.cityCode` / Supabase `parcels.city_code` as the issuing branch city code for new official parcels. Do not infer parcel origin from the tracking prefix; use `fromTown` for the selected origin town.
- Keep printer connection UX on the package default connect page unless the user approves a custom UI.
- Keep branch and town concepts separate: do not store non-branch destination towns in `branches`.
- Use active Supabase `branches` for From Town choices and active Supabase `towns` for To Town choices. Keep both caches as offline fallbacks.
- Treat `branches.id` as an integration-stable text key. Never rename existing branch IDs without an explicit cross-software migration plan.
- Keep Android gate operation tables separate from Windows ledger/incoming tables unless an explicit cross-app migration is approved.

## Useful Commands
Run dev flavor:

```powershell
flutter run --flavor dev -t lib/main_dev.dart
```

Run prod flavor:

```powershell
flutter run --flavor prod -t lib/main_prod.dart
```

Default run:

```powershell
flutter run
```

Build dev APK:

```powershell
flutter build apk --debug --flavor dev -t lib/main_dev.dart
```

Build prod APK:

```powershell
flutter build apk --release --flavor prod -t lib/main_prod.dart
```

Analyze and test:

```powershell
flutter analyze
flutter test
```

Regenerate Drift/build_runner outputs:

```powershell
dart run build_runner build --delete-conflicting-outputs
```

## Next Recommended Documentation Files
- `RELEASE_CHECKLIST.md`: MVP release readiness checklist for auth, Supabase, two-device tracking, branch visibility, printer, build, and go/no-go checks.
- `DATABASE_NOTES.md`: Drift schemaVersion/migrations durable notes.
- `TASK_LOG.md`: ongoing feature/task decisions across Codex threads.
- `CODEX_RULES.md`: optional; current Codex rules are already captured here, but a dedicated file may help if rules grow.
