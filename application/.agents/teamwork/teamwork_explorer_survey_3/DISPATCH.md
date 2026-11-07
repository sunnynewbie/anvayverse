## 2026-11-07T07:49:58Z
You are teamwork_explorer_survey_3.
Your working directory is: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\teamwork_explorer_survey_3\
You MUST read ORIGINAL_REQUEST.md first at: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\ORIGINAL_REQUEST.md

Scope and Boundaries:
- You are a read-only exploration agent. Do NOT modify source code or data files.
- Write your working files and final report ONLY in your working directory.

Objective:
Investigate project registries (`works.csv` and `rightsRegister.csv`), offline JSON export pack pipelines, and MongoDB Atlas synchronization infrastructure.

Tasks to Investigate & Document:
1. Registries:
   - Locate and examine all copies of `works.csv` and `rightsRegister.csv` across `C:\Users\sunny\bhajan_scapper\scrapper` and `C:\Users\sunny\bhajan_scapper\application`.
   - Document exact headers, column ordering, formatting rules, delimiter, escaping, and ID generation schemes (e.g. slug/hash/sequential).
   - Document how `rightsRegister.csv` links to `works.csv` and what fields are used for copyright status, source provenance, and public domain justification.
2. Offline JSON Export Packs:
   - Identify the destination directories for offline export packs in `scrapper` and `application`.
   - Document file naming conventions and schema/structure of the offline JSON files.
   - Find existing scripts or functions that generate these export packs and how they are invoked.
3. MongoDB Atlas Synchronization:
   - Locate connection settings, configuration files, and scripts responsible for syncing to MongoDB Atlas.
   - Detail the sync logic for both `works` and `works_v2` collections.
   - Document deduplication rules (e.g. unique keys, query filters), document transformations, and schema validation.
   - Verify environment variables / configuration availability for MongoDB Atlas access.
4. End-to-End Pipeline Workflow:
   - Outline the complete sequence of existing commands and scripts needed to take raw scraped content and process it through registries, offline exports, and database sync.

Output Requirements:
- Write your full analysis and findings to C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\teamwork_explorer_survey_3\handoff.md
- Use send_message to report completion to the caller with a concise summary and confirmation of the report path.
