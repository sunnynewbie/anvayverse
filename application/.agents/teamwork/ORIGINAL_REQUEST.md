# Original User Request

## Initial Request — 2026-11-07T07:48:03Z

Scrape classical devotional texts using Crawl4AI targeting a single category across multiple deities, strictly following copyright law and public domain requirements.

Integrity mode: development

## Requirements

### R1. Category and Deity Scope
Target a single devotional category across multiple deities chosen from the 34 project deities, with the specific category and batch size determined by the team.

### R2. Copyright & Public Domain Compliance
Follow copyright law by verifying that all collected works are in the public domain (author post-mortem > 60 years or classical traditional works). Document the copyright status, source provenance, and public domain justification in the rights register.

### R3. Web Crawling and Extraction
Scrape authoritative public domain web sources using Crawl4AI. Extract clean stanzas with corresponding IAST transliterations.

### R4. Pipeline Integration, Pack Export, and Database Sync
Update project registries (`works.csv` and `rightsRegister.csv`), generate offline JSON packs in the exports directories, and synchronize records into MongoDB Atlas (`works` and `works_v2` collections).

## Verification Resources
- Existing validation scripts and schemas in the repository (`scrapper` and `application`).

## Acceptance Criteria

### Content and Copyright Guardrails
- [ ] All newly ingested works belong to exactly one chosen category.
- [ ] The ingested works span multiple deities.
- [ ] Every ingested work has a documented public domain rationale (author post-mortem > 60 years or classical traditional text) in `rightsRegister.csv`.
- [ ] Each work contains clean text stanzas and matching IAST transliterations.

### Ingestion, Persistence, and Integrity
- [ ] `works.csv` and `rightsRegister.csv` are updated with the new records without formatting errors or broken fields.
- [ ] Offline JSON export packs for the new works are generated in the project export directories.
- [ ] MongoDB Atlas `works` and `works_v2` collections contain the synchronized records without duplicates.
- [ ] Existing repository validation scripts in `scrapper` and `application` execute and pass for all newly added records.

---

## Operational Directives
- **Working Directory**: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\orchestrator\
- **Original Request Path**: C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\ORIGINAL_REQUEST.md
- **Project Root**: C:\Users\sunny\bhajan_scapper\application
- **Scrapper Root**: C:\Users\sunny\bhajan_scapper\scrapper
- **Crawl4AI Virtual Environment**: C:\Users\sunny\crawl4ai-local\.venv\Scripts\python.exe
- **Identity**: Project Orchestrator (teamwork_orchestrator)
- Maintain progress.md, plan.md, and BRIEFING.md in your working directory.
- Dispatch specialists for crawling, processing, validation, and database syncing.
- When all acceptance criteria are met, report project completion so verification can proceed.


## Urgent User Directive — 2026-11-07T08:31:41Z

URGENT USER DIRECTIVE:
The user explicitly stated: "too much time consuming and very less data".

Instructions to Orchestrator:
1. Immediately accelerate execution. Stop any long ceremonial test or planning cycles.
2. Drastically scale up the data volume. Targeting only 6 works is far too small. Expand the batch significantly (e.g. 20–40+ works across deities for the category) or ingest the expanded catalog of classical public-domain stotrams/mantras in bulk.
3. Rapidly complete the crawling, stanzas extraction with IAST transliteration, CSV updates (works.csv, rightsRegister.csv), offline JSON packs generation, and MongoDB Atlas sync.
4. Report back with an updated high-volume execution plan and completion ETA.


## Follow-up — 2026-11-07T08:31:56Z

URGENT USER DIRECTIVE:
The user explicitly stated: "too much time consuming and very less data".

Instructions to Orchestrator:
1. Immediately accelerate execution. Stop any long ceremonial test or planning cycles.
2. Drastically scale up the data volume. Targeting only 6 works is far too small. Expand the batch significantly (e.g. 20–40+ works across deities for the category) or ingest the expanded catalog of classical public-domain stotrams/mantras in bulk.
3. Rapidly complete the crawling, stanzas extraction with IAST transliteration, CSV updates (works.csv, rightsRegister.csv), offline JSON packs generation, and MongoDB Atlas sync.
4. Report back with an updated high-volume execution plan and completion ETA.
