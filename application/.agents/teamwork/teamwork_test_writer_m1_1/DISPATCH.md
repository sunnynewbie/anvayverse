## 2026-11-07T08:07:11Z
You are teamwork_test_writer_m1_1.
Your working directory is: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\teamwork_test_writer_m1_1\
You MUST read ORIGINAL_REQUEST.md first at: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\ORIGINAL_REQUEST.md

Context & Reference Documents:
- TEST_INFRA.md: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\TEST_INFRA.md
- PROJECT.md: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\PROJECT.md

Exclusive Write Ownership:
- `tests/e2e/test_classical_devotional_pipeline.py`
- `tests/e2e/run_tests.py`
- `C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\TEST_READY.md`
- Files in your working directory.

Objective:
Implement the complete Dual-Track E2E Test Suite verifying all Acceptance Criteria and Requirements:
1. Tier 1 - Feature Coverage (>=5 test cases per feature):
   - Single Devotional Category (`stotra` / `સ્તોત્ર`) across all new works.
   - Multi-Deity Span (spanning Gayatri D10, Saraswati D09, Hanuman D06, Shiv D02, Vishnu D03, Ganesh D01).
   - Public domain compliance (`authorDeathYear` <= 1965 or classical antiquity, `licence == "public_domain"`, explicit justification in `rightsRegister.csv`).
   - Clean stanzas and accurate IAST transliterations (non-empty IAST, Gujarati text, Devanagari text, `meaning: null`).
   - Registries integrity (16 columns for `works.csv`, 11 columns for `rightsRegister.csv`, valid JSON parsing for title/deity/form/stanzas).
   - Offline JSON export packs exist and contain new works in both `scrapper/data/exports/packs` and `application/data/exports/packs`.
   - MongoDB Atlas collections `works` and `works_v2` contain synchronized records with zero duplicates.
2. Tier 2 - Boundary & Corner Cases:
   - Null meaning guardrail (assert NO stanzas have non-null meaning).
   - Diacritic preservation in IAST (verify characters like ā, ī, ū, ṛ, ś, ṣ, ṃ, ḥ).
   - Verse order continuity (1, 2, ... N).
   - RFC 4180 CSV quoting & large field handling.
3. Tier 3 - Cross-Feature Combinations:
   - 1:1 foreign-key match between `works.csv` (`slug`) and `rightsRegister.csv` (`workSlug`).
   - Exact parity between `scrapper/data/csv/` and `application/data/csv/`.
   - Structural consistency between V1 `works` documents and V2 `works_v2` documents in MongoDB Atlas.
4. Tier 4 - Real-World Application Workloads:
   - Execution of `scrapper/scripts/audit_localization.py`.
   - Execution of `scrapper/scripts/check_deity_records.py`.
   - Live API verification via `node scripts/verify_v2_api.js`.

Publishing Requirement:
When the test suite is ready, create `C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\TEST_READY.md` following the template in Project Pattern.
Report completion in your working directory `handoff.md` and notify caller via `send_message`.
