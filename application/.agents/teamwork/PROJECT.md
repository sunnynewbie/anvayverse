# Project: Classical Devotional Texts Crawling & Ingestion Pipeline (Accelerated High-Volume)

## Architecture
- **Language / Environments**:
  - Web Crawler: Crawl4AI 0.9.5 + Playwright in `C:\Users\sunny\crawl4ai-local\.venv\Scripts\python.exe`
  - Processing & Validation: Python 3.11 with `indic-transliteration`, `pymongo`, `jsonschema`, `pytest` in `C:\Users\sunny\bhajan_scapper\scrapper\venv\`
  - Database & API: MongoDB Atlas `bhaktivani` cluster (`works` V1 multilingual collection, `works_v2` canonical IAST collection), Node.js Express server with on-demand transliteration
  - Downstream Application: Flutter / Dart in `C:\Users\sunny\bhajan_scapper\application`
- **Data Flow**:
  1. Authoritative Public Domain Sources (Sanskrit Wikisource, Sanskrit Documents)
  2. Crawl4AI Bulk Scraper (`data/raw/classical_stotras_crawled.json`)
  3. Stanza Extraction & IAST Transliteration (`indic_transliteration.sanscript`)
  4. Registries Bulk Update (`works.csv` 16 cols, `rightsRegister.csv` 11 cols)
  5. Downstream Sync to `application/data/csv/` and `scrapper/data/csv/`
  6. Offline Pack Generation (`scrapper/data/exports/packs/` & `application/data/exports/packs/`)
  7. MongoDB Atlas Dual Collection Sync (`works` & `works_v2`)
  8. Full E2E Verification, Adversarial Hardening & Forensic Audit Pass

## Feature Inventory (Accelerated High-Volume)
| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | Single Devotional Category Scope | Ingest works belonging strictly to the single chosen category: `stotra` (સ્તોત્ર) | M2, M3 | ORIGINAL_REQUEST §R1 |
| 2 | High-Volume Multi-Deity Representation | Ingest 25–35+ classical stotras across 15+ deities (Ganesh, Shiv, Vishnu, Ram, Krishna, Hanuman, Mataji, Lakshmi, Saraswati, Gayatri, Surya, Shanidev, Dattatreya, Navgrah, Kalabhairav, etc.) | M2, M3 | User Follow-up Directive |
| 3 | Public Domain Compliance & Legal Rights | Document author post-mortem > 60 yrs / classical antiquity in `rightsRegister.csv` with zero meaning translation (`meaning: null`) | M2, M3 | ORIGINAL_REQUEST §R2 |
| 4 | Crawl4AI Web Scraping | Rapid bulk scraping using Crawl4AI in `C:\Users\sunny\crawl4ai-local\.venv` | M2 | ORIGINAL_REQUEST §R3 |
| 5 | Clean Stanzas & IAST Transliteration | Parse clean shlokas and generate accurate Devanagari, Gujarati, and IAST Roman transliteration with diacritics via `indic_transliteration` | M2 | ORIGINAL_REQUEST §R3 |
| 6 | Registries Integration (`works.csv` & `rightsRegister.csv`) | Bulk append records into master registries in `scrapper` and mirror to `application` | M3 | ORIGINAL_REQUEST §R4 |
| 7 | Offline Export Packs Generation | Regenerate all 34 `<deityId>.json` and `index.json` offline packs in `scrapper` and `application` export directories | M3 | ORIGINAL_REQUEST §R4 |
| 8 | MongoDB Atlas Dual Collection Sync | Upsert works into `works` (V1) and run migration for `works_v2` without duplicates | M4 | ORIGINAL_REQUEST §R4 |
| 9 | Validation Suites & Regression Guard | Execute `audit_localization.py`, `check_deity_records.py`, scrapper pytest suite, and `verify_v2_api.js` | M5 | ORIGINAL_REQUEST Acceptance Criteria |
| 10 | Dual-Track E2E Testing Suite | Execute 70-test E2E suite (`tests/e2e/run_tests.py`) | M1, M5 | Project Pattern §Dual Track |
| 11 | Adversarial Hardening & Forensic Audit | Challenger stress tests and Forensic Auditor binary verification | M5 | Project Pattern §Iteration Loop |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| M1 | E2E Testing Infrastructure | Build test runner and test cases for Tiers 1-4, publishing TEST_READY.md | none | DONE (70/70 E2E tests, TEST_READY.md published) |
| M2 | Bulk Crawl4AI Crawling & Extraction | Rapid bulk scrape of 33 classical stotras across 22 deities with IAST & Gujarati | none | DONE (33 stotras, 138 stanzas, classical_stotras_crawled.json) |
| M3 | Registries Integration & Offline Pack Export | Update works.csv, rightsRegister.csv, and build offline packs in scrapper & application | M2 | DONE (99 works, 99 rights records, 35 packs in application & scrapper) |
| M4 | MongoDB Atlas Synchronization | Upsert to works and migrate to works_v2 with zero duplicates | M3 | DONE (Atlas works: 99, works_v2: 99, V2 API verified clean) |
| M5 | Dual-Track Acceptance, Hardening & Audit | Run all validation suites, E2E tests, Challenger tests, and Forensic Audit | M1, M4 | DONE (Gate: PASS, 2 Reviewers APPROVE, 2 Challengers APPROVE, Forensic Auditor CLEAN) |
