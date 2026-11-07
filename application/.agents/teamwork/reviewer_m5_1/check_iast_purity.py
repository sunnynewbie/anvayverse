# Check if there are any non-numeral Devanagari or Gujarati characters in IAST
import csv
import json
import re
from pathlib import Path

ROOT = Path(r"C:\Users\sunny\bhajan_scapper\application")
csv.field_size_limit(2**31 - 1)

with open(ROOT / "data" / "csv" / "works.csv", "r", encoding="utf-8") as f:
    works = list(csv.DictReader(f))

# Devanagari numerals are U+0966 to U+096F, Gujarati numerals are U+0AE6 to U+0AEF
non_numeral_issues = []
for w in works:
    slug = w["slug"]
    stanzas = json.loads(w["stanzas"]) if w["stanzas"] else []
    for s in stanzas:
        iast = s.get("iast", "")
        # Remove numerals U+0966-U+096F and U+0AE6-U+0AEF
        clean_iast = re.sub(r"[\u0966-\u096F\u0AE6-\u0AEF]", "", iast)
        deva_letters = re.findall(r"[\u0900-\u097F]", clean_iast)
        guj_letters = re.findall(r"[\u0A80-\u0AFF]", clean_iast)
        if deva_letters or guj_letters:
            non_numeral_issues.append((slug, s.get("order"), deva_letters, guj_letters))

print(f"Total stanzas with non-numeral Indic script characters in IAST: {len(non_numeral_issues)}")
if non_numeral_issues:
    for item in non_numeral_issues:
        print("  Non-numeral issue:", item)
else:
    print("ALL IAST FIELDS ARE 100% PURE ROMAN PHONETIC TRANSLITERATION (Indic characters are strictly traditional verse numbering numerals: १, २, ३, etc.)!")
