# AGENTS.md — ANVAY Data Pipeline

Instructions for the coding agent (opencode). Read this whole file before doing any task. Follow it in order. When a rule says STOP, stop and ask the human.

---

## 1. Project goal

Build the **backend data layer** for ANVAY, a lyrics-first Gujarati/English devotional app.

Priority order: **data first**, then API. We collect only **open, public-domain or openly licensed** devotional text, classify it, store it in **MongoDB**, and generate offline packs.

This is a sacred-text project. Accuracy and rights matter more than speed or volume. Fewer, verified works beat many uncertain ones.

---

## 2. Hard rules (never break)

1. **Copyright gate.** A work may be published only if ALL pass:
   - Author died in **1965 or earlier**, or the work is traditional/anonymous and first published 60+ years ago.
   - Source licence is public domain, CC0, CC BY, or CC BY-SA, and is recorded.
   - No modern translation, commentary, notes, or audio is copied with it.
   - Provenance is logged (source URL, retrieval date, revision/edition ID).
   - A human reviewer has signed off.
   If any check is unclear, status stays `pending`. Never publish "probably fine".
2. **Never scrape** commercial lyrics sites, Gita Press / ISKCON / Swaminarayan commentary, YouTube lyrics or captions, streaming audio, or app-store bhajan apps.
3. **Never invent** verse text, author names, death years, licences, or meanings. If data is missing, leave it `null` and flag it.
4. **Never write meanings (bhavarth) yourself** for publication. `stanzas[].meaning` stays `null` until a human scholar supplies it.
5. **Never edit `raw_sources` records.** They are evidence. Append only.
6. **Never bypass** robots.txt, logins, paywalls, rate limits, or CAPTCHAs.
7. **Never commit secrets (Strict Obfuscation Rule).** Never commit database connection strings, passwords, API keys (e.g. Sarvam AI, OpenAI), or tokens in any code, comment, scratch script, or markdown. Always load from environment variables / git-ignored `.env`. In `.env.example` or docs, use explicit placeholders like `<DB_PASSWORD>`. See `.agents/rules/secrets-and-credentials.md`.
8. Do not legally interpret anything. Record facts and flag doubts. Legal decisions belong to the human.

STOP and ask the human when: licence is unclear, author death year is missing or disputed, two deities match with similar confidence, a page mixes verse with commentary, or a source's terms forbid automated access.

---

## 3. Labeling rule (applies everywhere)

Every label is stored in two forms: **Gujarati script** and **Gujlish** (Gujarati written in English letters, NOT an English translation).

Example: `{ "gu": "હનુમાન ચાલીસા", "gujlish": "Hanuman Chalisa" }`

- Use one fixed Gujlish spelling per label (always "Mataji", never "Mataaji").
- Auto-transliteration is only a first guess. Prefer the hand-maintained dictionary in `data/taxonomy/`.
- A label missing either `gu` or `gujlish` is a validation error.

---

## 4. Classification (exactly three facets, in this order)

1. **Deity** (દેવ / Dev) — one primary deity per work, optional secondary.
2. **Occasion / Time** (સમય-પ્રસંગ / Samay-Prasang) — zero or more tags.
3. **Form / Genre** (પ્રકાર / Prakar) — exactly one per work.

Do not add other facets. Language is a display rule, not a facet.

### 4.1 Deity IDs

| ID | gu / gujlish | ID | gu / gujlish |
|---|---|---|---|
| D01 | ગણેશ / Ganesh | D10 | ગાયત્રી / Gayatri |
| D02 | શિવ / Shiv | D11 | સૂર્ય / Surya |
| D03 | વિષ્ણુ / Vishnu | D12 | શનિદેવ / Shanidev |
| D04 | રામ / Ram | D13 | દત્તાત્રેય / Dattatreya |
| D05 | કૃષ્ણ / Krishna | D14 | સાંઈબાબા / Sai Baba |
| D06 | હનુમાન / Hanuman | D15 | સ્વામિનારાયણ / Swaminarayan |
| D07 | માતાજી / Mataji | D16 | સંત-ગુરુ / Sant-Guru |
| D08 | લક્ષ્મી / Lakshmi | D17 | નવગ્રહ / Navgrah (later phase) |
| D09 | સરસ્વતી / Saraswati | | |

Sub-level (`parentId`) examples: Mataji → Ambaji, Bahucharaji, Khodiyar, Chamunda, Mahakali, Meldi, Durga. Krishna → Dwarkadhish, Shrinathji, Balkrishna. Shiv → Somnath, Nageshwar. Full list lives in `data/taxonomy/deities.json`.

### 4.2 Occasion groups

- **દિવસનો સમય / Divas no Samay:** Prabhat, Bapor, Sandhya, Ratri
- **વાર / Var:** Somvar, Mangalvar, Budhvar, Guruvar, Shukravar, Shanivar, Ravivar
- **તિથિ / Tithi:** Ekadashi, Punam, Amas, Chaturthi, Pradosh
- **માસ / Maas:** Shravan Maas, Kartak, Adhik Maas
- **તહેવાર / Tahevar:** Navratri, Diwali, Janmashtami, Mahashivratri, Ganesh Chaturthi, Ramnavmi, Hanuman Jayanti, Sharad Punam, Guru Purnima, Uttarayan, Dashera, Dhanteras, Jalaram Jayanti
- **પ્રસંગ / Prasang:** Lagna, Grahpravesh, Navu Kaam, Satyanarayan Katha

Default weekday hints (reviewer must confirm): Somvar→Shiv, Mangalvar→Hanuman, Budhvar→Ganesh, Guruvar→Vishnu/Dattatreya/Sai, Shukravar→Mataji/Lakshmi, Shanivar→Hanuman/Shanidev, Ravivar→Surya.

### 4.3 Forms

Aarti, Stotra, Chalisa, Bhajan, Prabhatiya, Garba, Garbi, Raas, Dhol, Halarda, Thaal, Kirtan, Dhun, Mantra, Stuti, Kavach, Ashtak, Sahasranam, Vrat Katha. Each with `gu` + `gujlish` in `data/taxonomy/forms.json`.

---

## 5. Repository layout

```
/
├── AGENTS.md
├── .env.example
├── README.md
├── pyproject.toml / requirements.txt
├── config/
│   └── sources.yaml            # source_registry seed: name, licence, termsUrl, tier, allowed
├── data/
│   ├── taxonomy/               # deities.json, occasions.json, forms.json, keywords.json
│   ├── seed/                   # catalog.csv (approved target works)
│   └── exports/                # generated packs (git-ignored or release artifacts)
├── schemas/                    # $jsonSchema validators for each collection
├── src/
│   ├── common/                 # http client, db, logging, normalize, transliterate
│   ├── sources/                # wikidata.py, wikisource.py, internet_archive.py, html_fallback.py
│   ├── pipeline/               # parse.py, classify.py, gate.py, publish.py, packs.py
│   └── cli.py
├── tests/
└── logs/                       # fetch logs (git-ignored)
```

Create this structure first. Keep modules small and single-purpose.

---

## 6. Tech stack

- Python 3.11+
- `requests`, `beautifulsoup4`, `pymongo`, `internetarchive`, `indic-transliteration`, `pyyaml`, `jsonschema`, `pytest`
- MongoDB (local or Atlas free tier). Connection string only from `MONGODB_URI` env var.
- Check current library and free-tier limits before depending on them. Do not assume.

---

## 7. MongoDB collections

| Collection | Purpose |
|---|---|
| `source_registry` | One record per source: name, licence, termsUrl, robotsChecked, tier, allowed |
| `raw_sources` | Untouched fetched content + provenance + hash (append-only) |
| `candidate_works` | Parsed and tagged, not yet approved; holds `gate` results and `reviewState` |
| `works` | Published works (stanzas embedded) |
| `deities`, `occasions`, `forms` | Taxonomy with `gu` + `gujlish` names |
| `authors` | Name, deathYear, wikidataId, notes |
| `rightsRegister` | Proof per work: sourceUrl, licence, authorDeathYear, proofLink, checkedBy, checkedOn |
| `contentVersions` | Version number, date, change list |
| `audio`, `collections` | Later phase |

### 7.1 `works` document shape

```json
{
  "_id": "...", "slug": "hanuman-chalisa",
  "title": { "gu": "", "gujlish": "" },
  "deityId": "D06", "deity": { "gu": "", "gujlish": "" },
  "formId": "chalisa", "form": { "gu": "", "gujlish": "" },
  "occasionIds": ["var-mangal", "var-shani"],
  "authorId": "", "language": "gu|sa|hi|awadhi",
  "durationMin": null,
  "status": "public_domain",
  "version": 1,
  "stanzas": [
    { "order": 1, "label": { "gu": "", "gujlish": "" },
      "text": "", "iast": "", "meaning": null, "isRefrain": false }
  ]
}
```

Rules: embed stanzas; reference taxonomy by ID but denormalize display names; unique `slug`; text in Unicode NFC; enforce `$jsonSchema`; `status` enum = `public_domain | permission_granted | own_content | licensed | pending | blocked`; only the first four are publishable.

Indexes: unique `slug`; `{status, deityId, formId}`; multikey `occasionIds`; `{deityId, occasionIds}`.

### 7.2 `reviewState` flow

`fetched → parsed → tagged → gate_passed → approved → published`, or `rejected` / `blocked` at any step with a stored reason.

---

## 8. Source rules

Preference order: **bulk dump → official API → polite HTML scraping (last resort).**

| Tier | Source | Use |
|---|---|---|
| 1 | Wikidata (CC0) | Authors, death years, entities |
| 1 | Wikisource gu/sa/hi | Verse text of public-domain works (keep CC BY-SA attribution) |
| 1 | Wikimedia Commons | Only files explicitly marked PD/CC0 |
| 2 | Internet Archive / Digital Library of India | Pre-1965 books; verify rights per item |
| 2 | GRETIL, Sanskrit Documents | Only files with clear terms |
| 3 | data.gov.in | Holiday/festival dates |

MVP uses **tier 1 only**. Tier 2 only after item-level check. Anything not listed is not allowed until the human adds it to `config/sources.yaml`.

Before using any new source: read its terms, check robots.txt, record both in `source_registry`. If disallowed, do not fetch.

### 8.1 HTTP behavior (mandatory)

- One shared session with User-Agent `BhaktiVaniBot/0.1 (contact: <from env>)`.
- Throttle to at most 1 request/second. Use `maxlag` for Wikimedia APIs.
- Exponential backoff on 429/5xx; stop after N retries.
- Cache by URL + content hash; never re-fetch unchanged content.
- Log every request: URL, time, status, licence, revision ID.

---

## 9. Pipeline (implement in this order)

### Step 1: Foundations
- Create the repo layout, `requirements.txt`, `.env.example`, logging, DB connection helper.
- Write `$jsonSchema` validators in `schemas/` and apply them on collection creation.
- **Done when:** `pytest` runs, DB connects, validators reject a bad sample document.

### Step 2: Seed taxonomy
- Write `data/taxonomy/*.json` from Section 4 with `gu` + `gujlish` on every label.
- Write `cli.py seed-taxonomy` to load them idempotently.
- Write `keywords.json` (Gujarati + Gujlish keywords per deity and form) for auto-tagging.
- **Done when:** taxonomy collections load, every label passes the dual-label validator.

### Step 3: Source registry
- Write `config/sources.yaml` for tier 1 sources with licence + terms URL.
- `cli.py check-sources` fetches and tests robots.txt; sets `robotsChecked`.
- **Done when:** each tier 1 source has a registry record. STOP if any source's terms forbid automated access.

### Step 4: Authors (Wikidata)
- `cli.py fetch-authors` searches Wikidata, stores candidate matches, stores `deathYear` (P570) and `wikidataId`.
- Never auto-select an ambiguous match. Mark `needsReview`.
- Missing death year → author flagged, their works stay `pending`.

### Step 5: Fetch raw
- `cli.py fetch wikisource --category <name>` or `--title <name>` pulls pages via the MediaWiki API (prefer dumps for bulk).
- Save to `raw_sources` with url, revisionId, contributors, licence, attribution, hash.
- **Start with 3 works end to end before scaling.**

### Step 6: Parse
- Normalize (Unicode NFC, whitespace, consistent danda marks `।` `॥`).
- Strip templates, translation, commentary, nav and footers. If verse cannot be cleanly separated, mark `rejected: mixed-content` and move on.
- Split into stanzas using blank lines or numbered danda markers.
- Generate `iast` with `indic-transliteration`. Generate a first-guess `gujlish` title; flag it `needsLabelReview`.
- Save as `candidate_works` with `meaning: null`.

### Step 7: Classify
- Deity and form by keyword rules. Occasion from weekday defaults.
- Store a `confidence` and `reasons`. Ambiguity (two deities) → `low-confidence`, STOP-and-flag for the reviewer.

### Step 8: Gate
- `gate.py` computes the five checks from Section 2 and writes results onto the candidate.
- `reviewed` is set only by a human (via CLI approval command or editing the review file). The agent must never set `reviewed: true` itself.

### Step 9: Publish
- `cli.py publish` copies a candidate into `works` and writes `rightsRegister` only if **every gate field is true**. It must refuse otherwise.
- Bump `contentVersions`.

### Step 10: Packs
- `cli.py build-packs` generates per-deity JSON packs from published works with `status` in the publishable set.
- Packs must never contain `pending`, `blocked`, or unreviewed works.

### Step 11: Takedown
- `cli.py block <slug> --reason "..."` sets `status: blocked`, logs reason and date, bumps content version, rebuilds packs.

---

## 10. Review queue

Provide `cli.py review-export` that writes pending candidates to a CSV/Markdown file for humans: slug, titles, deity/form/occasion guesses with confidence, source URL, licence, author death year, gate results. Provide `cli.py review-import` to apply human decisions. The human decides; the agent only records.

---

## 11. Coding standards

- Type hints, docstrings, small functions, no global state.
- Every CLI command is idempotent and supports `--dry-run`.
- Fail loudly on validation errors; never silently skip.
- Unit tests for: normalization, stanza splitting, classifier, gate logic, publish refusal.
- Test with small fixtures stored in `tests/fixtures/` (use public-domain sample text only).
- No network calls inside unit tests; mock them.
- Keep commits small, with messages like `feat(parse): split stanzas by danda markers`.

---

## 12. Definition of done (per phase)

A phase is done only when: code runs, tests pass, dry-run output was shown to the human, and anything uncertain is listed under "Open questions" in the final message. Do not start the next phase until the human confirms.

## 13. How to report back

After each step, reply with:
1. What was built (files created/changed).
2. Commands to run it.
3. Sample output (3 records max).
4. **Open questions / flags** (licence doubts, ambiguous classification, missing data).
5. Next step proposed.

## 14. Out of scope for now

User accounts, bookmarks, notes, japa sync, audio ingestion, commercial audio, images of deities, mobile app UI. Do not start these unless the human asks.