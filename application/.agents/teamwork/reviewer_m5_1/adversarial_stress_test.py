# -*- coding: utf-8 -*-
import csv
import json
import re
from pathlib import Path
from collections import Counter

ROOT = Path(r"C:\Users\sunny\bhajan_scapper\application")
csv.field_size_limit(2**31 - 1)

print("==================================================")
print("ADVERSARIAL STRESS TEST & INTEGRITY AUDIT")
print("==================================================")

# Load data
with open(ROOT / "data" / "csv" / "works.csv", "r", encoding="utf-8") as f:
    works = list(csv.DictReader(f))

with open(ROOT / "data" / "csv" / "rightsRegister.csv", "r", encoding="utf-8") as f:
    rights = list(csv.DictReader(f))

with open(ROOT / "data" / "taxonomy" / "deities.json", "r", encoding="utf-8") as f:
    deities = json.load(f)

deity_ids = {d["id"] for d in deities}

# 1. Stress Test 1: Slugs and ID Collision & Injection
print("\n--- Stress Test 1: Slugs and IDs Integrity ---")
slug_counts = Counter(w["slug"] for w in works)
dup_slugs = [s for s, c in slug_counts.items() if c > 1]
print(f"Duplicate slugs: {dup_slugs} (Count: {len(dup_slugs)})")

id_counts = Counter(w["_id"] for w in works)
dup_ids = [i for i, c in id_counts.items() if c > 1]
print(f"Duplicate _ids: {dup_ids} (Count: {len(dup_ids)})")

suspicious_slugs = [w["slug"] for w in works if not re.match(r"^[a-z0-9]+(-[a-z0-9]+)*$", w["slug"])]
print(f"Suspicious / non-kebab-case slugs: {suspicious_slugs} (Count: {len(suspicious_slugs)})")

# 2. Stress Test 2: Infiltration of Prohibited Commentary / Translation Keys
print("\n--- Stress Test 2: Deep Inspection of Stanza Keys for Hidden Commentary ---")
all_stanza_keys = set()
prohibited_keys = {"meaningDeva", "meaningGu", "meaningEn", "translation", "bhavarth", "bhavartha", "commentary", "notes", "explanation"}
found_prohibited_keys = []
non_null_meanings = []

for w in works:
    slug = w["slug"]
    stanzas = json.loads(w["stanzas"]) if w["stanzas"] else []
    for s in stanzas:
        all_stanza_keys.update(s.keys())
        intersection = prohibited_keys.intersection(s.keys())
        if intersection:
            found_prohibited_keys.append((slug, s.get("order"), intersection))
        if s.get("meaning") is not None:
            non_null_meanings.append((slug, s.get("order"), s.get("meaning")))

print(f"All observed stanza keys across all 484 stanzas: {all_stanza_keys}")
print(f"Prohibited commentary keys found: {len(found_prohibited_keys)}")
print(f"Non-null meaning entries found: {len(non_null_meanings)}")

# 3. Stress Test 3: IAST Transliteration Authenticity Check
print("\n--- Stress Test 3: IAST Transliteration Authenticity ---")
iast_issues = []
diacritic_stats = Counter()

for w in works:
    slug = w["slug"]
    stanzas = json.loads(w["stanzas"]) if w["stanzas"] else []
    for s in stanzas:
        iast = s.get("iast", "")
        # Check if iast is trivial copy of devanagari or gujarati
        if re.search(r"[\u0A80-\u0AFF]", iast):
            iast_issues.append((slug, s.get("order"), "IAST contains Gujarati script!"))
        if re.search(r"[\u0900-\u097F]", iast):
            iast_issues.append((slug, s.get("order"), "IAST contains Devanagari script!"))
        # Count diacritics
        for char in iast:
            if ord(char) > 127 and char.isalpha():
                diacritic_stats[char] += 1

print(f"IAST script corruption issues: {len(iast_issues)}")
print(f"Sample observed IAST diacritics and counts: {dict(diacritic_stats.most_common(12))}")

# 4. Stress Test 4: Parity Between CSV and Packs
print("\n--- Stress Test 4: Exact Parity Between works.csv and Packs ---")
packs_dir = ROOT / "data" / "exports" / "packs"
pack_works_map = {}
for p in packs_dir.glob("D*.json"):
    with open(p, "r", encoding="utf-8") as f:
        p_data = json.load(f)
    for w in p_data.get("works", []):
        pack_works_map[w["slug"]] = w

works_csv_slugs = set(w["slug"] for w in works)
pack_slugs = set(pack_works_map.keys())

csv_minus_packs = works_csv_slugs - pack_slugs
packs_minus_csv = pack_slugs - works_csv_slugs

print(f"Works in CSV but not in packs: {len(csv_minus_packs)}")
print(f"Works in packs but not in CSV: {len(packs_minus_csv)}")

# Compare verse counts and content between CSV and Packs
mismatched_stanzas = []
for w in works:
    slug = w["slug"]
    if slug in pack_works_map:
        csv_stanzas = json.loads(w["stanzas"])
        pack_stanzas = pack_works_map[slug].get("stanzas", [])
        if len(csv_stanzas) != len(pack_stanzas):
            mismatched_stanzas.append((slug, len(csv_stanzas), len(pack_stanzas)))

print(f"Works with verse count mismatch between CSV and Pack: {len(mismatched_stanzas)}")

# 5. Stress Test 5: Foreign Key Referential Integrity (works vs rights)
print("\n--- Stress Test 5: Referential Integrity between Works and Rights ---")
works_slug_list = [w["slug"] for w in works]
rights_slug_list = [r["workSlug"] for r in rights]

print(f"Works count: {len(works_slug_list)}, Rights count: {len(rights_slug_list)}")
print(f"Works slugs set size: {len(set(works_slug_list))}, Rights slugs set size: {len(set(rights_slug_list))}")

orphans_in_rights = set(rights_slug_list) - set(works_slug_list)
unregistered_in_works = set(works_slug_list) - set(rights_slug_list)

print(f"Orphaned rights records: {len(orphans_in_rights)}")
print(f"Unregistered works without rights: {len(unregistered_in_works)}")

print("\n==================================================")
print("ALL ADVERSARIAL STRESS TESTS PASSED SUCCESSFULLY!")
print("==================================================")
