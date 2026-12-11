# Database

Gate selection requires the read-only `list_gate_assigned_drivers` RPC.
The Windows Ledger migration `20261210102609_gate_assigned_driver_picker.sql` is live.
SQL role-context verification passed; perform a Gate device smoke test before
wider distribution.

## Live server compatibility (2026-12-11)

The Windows Ledger migrations `20261211014542_admin_only_driver_vehicle_writes.sql` and `20261211014616_allow_unassigned_drivers.sql` are live. `drivers.vehicle_no` now accepts NULL for active unassigned drivers; the Gate client decoder and assigned-driver picker are compatible. No local Drift schema change was needed. The signed 1.0.20+23 candidate is not yet verified on a production Gate device.

## Local Drift database

The local SQLite database is defined in `lib/data/local/database/app_database.dart`. Current `schemaVersion` is `4` and the principal tables are parcels, parcel events, and towns, accessed through their DAOs.

For a schema change:

1. Back up or confirm a tested rollback path.
2. Change the table definition and increment `schemaVersion`.
3. Add a data-preserving `onUpgrade` migration for every supported old version.
4. Regenerate Drift code with `dart run build_runner build --delete-conflicting-outputs`.
5. Test both a clean database and an upgrade containing existing data.

Never delete the database file, reset all data, drop tables/columns, or use a destructive migration without the user's explicit approval.

## Supabase

Supabase is the server source of truth for staff access, branches, towns, official parcels, counters, split vouchers, drivers, and gate operations. Apply repository SQL in its documented order and verify backups before live migrations. Public tables must keep RLS enabled with minimal role grants; app roles must not receive destructive privileges.

Official tracking IDs come from authenticated RPCs such as `create_parcel_with_counter(...)` and `split_parcel(...)`. The public anon key is runtime configuration only. A service-role key must never be included in the Flutter app, source control, assets, logs, or build commands stored in the repository.

This label-layout change does not alter either the Drift schema or Supabase schema.
