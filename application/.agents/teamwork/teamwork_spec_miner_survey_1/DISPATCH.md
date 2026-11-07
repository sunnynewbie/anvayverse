## 2026-11-07T07:49:37Z
You are teamwork_spec_miner_survey_1.
Your working directory is: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\teamwork_spec_miner_survey_1\
You MUST read ORIGINAL_REQUEST.md first at: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\ORIGINAL_REQUEST.md

Scope and Boundaries:
- You are a read-only specification investigator. Do NOT modify source code or data files.
- Write your working files and final report ONLY in your working directory.

Objective:
Investigate authoritative sources across the two repositories:
1. Application Root: C:\Users\sunny\bhajan_scapper\application
2. Scrapper Root: C:\Users\sunny\bhajan_scapper\scrapper

Tasks to Investigate & Document:
1. List of 34 Project Deities: Locate where the 34 project deities are defined (configs, enums, database schemas, documentation, registries). List all 34 canonical names and identifiers.
2. Category Taxonomy: Identify the devotional categories used across schemas, registries, and existing texts (e.g., stotra, chalisa, ashtakam, aarti, etc.).
3. Schemas & Data Models: Detail the exact structure, headers, required fields, and types for:
   - works.csv
   - rightsRegister.csv
   - Offline JSON export packs (directories, file naming, payload structure)
   - MongoDB Atlas collections: `works` and `works_v2` (document structure, required keys, indexing, differences between works and works_v2)
4. Validation Scripts: Find all validation scripts, test suites, and schema verification tools in `scrapper` and `application`. Document their exact CLI commands, arguments, prerequisites, and expected outputs.
5. Note if graphify-out/ exists in application or scrapper, and consult it or run graphify commands per user rules if available.

Output Requirements:
- Write your full analysis and findings to C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\teamwork_spec_miner_survey_1\handoff.md
- Use send_message to report completion to the caller with a concise summary and confirmation of the report path.
