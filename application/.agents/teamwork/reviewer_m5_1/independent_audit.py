# -*- coding: utf-8 -*-
import csv
import json
import re
from pathlib import Path
from collections import Counter

csv.field_size_limit(2**31 - 1)

APP_ROOT = Path(r"C:\Users\sunny\bhajan_scapper\application")
WORKS_CSV = APP_ROOT / "data" / "csv" / "works.csv"
RIGHTS_CSV = APP_ROOT / "data" / "csv" / "rightsRegister.csv"
PACKS_DIR = APP_ROOT / "data" / "exports" / "packs"
DEITIES_TAX = APP_ROOT / "data" / "taxonomy" / "deities.json"
FORMS_TAX = APP_ROOT / "data" / "taxonomy" / "forms.json"

print("==================================================")
print("INDEPENDENT AUDIT BY REVIEWER 1")
print("==================================================")

# 1. Taxonomies
with open(DEITIES_TAX, "r", encoding="utf-8") as f:
    deities_tax = json.load(f)
with open(FORMS_TAX, "r", encoding="utf-8") as f:
    forms_tax = json.load(f)

deity_ids_tax = {d["id"]: d for d in deities_tax}
print(f"Taxonomy Deities: {len(deity_ids_tax)}")
form_ids_tax = {f["id"]: f for f in forms_tax}
print(f"Taxonomy Forms: {len(form_ids_tax)}")

# 2. Works CSV
with open(WORKS_CSV, "r", encoding="utf-8") as f:
    reader = csv.DictReader(f)
    works_fields = reader.fieldnames
    works_rows = list(reader)

print(f"\nWorks CSV: {len(works_rows)} records, {len(works_fields)} columns")
print(f"Works fields: {works_fields}")

# 3. Rights CSV
with open(RIGHTS_CSV, "r", encoding="utf-8") as f:
    reader = csv.DictReader(f)
    rights_fields = reader.fieldnames
    rights_rows = list(reader)

print(f"\nRights CSV: {len(rights_rows)} records, {len(rights_fields)} columns")
print(f"Rights fields: {rights_fields}")

# Form/Category distribution in works.csv
forms_in_works = Counter(w["formId"] for w in works_rows)
print(f"\nForms in works.csv: {dict(forms_in_works)}")

# Deity distribution in works.csv
deities_in_works = Counter(w["deityId"] for w in works_rows)
print(f"\nDeities with works in works.csv: {len(deities_in_works)} deities represented")
zero_record_deities = [d_id for d_id in deity_ids_tax if deities_in_works[d_id] == 0]
print(f"Deities with 0 records: {len(zero_record_deities)} -> {zero_record_deities}")

# Check newly ingested stotras vs baseline
new_stotras = [w for w in works_rows if w["formId"] == "stotra"]
print(f"Total stotras: {len(new_stotras)}")

# Check meaning field in stanzas
meaning_violations = []
iast_missing = []
text_missing = []
stanzas_total = 0

for w in works_rows:
    slug = w["slug"]
    stanzas_raw = w["stanzas"]
    stanzas = json.loads(stanzas_raw) if stanzas_raw else []
    stanzas_total += len(stanzas)
    for s in stanzas:
        if s.get("meaning") is not None:
            meaning_violations.append((slug, s.get("order"), s.get("meaning")))
        if not s.get("iast") or not s.get("iast").strip():
            iast_missing.append((slug, s.get("order")))
        if not s.get("text") or not s.get("text").strip():
            text_missing.append((slug, s.get("order")))

print(f"\nTotal stanzas across all works: {stanzas_total}")
print(f"Meaning violations (meaning != None): {len(meaning_violations)}")
if meaning_violations:
    print(f"  Sample violations: {meaning_violations[:5]}")
print(f"Missing IAST: {len(iast_missing)}")
if iast_missing:
    print(f"  Sample missing: {iast_missing[:5]}")
print(f"Missing Gujarati text: {len(text_missing)}")

# 4. Rights Register analysis
rights_by_slug = {r["workSlug"]: r for r in rights_rows}
works_slugs = set(w["slug"] for w in works_rows)
rights_slugs = set(r["workSlug"] for r in rights_rows)

print(f"\nWorks without rights: {len(works_slugs - rights_slugs)}")
print(f"Rights without works: {len(rights_slugs - works_slugs)}")

licences = Counter(r.get("licence") for r in rights_rows)
print(f"Licences in rightsRegister: {dict(licences)}")

# Check public domain rationales
pd_rationale_issues = []
for r in rights_rows:
    slug = r.get("workSlug")
    dy = r.get("authorDeathYear", "").strip()
    dyn = r.get("deathYearNote", "").strip()
    if not dyn:
        pd_rationale_issues.append((slug, "Missing deathYearNote"))
    elif len(dyn) < 10:
        pd_rationale_issues.append((slug, f"Too short deathYearNote: {dyn}"))

print(f"PD rationale issues: {len(pd_rationale_issues)}")
if pd_rationale_issues:
    print(f"  Sample issues: {pd_rationale_issues[:5]}")

# 5. Offline Packs analysis
pack_files = list(PACKS_DIR.glob("*.json"))
print(f"\nOffline pack files in {PACKS_DIR}: {len(pack_files)}")

index_file = PACKS_DIR / "index.json"
if index_file.exists():
    with open(index_file, "r", encoding="utf-8") as f:
        idx_data = json.load(f)
    print(f"index.json totalDeities: {idx_data.get('totalDeities')}, totalWorks: {idx_data.get('totalWorks')}, packs count: {len(idx_data.get('packs', []))}")
else:
    print("ERROR: index.json does not exist!")

pack_deities = [p.stem for p in pack_files if p.stem != "index"]
missing_packs = set(deity_ids_tax.keys()) - set(pack_deities)
print(f"Missing deity packs: {len(missing_packs)} -> {missing_packs}")

pack_meaning_violations = 0
pack_iast_missing = 0
pack_total_works = 0

for p in pack_files:
    if p.stem == "index":
        continue
    with open(p, "r", encoding="utf-8") as f:
        p_data = json.load(f)
    p_works = p_data.get("works", [])
    pack_total_works += len(p_works)
    for w in p_works:
        for s in w.get("stanzas", []):
            if s.get("meaning") is not None:
                pack_meaning_violations += 1
            if not s.get("iast") or not s.get("iast").strip():
                pack_iast_missing += 1

print(f"Total works across all packs: {pack_total_works}")
print(f"Pack stanzas with meaning != None: {pack_meaning_violations}")
print(f"Pack stanzas with missing IAST: {pack_iast_missing}")
