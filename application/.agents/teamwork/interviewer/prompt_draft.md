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