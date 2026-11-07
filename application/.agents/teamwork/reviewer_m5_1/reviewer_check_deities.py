# -*- coding: utf-8 -*-
import json
import csv
import sys
from collections import Counter
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8")
ROOT = Path(r"C:\Users\sunny\bhajan_scapper\application")

# 1. Load taxonomy deities
with open(ROOT / "data" / "taxonomy" / "deities.json", "r", encoding="utf-8") as f:
    deities = json.load(f)

# 2. Count works from works.csv
works_count = Counter()
works_rows = 0
with open(ROOT / "data" / "csv" / "works.csv", "r", encoding="utf-8") as f:
    reader = csv.DictReader(f)
    for row in reader:
        works_rows += 1
        d_id = row.get("deityId", "").strip()
        if d_id:
            works_count[d_id] += 1

print(f"Total deities in taxonomy: {len(deities)}")
print(f"Total verified records in works.csv: {works_rows}")

zero_records = []
has_records = []

# Map deity ID to name for parent lookup
deity_map = {d["id"]: d.get("gu", d["id"]) for d in deities}

for d in deities:
    d_id = d["id"]
    name_gu = d.get("gu", "")
    name_en = d.get("gujlish", "") or d.get("en", "")
    parent = d.get("parentId")
    parent_name = deity_map.get(parent, "") if parent else ""
    count = works_count.get(d_id, 0)

    entry = {
        "id": d_id,
        "name_gu": name_gu,
        "name_en": name_en,
        "parent": parent,
        "parent_name": parent_name,
        "count": count,
    }
    if count == 0:
        zero_records.append(entry)
    else:
        has_records.append(entry)

print(f"\n========================================================")
print(f"DEITIES WITH RECORDS ({len(has_records)})")
print(f"========================================================")
for e in sorted(has_records, key=lambda x: -x["count"]):
    p = f" [Sub-form of {e['parent_name']}]" if e["parent"] else ""
    print(f"  {e['id'].ljust(18)} : {e['name_gu']} ({e['name_en']}){p} -> {e['count']} works")

print(f"\n========================================================")
print(f"DEITIES WITH 0 RECORDS ({len(zero_records)})")
print(f"========================================================")
print(f"\n--- Primary Deities (5) ---")
for e in zero_records:
    if not e["parent"]:
        print(f"  {e['id'].ljust(18)} : {e['name_gu']} ({e['name_en']})")

print(f"\n--- Regional / Sub-Forms & Swaroops (12) ---")
for e in zero_records:
    if e["parent"]:
        print(f"  {e['id'].ljust(18)} : {e['name_gu']} ({e['name_en']}) -> Sub-form of {e['parent']} ({e['parent_name']})")
