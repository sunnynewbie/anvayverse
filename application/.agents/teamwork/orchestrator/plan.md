# Master Execution Plan: Classical Devotional Texts Ingestion via Crawl4AI

## Objective
Scrape classical devotional texts using Crawl4AI targeting a single category across multiple deities (chosen from the 34 project deities), strictly adhering to copyright law / public domain (>60 years post-mortem or traditional classical), extracting clean stanzas and IAST transliterations, updating registries (`works.csv`, `rightsRegister.csv`), generating offline export JSON packs, and synchronizing to MongoDB Atlas (`works` and `works_v2`).

## Phases

### Phase 0: Survey & Discovery (Parallel Explorers)
- **Explorer 1 (teamwork_spec_miner)**: Survey project schemas, validation scripts in `scrapper` and `application`, the list of 34 deities, and category taxonomy.
- **Explorer 2 (teamwork_explorer)**: Survey Crawl4AI environment (`C:\Users\sunny\crawl4ai-local\.venv\Scripts\python.exe`), existing scrapers, potential public domain source sites with classical Sanskrit/Hindi devotional texts and IAST transliterations.
- **Explorer 3 (teamwork_explorer)**: Survey registries (`works.csv`, `rightsRegister.csv`), offline JSON packs generation logic/format, and MongoDB Atlas sync scripts (`works` and `works_v2`).

### Phase 1: Architecture, Feature Inventory & Milestone Decomposition
- Synthesize explorer findings into `PROJECT.md` at `.agents/teamwork/PROJECT.md`.
- Select specific single category (e.g. Stotra, Ashtakam, or Chalisa) and deities batch across the 34 project deities.
- Define interface contracts, schema requirements, and verification commands.
- Initialize E2E Testing Track (`TEST_INFRA.md`).

### Phase 2: Milestone Execution & Verification Loops
- **Milestone 1**: Public domain source selection & Crawl4AI extraction script implementation (producing clean stanzas & IAST).
- **Milestone 2**: Ingestion pipeline integration — updates to `works.csv`, `rightsRegister.csv`, and offline JSON export packs generation.
- **Milestone 3**: MongoDB Atlas synchronization to `works` and `works_v2` collections without duplicates.
- **Milestone 4**: Full validation suite execution across `scrapper` and `application` repositories.
- **Milestone 5**: Dual Track E2E acceptance, forensic audit (`teamwork_auditor`), and adversarial coverage hardening.

### Phase 3: Final Synthesis & Human Reporting
- Final audit pass, state consolidation, and reporting to parent caller.
