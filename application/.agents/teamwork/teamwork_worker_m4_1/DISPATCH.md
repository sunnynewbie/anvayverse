## 2026-11-07T08:53:56Z
You are teamwork_worker_m4_1.
Your working directory is: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\teamwork_worker_m4_1\
You MUST read ORIGINAL_REQUEST.md first at: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\ORIGINAL_REQUEST.md

Context & Reference Documents:
- PROJECT.md: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\PROJECT.md
- Worker Bulk Handoff: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\teamwork_worker_bulk_1\handoff.md
- Atlas Sync Script: `application/scratch/sync_atlas_works_direct.py`

MANDATORY INTEGRITY WARNING:
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A teamwork_auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.

Objective:
Execute Milestone 4 — MongoDB Atlas Synchronization and Repository Mirroring:
1. Mirror Master Registries and Packs:
   - Use PowerShell `Copy-Item` via `run_command` to copy:
     - `application/data/csv/works.csv` -> `scrapper/data/csv/works.csv`
     - `application/data/csv/rightsRegister.csv` -> `scrapper/data/csv/rightsRegister.csv`
     - `application/data/exports/packs/*.json` -> `scrapper/data/exports/packs/`
   - Verify that `scrapper/data/csv/works.csv` has 100 rows (99 works) and `rightsRegister.csv` has 100 rows (99 records).

2. Execute MongoDB Atlas Synchronization:
   - Run `python application/scratch/sync_atlas_works_direct.py` (Set `BypassSandbox: true` on your `run_command` tool call so it has network permissions to connect to MongoDB Atlas cluster).
   - Ensure all 99 works are upserted into MongoDB Atlas `works` collection and migrated to `works_v2` collection in `bhaktivani` database.
   - Verify that there are zero duplicates in `works` and `works_v2`.

3. Live API & System Verification:
   - Run `node scripts/verify_v2_api.js` from root `C:\Users\sunny\bhajan_scapper` to verify live V2 API endpoints with on-demand transliteration.
   - Run `python scrapper/scripts/audit_localization.py` -> verify 0 errors across 99 works.
   - Run `python scrapper/scripts/check_deity_records.py` -> verify 34 deities covered with 0 zero-record deities.
   - Run `python tests/e2e/run_tests.py` -> verify 70 / 70 E2E tests pass cleanly.

4. Deliverables:
   - Record all outputs, row counts, and command logs in `handoff.md`.
   - Send completion message to caller.
