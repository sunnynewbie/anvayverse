# Authoritative Specification Survey & Mining Report

**Date**: 2026-11-07  
**Investigator**: `teamwork_spec_miner_survey_1`  
**Target Repositories**:
1. Application: `C:\Users\sunny\bhajan_scapper\application`
2. Scrapper: `C:\Users\sunny\bhajan_scapper\scrapper`
3. Root / Shared Services: `C:\Users\sunny\bhajan_scapper`

---

## 1. Observation

### 1.1 Repository Structure and Graphify Status
- `application\graphify-out\` exists and contains `graph.json` (9.6 MB), `GRAPH_REPORT.md`, `manifest.json`, and `graph.html`.
- `scrapper\graphify-out\` does **NOT** exist (`Test-Path "c:\Users\sunny\bhajan_scapper\scrapper\graphify-out"` returned `False`).
- Graphify query execution in `application`:
  - Command: `graphify query "deities"`
  - Result: Matched 5 nodes across application codebase:
    - `test/helpers/test_helper.dart` (`test_helpers_test_helper_deities`)
    - `lib/core/network/api_endpoints.dart` (`lib_core_network_api_endpoints_deities`)
    - `lib/core/router/app_router.dart` (`lib_core_router_app_router_deities`)
    - `lib/features/home/presentation/bloc/home_state.dart` (`lib_features_home_presentation_bloc_home_state_deities`)
    - `test/features/data/api_and_repositories_test.dart` (`test_features_data_api_and_repositories_test_deities`)

### 1.2 34 Project Deities Definition
- Location:
  - Primary source: `scrapper/data/taxonomy/deities.json` (and identical `application/data/taxonomy/deities.json`)
  - Canonical dictionary in code: `scrapper/scripts/enrich_all_data_localization.py` lines 35-103 (`DEITY_TRANSLATIONS`)
  - Audit script: `scrapper/scripts/check_deity_records.py` lines 8-71
  - Database collection: MongoDB Atlas `bhaktivani.deities` (34 documents) and `bhaktivani.deities_v2` (34 documents)
- Counts: Exactly 34 deities defined:
  - 18 Primary deities (`parentId`: null)
  - 16 Regional / Sub-forms (`parentId` populated with primary deity ID)
- All 34 deities have at least 1 verified work in `scrapper/data/csv/works.csv` (total 71 works). Running `scrapper/scripts/check_deity_records.py` verified:
  `DEITIES WITH 0 RECORDS: 0`.

### 1.3 Category Taxonomy (Forms)
- Location:
  - `scrapper/data/taxonomy/forms.json` (and `application/data/taxonomy/forms.json`)
  - `scrapper/data/csv/forms.csv` (and `application/data/csv/forms.csv`)
  - Canonical dictionary in code: `scrapper/scripts/enrich_all_data_localization.py` lines 105-155 (`FORM_TRANSLATIONS`)
  - Database collections: `bhaktivani.forms` (22 docs) and `bhaktivani.forms_v2` (22 docs)
- Total categories defined: 22 devotional forms.
- Form distribution across existing 71 verified works in `works.csv`:
  - `stotra`: 18 works
  - `aarti`: 17 works
  - `ashtak`: 15 works
  - `chalisa`: 8 works
  - `stuti`: 6 works
  - `suktam`: 2 works
  - `prabhatiya`: 2 works
  - `pada`: 2 works
  - `kavach`: 1 work

### 1.4 Data Models & File Schemas
1. `works.csv`:
   - Exact Headers (16 columns):
     `_id,authorId,authorName,deity,deityId,durationMin,form,formId,language,occasionIds,script,slug,stanzas,status,title,version`
   - `title`: Serialized JSON object with 9 language keys (`gu`, `gujlish`, `hi`, `sa`, `mr`, `bn`, `ta`, `te`, `en`).
   - `deity` & `form`: Serialized JSON objects with 9 language keys.
   - `occasionIds`: Serialized JSON list of strings (e.g. `["budhvar", "chaturthi", "ganesh-chaturthi"]`).
   - `stanzas`: Serialized JSON array of stanza objects, each having:
     `order` (int), `label` (9-language dict), `text` (Gujarati Unicode), `textDeva` (Devanagari Unicode), `script` ("gu"), `transliteratedBy` ("Bhakti Vani Verified Roman Transliteration"), `iast` (Romanized IAST), `meaning` (`null`), `isRefrain` (bool).
2. `rightsRegister.csv`:
   - Exact Headers (11 columns):
     `authorDeathYear,authorName,checkedBy,checkedOn,deathDateRaw,deathYearNote,licence,proofLink,revisionId,sourceUrl,workSlug`
   - Current records: Exactly 71 rows matching the 71 slugs in `scrapper/data/csv/works.csv` 1:1.
3. Offline JSON Export Packs:
   - Directories: `scrapper/data/exports/packs/` and `application/data/exports/packs/`
   - File naming: `<deityId>.json` (e.g., `D00.json`, `D01.json`, ..., `D02-somnath.json`, `D18.json`, `index.json`)
   - Structure of `<deityId>.json`:
     `{"deityId": "...", "deity": {...9-lang metadata, imageUrl, avatarUrl, mediaAssetId...}, "workCount": N, "works": [...]}`
   - Structure of `index.json`:
     `{"version": "1.3.1", "lastUpdated": "...", "totalDeities": 34, "totalWorks": 71, "packs": [{"deityId": "...", "name": "...", "englishName": "...", "workCount": N, "packFile": "...json"}]}`
4. MongoDB Atlas Collections (`works` vs `works_v2`):
   - Database: `bhaktivani` on cluster `cluster0.nbyix9t.mongodb.net`
   - Document count: 71 in `works`, 71 in `works_v2`, 71 in `rightsRegister`.
   - `works` (V1): Full document containing precomputed multilingual maps for `title`, `deity`, `form`, and stanzas containing `text` (Gujarati), `textDeva` (Devanagari), `iast`, and 9-language `label`.
     - Indexes on `works`: `_id_`, `slug_1` (unique), `status_1_slug_1`, `deityId_1_status_1`, `formId_1_status_1`, `occasionIds_1`.
   - `works_v2` (V2): Optimized canonical schema where:
     - `title_en` replaces multilingual `title` map.
     - `stanzas` contains `{order, isRefrain, label_en, text_en, meaning, transliteratedBy}` where `text_en` stores canonical IAST. All Indic scripts (`gu`, `hi`, `sa`, etc.) are generated on-demand at API runtime by `server/src/services/transliterator.js`.
     - `v1_id` stores reference to the original document `_id`.

### 1.5 Validation Scripts and Test Suites
1. `scrapper/scripts/audit_localization.py`: Validates 9-language localization across all 34 deities, 22 forms, and all works in `works.csv`.
   - Execution: `python scrapper/scripts/audit_localization.py` -> Passed with 0 errors.
2. `scrapper/scripts/check_deity_records.py`: Verifies coverage of all 34 deities in `works.csv`.
   - Execution: `python scrapper/scripts/check_deity_records.py` -> Passed (0 deities with 0 records).
3. Pytest Unit Test Suite (`scrapper/tests/`):
   - Execution: `cd scrapper; .\venv\Scripts\python.exe -m pytest`
   - Result: `97 passed in 22.12s` (13 test modules covering authors, classification, ebook, raw fetching, gates, packs, parse, publish, registry, review, schemas, storage, taxonomy).
4. API Verification Script (`scripts/verify_v2_api.js`):
   - Execution: `node scripts/verify_v2_api.js`
   - Result: `ALL V2 API ENDPOINT TESTS PASSED CLEANLY!` (tested `/api/forms`, `/api/deities`, `/api/occasions`, `/api/works`, `/api/works/:slug`, and `/api/works/:slug?locale=hi`).
5. Crawl4AI Scraper Utility:
   - Scripts: `scrapper/crawl.ps1` and `scrapper/scripts/crawl_url.py`
   - Interpreter: `C:\Users\sunny\crawl4ai-local\.venv\Scripts\python.exe`
   - Usage: `powershell -File crawl.ps1 -Url "<URL>" [-Selector "<CSS>"]`
6. Flutter Test Suite (`application/test/`):
   - Execution: `flutter test test/core/error/failures_localization_test.dart` -> Passed cleanly.

---

## 2. Logic Chain

1. **Deity List Formulation**:
   - `scrapper/data/taxonomy/deities.json` contains an array of 34 objects.
   - Filter `parentId is None` yields 18 base deities (D00-D17).
   - Filter `parentId is not None` yields 16 regional/sub-forms (D02-somnath, D02-nageshwar, D05-dwarkadhish, D05-shrinathji, D05-balkrishna, D07-ambaji, D07-bahucharaji, D07-khodiyar, D07-chamunda, D07-mahakali, D07-meldi, D07-durga, D18, D19, D20, D03-balaji).
   - Therefore, the canonical project deity registry consists of exactly these 34 entries.

2. **Category Taxonomy Formulation**:
   - `scrapper/data/taxonomy/forms.json` contains 22 category objects.
   - In `works.csv`, all 71 existing works have their `formId` strictly constrained to members of these 22 forms.
   - Therefore, any new scraped works targeting a single devotional category must use a canonical `formId` from this 22-form taxonomy (e.g. `chalisa`, `stotra`, `ashtak`, `aarti`, etc.).

3. **Schema Invariant Derivation**:
   - Examining `scrapper/schemas/works.json`, `scrapper/scripts/enrich_all_data_localization.py`, and `scrapper/data/csv/works.csv` establishes that every work must contain:
     - 16 CSV fields with matching headers.
     - Complete 9-language maps in `title`, `deity`, and `form`.
     - Stanzas with authentic text, Devanagari transliteration (`textDeva`), and IAST (`iast`), with `meaning: null`.
   - Examining `rightsRegister.csv` establishes a 1:1 foreign-key relationship between `works.slug` and `rightsRegister.workSlug`, with documented public-domain rationale and source provenance.
   - Examining `scripts/migrate_works_v2.py` and `server/src/db.js` reveals that MongoDB Atlas runs in dual versioning: `works` holds the fully pre-rendered V1 document, while `works_v2` holds the canonical English/IAST format with `v1_id`. Both must remain synchronized to prevent regressions across V1 and V2 API consumers.

4. **Repository Discrepancy Observation**:
   - `scrapper/data/csv/works.csv` contains 71 works, while `application/data/csv/works.csv` contains an older snapshot of 45 works. However, the offline packs in `application/data/exports/packs/` already contain the full 71 works across all 34 deities.
   - Ingestion pipelines must maintain synchronization across both `scrapper` and `application` export/CSV folders.

---

## 3. Caveats

- `scrapper/data/csv/candidate_works.csv` was reset during previous cleanup runs (current file is only 391 bytes with 0 records). Because of this, running `scrapper/scripts/verify_gates.py` reports `no-candidate` for published works unless `candidate_works.csv` is populated or backed up from legacy data.
- MongoDB Atlas operations require network access and credentials configured in `.env` or `atlas-credentials.env`.
- Crawl4AI depends on the local virtual environment located at `C:\Users\sunny\crawl4ai-local\.venv\Scripts\python.exe`.

---

## 4. Conclusion

1. **34 Project Deities**: Authoritatively enumerated and verified. All 34 have canonical IDs, Gujarati names, English names, and existing records.
2. **Category Taxonomy**: Authoritatively mapped to 22 forms defined in `forms.json`.
3. **Data Schemas**: Exact column layouts, JSON embedded structures, offline pack manifests, and MongoDB Atlas V1 (`works`) vs V2 (`works_v2`) models documented with verbatim precision.
4. **Validation Suites**: Full inventory of CLI verification scripts documented, and tests (`pytest` 97/97 passed, `audit_localization.py` passed, `verify_v2_api.js` passed, `flutter test` unit passed) verified working.
5. **Graphify**: Documented present in `application/graphify-out/` and absent in `scrapper/`.

---

## 5. Verification Method

To independently verify these findings, execute the following commands:

1. **Verify all 34 Deities and Works Count**:
   ```powershell
   cd C:\Users\sunny\bhajan_scapper
   python scrapper\scripts\check_deity_records.py
   ```
   *Expected*: `Total deities in taxonomy: 34`, `Total verified records in works.csv: 71`, `DEITIES WITH 0 RECORDS (0)`.

2. **Verify Localization and Schema Integrity**:
   ```powershell
   python scrapper\scripts\audit_localization.py
   ```
   *Expected*: 0 missing translations, 0 stanza issues.

3. **Verify Scrapper Pytest Suite (97 Tests)**:
   ```powershell
   cd C:\Users\sunny\bhajan_scapper\scrapper
   .\venv\Scripts\python.exe -m pytest
   ```
   *Expected*: `97 passed`.

4. **Verify Live MongoDB Atlas V2 API Endpoints**:
   ```powershell
   cd C:\Users\sunny\bhajan_scapper
   node scripts\verify_v2_api.js
   ```
   *Expected*: `ALL V2 API ENDPOINT TESTS PASSED CLEANLY!`.

5. **Verify Single Flutter Test**:
   ```powershell
   cd C:\Users\sunny\bhajan_scapper\application
   flutter test test\core\error\failures_localization_test.dart
   ```
   *Expected*: `All tests passed!`.

---

# Appendices

## Appendix A: Complete Table of 34 Project Deities

| # | Deity ID | Parent ID | Gujlish / English Name | Gujarati Script (`gu`) | Hierarchy Type | Pack File Name |
|---|----------|-----------|------------------------|------------------------|----------------|----------------|
| 1 | `D00` | `null` | Sarva Devta / Common | સર્વ દેવતા / સાર્વત્રિક (કોમન) | Primary | `D00.json` |
| 2 | `D01` | `null` | Ganesh | ગણેશ | Primary | `D01.json` |
| 3 | `D02` | `null` | Shiv | શિવ | Primary | `D02.json` |
| 4 | `D03` | `null` | Vishnu | વિષ્ણુ | Primary | `D03.json` |
| 5 | `D04` | `null` | Ram | રામ | Primary | `D04.json` |
| 6 | `D05` | `null` | Krishna | કૃષ્ણ | Primary | `D05.json` |
| 7 | `D06` | `null` | Hanuman | હનુમાન | Primary | `D06.json` |
| 8 | `D07` | `null` | Mataji | માતાજી | Primary | `D07.json` |
| 9 | `D08` | `null` | Lakshmi | લક્ષ્મી | Primary | `D08.json` |
| 10 | `D09` | `null` | Saraswati | સરસ્વતી | Primary | `D09.json` |
| 11 | `D10` | `null` | Gayatri | ગાયત્રી | Primary | `D10.json` |
| 12 | `D11` | `null` | Surya | સૂર્ય | Primary | `D11.json` |
| 13 | `D12` | `null` | Shanidev | શનિદેવ | Primary | `D12.json` |
| 14 | `D13` | `null` | Dattatreya | દત્તાત્રેય | Primary | `D13.json` |
| 15 | `D14` | `null` | Sai Baba | સાંઈબાબા | Primary | `D14.json` |
| 16 | `D15` | `null` | Swaminarayan | સ્વામિનારાયણ | Primary | `D15.json` |
| 17 | `D16` | `null` | Sant-Guru | સંત-ગુરુ | Primary | `D16.json` |
| 18 | `D17` | `null` | Navgrah | નવગ્રહ | Primary | `D17.json` |
| 19 | `D02-somnath` | `D02` | Somnath | સોમનાથ | Sub-form of Shiv | `D02-somnath.json` |
| 20 | `D02-nageshwar` | `D02` | Nageshwar | નાગેશ્વર | Sub-form of Shiv | `D02-nageshwar.json` |
| 21 | `D05-dwarkadhish` | `D05` | Dwarkadhish | દ્વારકાધીશ | Sub-form of Krishna | `D05-dwarkadhish.json` |
| 22 | `D05-shrinathji` | `D05` | Shrinathji | શ્રીનાથજી | Sub-form of Krishna | `D05-shrinathji.json` |
| 23 | `D05-balkrishna` | `D05` | Balkrishna | બાળકૃષ્ણ | Sub-form of Krishna | `D05-balkrishna.json` |
| 24 | `D07-ambaji` | `D07` | Ambaji | અંબાજી | Sub-form of Mataji | `D07-ambaji.json` |
| 25 | `D07-bahucharaji` | `D07` | Bahucharaji | બહુચરાજી | Sub-form of Mataji | `D07-bahucharaji.json` |
| 26 | `D07-khodiyar` | `D07` | Khodiyar | ખોડિયાર | Sub-form of Mataji | `D07-khodiyar.json` |
| 27 | `D07-chamunda` | `D07` | Chamunda | ચામુંડા | Sub-form of Mataji | `D07-chamunda.json` |
| 28 | `D07-mahakali` | `D07` | Mahakali | મહાકાળી | Sub-form of Mataji | `D07-mahakali.json` |
| 29 | `D07-meldi` | `D07` | Meldi | મેલડી | Sub-form of Mataji | `D07-meldi.json` |
| 30 | `D07-durga` | `D07` | Durga | દુર્ગા | Sub-form of Mataji | `D07-durga.json` |
| 31 | `D18` | `D02` | Kalabhairav | કાળભૈરવ | Sub-form of Shiv | `D18.json` |
| 32 | `D19` | `D07` | Ganga Mata | ગંગા માતા | Sub-form of Mataji | `D19.json` |
| 33 | `D20` | `D07` | Annapurna Mata | અન્નપૂર્ણા માતા | Sub-form of Mataji | `D20.json` |
| 34 | `D03-balaji` | `D03` | Sri Venkateswara Balaji | શ્રી વેંકટેશ્વર બાલાજી | Sub-form of Vishnu | `D03-balaji.json` |

---

## Appendix B: Complete Category Taxonomy (22 Forms)

| # | Form ID | Gujlish Name | Gujarati Script (`gu`) | English Name (`en`) | Current Works Count in `works.csv` |
|---|---------|--------------|------------------------|---------------------|-----------------------------------|
| 1 | `aarti` | Aarti | આરતી | Aarti | 17 |
| 2 | `stotra` | Stotra | સ્તોત્ર | Stotra | 18 |
| 3 | `chalisa` | Chalisa | ચાલીસા | Chalisa | 8 |
| 4 | `bhajan` | Bhajan | ભજન | Bhajan | 0 |
| 5 | `prabhatiya` | Prabhatiya | પ્રભાતિયું | Prabhatiya | 2 |
| 6 | `garba` | Garba | ગરબા | Garba | 0 |
| 7 | `garbi` | Garbi | ગરબી | Garbi | 0 |
| 8 | `raas` | Raas | રાસ | Raas | 0 |
| 9 | `dhol` | Dhol | ઢોલ | Dhol | 0 |
| 10 | `halarda` | Halarda | હાલરડું | Lullaby | 0 |
| 11 | `thaal` | Thaal | થાળ | Thaal / Offering | 0 |
| 12 | `kirtan` | Kirtan | કીર્તન | Kirtan | 0 |
| 13 | `dhun` | Dhun | ધૂન | Dhun | 0 |
| 14 | `mantra` | Mantra | મંત્ર | Mantra | 0 |
| 15 | `stuti` | Stuti | સ્તુતિ | Stuti | 6 |
| 16 | `kavach` | Kavach | કવચ | Kavach | 1 |
| 17 | `ashtak` | Ashtak | અષ્ટક | Ashtak | 15 |
| 18 | `sahasranam` | Sahasranam | સહસ્રનામ | Sahasranam | 0 |
| 19 | `vrat-katha` | Vrat Katha | વ્રત કથા | Vrat Katha | 0 |
| 20 | `other` | Other | અન્ય | Other | 0 |
| 21 | `suktam` | Suktam | સૂક્તમ્ | Suktam | 2 |
| 22 | `pada` | Pada / Sant Vani | પદ / સંતવાણી | Pada / Sant Vani | 2 |
| **Total** | | | | | **71** |

---

## Features Discovered

| # | Category | Feature | Description | Inputs | Outputs | Error Behavior | Discovered Via |
|---|----------|---------|-------------|--------|---------|----------------|----------------|
| 1 | Data Pipeline | Dual MongoDB Versioning (`works` vs `works_v2`) | Server dynamically serves pre-rendered V1 or lightweight on-demand transliterated V2 based on `DB_VERSION` env var | `DB_VERSION` ('v1' or 'v2') | Targeted collection name (`works` or `works_v2`) | Falls back to base name | `server/src/db.js` |
| 2 | Ingestion | Multi-script Stanza Representation | Every work stanza includes native Gujarati (`text`), Devanagari (`textDeva`), and Roman transliteration (`iast`) | Gujarati text stanza | IAST and Devanagari transliterations via indic-transliteration | Fallback to raw text or empty string | `scrapper/scripts/enrich_all_data_localization.py` |
| 3 | Rights Management | 1:1 Rights Register Provenance | Strict requirement that every published work has a documented author death year, rationale, proof link, and license | `workSlug` matching `works.slug` | CSV row in `rightsRegister.csv` | Rejection or `pending` state if author death year missing | `scrapper/data/csv/rightsRegister.csv`, `scrapper/project.md` |
| 4 | Offline Distribution | Offline Deity Packs & Index | Exports bundled JSON packs per deity containing all associated works, plus an `index.json` catalog | Filtered publishable works from `works.csv` | JSON files in `exports/packs/` (`D*.json`, `index.json`) | Unpublishable works (`blocked`, `pending`) omitted | `scrapper/src/pipeline/packs.py` |
| 5 | Web Scraping | Crawl4AI Headless Extraction | Automation script using Crawl4AI local virtualenv to scrape markdown stanzas from public-domain sources | Target URL, optional CSS selector | Markdown text string | Stderr error logging, returns empty string | `scrapper/scripts/crawl_url.py`, `scrapper/crawl.ps1` |
| 6 | API & Transliteration | Dynamic Locale API Endpoint | `/api/works/:slug?locale=<lang>` provides on-demand phonetic script rendering (e.g. Hindi, Devanagari) from canonical IAST | Slug, locale query parameter | JSON response with transformed stanzas | Falls back to Gujarati or Devanagari | `server/src/routes/works.js`, `server/src/services/transliterator.js` |

## Edge Cases

| # | Feature | Input | Observed Behavior |
|---|---------|-------|-------------------|
| 1 | Sub-deity Mapping | Sub-forms with dashes in IDs (`D02-somnath`, `D07-ambaji`) vs numeric (`D18`, `D19`) | Both naming conventions exist in `deities.json` and are supported in offline pack generation and `works.csv` |
| 2 | Meaning / Bhavarth Field | Missing meaning for devotional verses | Field strictly set to `null` to comply with copyright guardrail (never generate or scrape meanings) |
| 3 | Stanza Refrain Flag | Refrain / Dhruvapada lines in Aartis / Chalisas | Tagged with `isRefrain: true` and localized label `Refrain` / `ધ્રુવપંક્તિ` / `ध्रुवपद` |
| 4 | Empty Author ID | Traditional / Ancient works with anonymous or classical authorship | `authorId` left empty string `""` and `authorName` set to `"Traditional"` or classical author name |
| 5 | Repository File Sync | `scrapper/data/csv/works.csv` (71 rows) vs `application/data/csv/works.csv` (45 rows) | Application CSV folder is an older snapshot; export packs in `application/data/exports/packs/` are up to date with 71 works |
