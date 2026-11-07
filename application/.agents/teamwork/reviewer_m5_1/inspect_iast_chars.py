# Inspect IAST script issues
import csv
import json
import re
from pathlib import Path

ROOT = Path(r"C:\Users\sunny\bhajan_scapper\application")
csv.field_size_limit(2**31 - 1)

with open(ROOT / "data" / "csv" / "works.csv", "r", encoding="utf-8") as f:
    works = list(csv.DictReader(f))

issues = []
for w in works:
    slug = w["slug"]
    stanzas = json.loads(w["stanzas"]) if w["stanzas"] else []
    for s in stanzas:
        iast = s.get("iast", "")
        deva_matches = re.findall(r"[\u0900-\u097F]", iast)
        guj_matches = re.findall(r"[\u0A80-\u0AFF]", iast)
        if deva_matches or guj_matches:
            issues.append((slug, s.get("order"), deva_matches, guj_matches, iast[-30:]))

print(f"Total issues: {len(issues)}")
for item in issues[:10]:
    print(f"Slug: {item[0]}, Order: {item[1]}, Deva chars: {set(item[2])}, Guj chars: {set(item[3])}, Ending: {item[4]!r}")
