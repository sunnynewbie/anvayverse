# Comprehensive Investigation Report: Registries, Offline Export Packs, and MongoDB Atlas Synchronization

**Agent**: `teamwork_explorer_survey_3`  
**Date**: 2026-11-07  
**Working Directory**: `C:\Users\sunny\bhajan_scapper\application\.agents\teamwork\teamwork_explorer_survey_3\`  
**Target Repository**: `C:\Users\sunny\bhajan_scapper\` (`scrapper`, `application`, `server`, `scripts`)

---

## 1. Observation

### 1.1 Registry Files (`works.csv` and `rightsRegister.csv`)

A full recursive scan across `C:\Users\sunny\bhajan_scapper\` identified 8 CSV files (4 active registries and 4 legacy backups):

| File Path | Rows (inc. header) | File Size | Last Modified | Status / Role |
|---|---|---|---|---|
| `scrapper\data\csv\works.csv` | 72 (71 works) | 585,102 B | 2026-11-01 15:29:03 | **Active Master**; fully localized across 9 languages |
| `scrapper\data\csv\rightsRegister.csv` | 72 (71 rights) | 24,931 B | 2026-11-01 15:13:28 | **Active Master**; complete provenance & legal justification |
| `scrapper\data\csv\works_legacy_backup.csv` | 11,443,442 B | 11.4 MB | 2026-10-25 12:36:17 | Legacy pre-cleanup archive |
| `scrapper\data\csv\rightsRegister_legacy_backup.csv` | 2,367,339 B | 2.3 MB | 2026-10-25 12:59:47 | Legacy pre-cleanup archive |
| `application\data\csv\works.csv` | 46 (45 works) | 308,353 B | 2026-10-25 13:42:01 | **Legacy/Out-of-sync downstream copy** (only 45 works) |
| `application\data\csv\rightsRegister.csv` | 46 (45 rights) | 12,250 B | 2026-10-25 13:42:01 | **Legacy/Out-of-sync downstream copy** (only 45 rights) |
| `application\data\csv\works_legacy_backup.csv` | 11,443,442 B | 11.4 MB | 2026-10-25 12:36:17 | Legacy pre-cleanup archive |
| `application\data\csv\rightsRegister_legacy_backup.csv` | 2,367,339 B | 2.3 MB | 2026-10-25 12:59:47 | Legacy pre-cleanup archive |

#### Exact Headers and Column Ordering

1. **`works.csv`** (16 columns, comma `,` delimited, UTF-8 without BOM):
   ```csv
   _id,authorId,authorName,deity,deityId,durationMin,form,formId,language,occasionIds,script,slug,stanzas,status,title,version
   ```
   - `_id` (string): Identical to `slug` (MongoDB primary key string, e.g. `jai-ganesh-deva`).
   - `authorId` (string, nullable): Optional Wikidata QID or empty string (e.g. `""` or `"Q12345"`).
   - `authorName` (string, nullable): Human-readable author name (e.g. `Traditional`, `Samarth Ramdas (1608–1681)`, `અગસ્ત્ય ઋષિ / વાલ્મીકિ રામાયણ (Ancient Vedic)`).
   - `deity` (JSON string): Serialized dictionary mapping language codes (`gu`, `gujlish`, `hi`, `sa`, `mr`, `bn`, `ta`, `te`, `en`) to localized deity names.
   - `deityId` (string): Identifier matching `deities.csv` (e.g. `D01`, `D02`, `D00`, `D02-somnath`, `D05-dwarkadhish`, `D07-ambaji`).
   - `durationMin` (integer string / int): Estimated reciting/listening duration in minutes (e.g. `4`, `5`).
   - `form` (JSON string): Serialized dictionary mapping language codes to localized category/form names.
   - `formId` (string): Category identifier matching `forms.csv` (e.g. `aarti`, `chalisa`, `suktam`, `stotra`, `pada`, `ashtak`, `kavach`).
   - `language` (string): Language enum (`gu`, `sa`, `hi`, `awadhi`).
   - `occasionIds` (JSON array string): Array of occasion slugs matching `occasions.csv` (e.g. `["budhvar", "chaturthi", "ganesh-chaturthi"]`).
   - `script` (string): Script code (`gu` or `deva`).
   - `slug` (string): Deterministic URL-safe kebab-case slug generated from canonical title (e.g. `jai-ganesh-deva`, `aditya-hridaya-stotram`).
   - `stanzas` (JSON array string): Full JSON array of verse objects. Each stanza contains:
     - `order` (int): 1-based order.
     - `label` (object): Localized label map (`gu`, `gujlish`, `en`, etc.).
     - `text` (string): Gujarati Unicode text with `\n` linebreaks preserved.
     - `textDeva` (string): Devanagari script text.
     - `script` (string): `gu` or `deva`.
     - `transliteratedBy` (string): Transliteration provenance (e.g. `"Bhakti Vani Verified Roman Transliteration"`).
     - `iast` (string): Complete verse transliteration in International Alphabet of Sanskrit Transliteration (IAST) phonetic Roman script with diacritics.
     - `meaning` (null): **Strictly `null`** (copyright compliance guardrail against modern copyrightable commentaries).
     - `isRefrain` (boolean): `true` if refrain/dhruvapada, `false` otherwise.
   - `status` (string): Status enum: `public_domain`, `permission_granted`, `own_content`, `licensed`, `pending`, `blocked`.
   - `title` (JSON string): Serialized dictionary mapping language codes to work titles.
   - `version` (int): Integer document version number (`1`).

2. **`rightsRegister.csv`** (11 columns, comma `,` delimited, UTF-8 without BOM):
   ```csv
   authorDeathYear,authorName,checkedBy,checkedOn,deathDateRaw,deathYearNote,licence,proofLink,revisionId,sourceUrl,workSlug
   ```
   - `authorDeathYear` (string): Death year or era string (e.g. `pre-1965`, `1800`, `1881`, `1681`).
   - `authorName` (string): Full author name string (e.g. `Samarth Ramdas (1608–1681)`, `Traditional`).
   - `checkedBy` (string): Auditor signature (e.g. `human-approved-2026`, `Crawl4AI-MultiLang`).
   - `checkedOn` (string): ISO-8601 UTC timestamp or date (e.g. `2026-10-25T08:12:01.418436+00:00`, `2026-11-01`).
   - `deathDateRaw` (string): Raw historical provenance date/note (e.g. `pre-1965`, `Classical Public Domain`, `1881-06-24`).
   - `deathYearNote` (string): Legal justification rationale under Indian Copyright Act (e.g. `"Traditional Hindu sacred hymn / historical author out of copyright (Public Domain)"`, `"Author passed away > 60 years ago; classical traditional composition"`).
   - `licence` (string): `public_domain`.
   - `proofLink` (string): Authoritative archive URL or Wikidata reference (e.g. `https://gu.wikisource.org`, `https://sa.wikisource.org/...`).
   - `revisionId` (string/int): Source revision number or version (`1`).
   - `sourceUrl` (string): Raw source webpage URL from which text was scraped.
   - `workSlug` (string): Foreign key linking directly to `works.csv` -> `slug` / `_id`.

#### Formatting & Parser Rules
- **Quoting**: Standard RFC 4180 rules. Fields with commas, quotes, or newlines are wrapped in `"..."`, and internal quotes are escaped by doubling: `""`.
- **Python CSV Field Size Limit**: In `scrapper\src\common\storage.py` (lines 14-17), `csv.field_size_limit(2**31 - 1)` is explicitly set because `stanzas` JSON strings exceed the default 128KB buffer limit.

---

### 1.2 Offline JSON Export Packs

#### Destination Directories
1. `scrapper`: `C:\Users\sunny\bhajan_scapper\scrapper\data\exports\packs\`
2. `application`: `C:\Users\sunny\bhajan_scapper\application\data\exports\packs\`
Both directories currently contain 35 files:
- 34 deity pack files (`D00.json`, `D01.json` through `D20.json`, plus sub-deities `D02-nageshwar.json`, `D02-somnath.json`, `D03-balaji.json`, `D05-balkrishna.json`, `D05-dwarkadhish.json`, `D05-shrinathji.json`, `D07-ambaji.json`, `D07-bahucharaji.json`, `D07-chamunda.json`, `D07-durga.json`, `D07-khodiyar.json`, `D07-mahakali.json`, `D07-meldi.json`).
- 1 manifest file: `index.json`.

#### Pack Schema (`{deityId}.json`)
Direct observation of `scrapper\data\exports\packs\D01.json`:
```json
{
  "deityId": "D01",
  "deity": {
    "id": "D01",
    "parentId": null,
    "gu": "ગણેશ",
    "gujlish": "Ganesh",
    "imageUrl": "assets/images/deities/d01_ganesh.png",
    "avatarUrl": "assets/images/deities/d01_ganesh_avatar.png",
    "mediaAssetId": "img_deity_d01_ganesh",
    "hi": "गणेश",
    "sa": "गणेशः",
    "mr": "गणेश",
    "bn": "গণেশ",
    "ta": "விநாயகர்",
    "te": "గణేశుడు",
    "en": "Ganesh"
  },
  "workCount": 5,
  "works": [
    {
      "_id": "jai-ganesh-deva",
      "slug": "jai-ganesh-deva",
      "title": { "gu": "...", "gujlish": "...", "en": "...", ... },
      "deityId": "D01",
      "deity": { ... },
      "formId": "aarti",
      "form": { ... },
      "language": "gu",
      "script": "gu",
      "durationMin": 4,
      "authorId": null,
      "authorName": "Traditional",
      "occasionIds": ["budhvar", "chaturthi", "ganesh-chaturthi"],
      "status": "public_domain",
      "version": 1,
      "stanzas": [
        {
          "order": 1,
          "label": { "gu": "ધ્રુવપંક્તિ", "gujlish": "Refrain", "en": "Refrain", ... },
          "text": "...",
          "textDeva": "...",
          "script": "gu",
          "transliteratedBy": "Bhakti Vani Verified Roman Transliteration",
          "iast": "...",
          "meaning": null,
          "isRefrain": true
        }
      ]
    }
  ]
}
```

#### Manifest Schema (`index.json`)
Direct observation of `application\data\exports\packs\index.json`:
```json
{
  "version": "1.3.1",
  "lastUpdated": "2026-11-01T15:30:00Z",
  "totalDeities": 34,
  "totalWorks": 71,
  "packs": [
    {
      "deityId": "D00",
      "name": "સર્વ દેવતા / સાર્વત્રિક (કોમન)",
      "englishName": "Universal / Common Category",
      "workCount": 4,
      "packFile": "D00.json"
    },
    {
      "deityId": "D01",
      "name": "ગણેશ",
      "englishName": "Ganesh",
      "workCount": 5,
      "packFile": "D01.json"
    }
  ]
}
```

#### Existing Pack Generation Scripts
1. `scrapper\src\pipeline\packs.py` -> `build_packs(store, out=None, dry_run=False)`
   - Command: `python -m src.cli build-packs` (or `bhaktivani build-packs`)
2. `scrapper\scripts\enrich_all_data_localization.py` -> `export_offline_packs(enriched_works, deities_list)`
   - Generates packs simultaneously into both `scrapper\data\exports\packs` and `application\data\exports\packs`.
3. `scrapper\scripts\ingest_multilingual_new_categories.py` -> writes both export directories during ingestion.

---

### 1.3 MongoDB Atlas Synchronization Infrastructure

#### Connection Settings & Configuration Files
Direct observation of `.env` files:
- `scrapper\.env` & `bhajan_scapper\.env`:
  ```ini
  STORAGE_BACKEND=mongo
  MONGODB_URI=mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net/bhaktivani?retryWrites=true&w=majority
  MONGODB_DB=bhaktivani
  BHAKTIVANI_CONTACT=you@example.com
  CSV_DIR=data/csv
  ```
- `server\.env`:
  ```ini
  PORT=6500
  MONGODB_URI=mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net/bhaktivani?retryWrites=true&w=majority
  MONGODB_DB=bhaktivani
  API_USERNAME=bhakt
  API_PASSWORD=vani123
  NODE_ENV=development
  ```
- `scrapper\atlas-credentials.env`:
  ```ini
  MONGODB_USERNAME="sunnysorare_db_user"
  MONGODB_PASSWORD="xcmSCUvCb58ppa7G"
  MONGODB_URI="mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net"
  ```

#### Live Atlas Database Verification
Running `C:\Users\sunny\bhajan_scapper\scrapper\venv\Scripts\python.exe scrapper\test_mongo.py` yielded:
```
MongoDB Atlas CONNECTED OK
Ping result: {'ok': 1}
Databases: ['bhaktivani', 'admin', 'local']
Collections: ['rightsRegister', 'raw_sources', 'forms', 'media_assets', 'contentVersions', 'occasions', 'deities', 'deities_v2', 'forms_v2', 'events', 'works_v2', 'works', 'occasions_v2']
Works count: 71
rightsRegister count: 71
raw_sources count: 45
forms count: 22
media_assets count: 32
contentVersions count: 1
occasions count: 36
deities count: 34
deities_v2 count: 34
forms_v2 count: 22
events count: 19
works_v2 count: 71
occasions_v2 count: 36
Done!
```

#### Sync Logic: `works` vs `works_v2`
1. **`works` Collection (V1 Master)**:
   - Synchronized by `scrapper\src\pipeline\export_to_mongo.py` and `scrapper\src\cli.py export-to-mongo`.
   - Upsert Key: `slug` (`UPSERT_KEYS["works"] = "slug"`).
   - Document structure: Full nested multilingual dictionaries (`title`, `deity`, `form`, `stanzas[].label`).
   - Operation: `ReplaceOne({"slug": key_val}, parsed_doc, upsert=True)` in batches of 500.

2. **`works_v2` Collection (V2 Canonical Romanized English)**:
   - Synchronized / Migrated by `scripts\migrate_works_v2.py`.
   - Transformation logic:
     - `title_en`: Derived from `raw_title.get("en") or raw_title.get("gujlish")`.
     - `stanzas[].label_en`: Derived from `raw_label.get("en") or raw_label.get("gujlish")`.
     - `stanzas[].text_en`: Canonical phonetic Roman/English representation extracted from `stanza.get("iast") or stanza.get("text")`.
     - Preserves `_id`, `slug`, `order`, `isRefrain`, `meaning`, `transliteratedBy`, `v1_id: doc["_id"]`.
   - Dropped and recreated from `works` (or bulk upserted).

3. **Runtime API Routing & Transliteration**:
   - `server\src\db.js` lines 64-73: `getCollectionName(baseName)` defaults `DB_VERSION` to `v2`, redirecting `works -> works_v2`, `deities -> deities_v2`, `forms -> forms_v2`, `occasions -> occasions_v2`.
   - `server\src\routes\works.js` lines 30-40: Dynamically transliterates `text_en` into Gujarati, Hindi/Devanagari, Tamil, Telugu, Bengali, Marathi, etc. via `server\src\services\transliterator.js` on-demand per API request.
   - Tested and verified: `node scripts\verify_v2_api.js` returned code 0 with all checks passing.

---

### 1.4 Test Suite & Audit Verification
1. **Scrapper Pytest Suite**:
   Executed `scrapper\venv\Scripts\python.exe -m pytest` inside `scrapper`:
   `97 passed in 22.14s` (including schema validation, copyright gate checks, pack generation tests, and author lookup).
2. **Localization Audit**:
   Executed `scrapper\venv\Scripts\python.exe scrapper\scripts\audit_localization.py`:
   `Total Deities: 34`, `Total Forms: 22`, `Works: 71` with 0 missing translations and 0 stanza issues.
3. **V2 API Endpoints**:
   Executed `node scripts/verify_v2_api.js`:
   Verified 22 forms, 34 deities, 36 occasions, and 71 works with on-demand transliteration.

---

## 2. Logic Chain

1. **Premise**: Ingestion requires updating registries (`works.csv` and `rightsRegister.csv`), exporting offline JSON packs, and syncing to MongoDB Atlas (`works` and `works_v2`).
2. **Observation 1.1** establishes that `scrapper\data\csv\works.csv` and `scrapper\data\csv\rightsRegister.csv` contain the complete 71-record dataset, matching the 71 documents currently in MongoDB Atlas (`works` and `works_v2`).
3. **Observation 1.1** also reveals that `application\data\csv\` contains an older 45-record version (dated 2026-10-25). Therefore, `scrapper\data\csv\` is the active authoritative master. Any new crawled records must be written to `scrapper\data\csv\` first, and mirrored to `application\data\csv\`.
4. **Observation 1.2** proves that offline export packs exist in both `scrapper\data\exports\packs` and `application\data\exports\packs`, with 35 JSON files (34 deities + D00 + `index.json`) representing all 71 works. Scripts like `enrich_all_data_localization.py` and `ingest_multilingual_new_categories.py` intentionally write to both directories to keep offline assets in sync.
5. **Observation 1.3** demonstrates that MongoDB Atlas uses a two-tier collection structure:
   - `works`: stores the raw multilingual dictionary records from `works.csv`.
   - `works_v2`: stores canonical Romanized English documents (`title_en`, `text_en`) derived from `works.stanzas[].iast`.
   - `server\src\db.js` points production queries to `works_v2` and on-demand transliterates content into 8 Indian languages + English via `transliterator.js`.
6. **Conclusion**: To ingest a new category across multiple deities without breaking existing integrity:
   - Content crawled via Crawl4AI must produce Gujarati Unicode text and IAST phonetic transliteration.
   - Public domain compliance is strictly enforced: `stanzas[].meaning` must be `null`, author death year <= 1965 or classical antiquity.
   - Records must be appended to `scrapper\data\csv\works.csv` (16 columns) and `rightsRegister.csv` (11 columns), then copied to `application\data\csv\`.
   - Packs must be re-exported into both export directories via `scrapper\src\pipeline\packs.py` or `enrich_all_data_localization.py`.
   - Records must be upserted into MongoDB Atlas `works` (via `export_to_mongo.py`) and transformed into `works_v2` (via `migrate_works_v2.py`).

---

## 3. Caveats

1. **CSV Field Size Limit**: When reading or writing `works.csv` with Python's built-in `csv` module, `csv.field_size_limit(2**31 - 1)` must be called. Without this, parsing will fail with `_csv.Error: field larger than field limit (131072)`.
2. **Registry Desynchronization in `application\`**: `application\data\csv\works.csv` and `application\data\csv\rightsRegister.csv` currently lag behind `scrapper\data\csv\` (45 works vs 71 works). The pipeline should copy updated master CSVs from `scrapper\data\csv\` to `application\data\csv\` to maintain consistency.
3. **Meaning Field Nullability**: In `works.csv`, `meaning` in stanzas must strictly remain `null`. The copyright gate (`gate.py`, lines 54-65) explicitly rejects any candidate where `meaning` is populated, to avoid infringing on contemporary translations or commentaries.
4. **V2 Migration Dependency**: Simply syncing `works` does not update `works_v2`. Running `python scripts/migrate_works_v2.py` is required to project updates into `works_v2` for the live API.
5. **Node.js Server Database Name**: `server/src/db.js` uses `MONGODB_DB || 'bhaktivani'`, and `scripts/migrate_works_v2.py` hardcodes `bhaktivani`. All pipeline scripts should target `bhaktivani`.

---

## 4. Conclusion

The repository possesses a well-structured, dual-collection pipeline for devotional text processing and delivery. The operational blueprints for the pipeline are:

### Summary of Pipeline Structure

```
Raw Crawled Source (Crawl4AI)
          │
          ▼
   Text Extraction (Gujarati + IAST Transliteration)
          │
          ▼
   Registries (works.csv [16 cols] & rightsRegister.csv [11 cols])
          │
          ├──► Offline Packs (scrapper & application data/exports/packs/*.json)
          │
          ▼
   MongoDB Atlas V1 (`works` collection, 71 docs)
          │
          ▼
   MongoDB Atlas V2 (`works_v2` collection, 71 docs)
          │
          ▼
   Bhakti Vani API (server/src/routes/works.js with on-demand transliteration)
```

---

## 5. Verification Method

To independently verify all findings and test pipeline health, execute the following commands in PowerShell from the project root:

### 1. Verify Active Master Registries Row Count & Schemas
```powershell
python -c "import csv; csv.field_size_limit(2**31-1); f1=open('scrapper/data/csv/works.csv', encoding='utf-8'); f2=open('scrapper/data/csv/rightsRegister.csv', encoding='utf-8'); r1=list(csv.DictReader(f1)); r2=list(csv.DictReader(f2)); print(f'works.csv: {len(r1)} works, cols: {len(r1[0])}'); print(f'rightsRegister.csv: {len(r2)} rights, cols: {len(r2[0])}'); assert len(r1)==71 and len(r2)==71"
```
*Expected Result*: `works.csv: 71 works, cols: 16`, `rightsRegister.csv: 71 rights, cols: 11`.

### 2. Verify Scrapper Unit Test Suite
```powershell
cd C:\Users\sunny\bhajan_scapper\scrapper
.\venv\Scripts\python.exe -m pytest
```
*Expected Result*: `97 passed in ~22s`.

### 3. Verify Offline Pack Files and Manifest
```powershell
python -c "import json; idx1=json.load(open('scrapper/data/exports/packs/index.json', encoding='utf-8')); idx2=json.load(open('application/data/exports/packs/index.json', encoding='utf-8')); print(f'scrapper packs: {idx1[\"totalWorks\"]} works across {idx1[\"totalDeities\"]} deities'); print(f'app packs: {idx2[\"totalWorks\"]} works across {idx2[\"totalDeities\"]} deities'); assert idx1['totalWorks']==71 and idx2['totalWorks']==71"
```
*Expected Result*: Both index files report 71 works across 34 deities.

### 4. Verify MongoDB Atlas Live Connectivity & Collection Counts
```powershell
C:\Users\sunny\bhajan_scapper\scrapper\venv\Scripts\python.exe C:\Users\sunny\bhajan_scapper\scrapper\test_mongo.py
```
*Expected Result*: Connects successfully; reports 71 documents in `works` and 71 documents in `works_v2`.

### 5. Verify V2 API & On-Demand Transliteration Endpoints
```powershell
node C:\Users\sunny\bhajan_scapper\scripts\verify_v2_api.js
```
*Expected Result*: `ALL V2 API ENDPOINT TESTS PASSED CLEANLY!`.
