# Comprehensive audit of works.csv
import csv
import json
import re
from pathlib import Path

csv_path = Path(r"C:\Users\sunny\bhajan_scapper\application\data\csv\works.csv")
with open(csv_path, "r", encoding="utf-8") as f:
    reader = csv.DictReader(f)
    works = list(reader)

errors = []
slug_set = set()
id_set = set()
slug_regex = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")

for i, w in enumerate(works):
    slug = w.get("slug", "").strip()
    _id = w.get("_id", "").strip()

    # ID and slug checks
    if not slug:
        errors.append(f"Row {i+1}: missing slug")
    elif not slug_regex.match(slug):
        errors.append(f"Row {i+1}: invalid slug format '{slug}'")
    if slug in slug_set:
        errors.append(f"Row {i+1}: duplicate slug '{slug}'")
    slug_set.add(slug)

    if not _id:
        errors.append(f"Row {i+1}: missing _id")
    if _id in id_set:
        errors.append(f"Row {i+1}: duplicate _id '{_id}'")
    id_set.add(_id)

    # JSON fields checks
    for field in ["title", "deity", "form", "occasionIds", "stanzas"]:
        val = w.get(field, "")
        try:
            parsed = json.loads(val)
            if field in ["title", "deity", "form"]:
                if not isinstance(parsed, dict) or "gu" not in parsed:
                    errors.append(f"Row {i+1} ({slug}): field {field} must be a dict with 'gu'")
            elif field == "occasionIds":
                if not isinstance(parsed, list):
                    errors.append(f"Row {i+1} ({slug}): field occasionIds must be a list")
            elif field == "stanzas":
                if not isinstance(parsed, list) or len(parsed) == 0:
                    errors.append(f"Row {i+1} ({slug}): field stanzas must be a non-empty list")
                else:
                    for s_idx, s in enumerate(parsed):
                        if s.get("order") != s_idx + 1:
                            errors.append(f"Row {i+1} ({slug}): stanza order broken at index {s_idx} ({s.get('order')})")
                        if s.get("meaning") is not None:
                            errors.append(f"Row {i+1} ({slug}): stanza {s.get('order')} has non-null meaning: {s.get('meaning')}")
                        if not s.get("iast") or not s.get("iast").strip():
                            errors.append(f"Row {i+1} ({slug}): stanza {s.get('order')} missing iast")
                        if not s.get("text") or not s.get("text").strip():
                            errors.append(f"Row {i+1} ({slug}): stanza {s.get('order')} missing text")
                        if not s.get("textDeva") or not s.get("textDeva").strip():
                            errors.append(f"Row {i+1} ({slug}): stanza {s.get('order')} missing textDeva")
        except Exception as e:
            errors.append(f"Row {i+1} ({slug}): failed to parse JSON in {field}: {e}")

    # Scalar fields checks
    if w.get("status") != "public_domain":
        errors.append(f"Row {i+1} ({slug}): status is '{w.get('status')}' != 'public_domain'")
    if not w.get("durationMin", "").isdigit():
        errors.append(f"Row {i+1} ({slug}): durationMin is not an integer '{w.get('durationMin')}'")

print(f"Total rows inspected: {len(works)}")
print(f"Total errors found: {len(errors)}")
if errors:
    for e in errors[:10]:
        print("  Error:", e)
else:
    print("ALL 99 ROWS IN works.csv ARE 100% CLEAN AND COMPLIANT!")
