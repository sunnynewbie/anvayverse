# Full audit of rightsRegister.csv
import csv
from pathlib import Path

rights_path = Path(r"C:\Users\sunny\bhajan_scapper\application\data\csv\rightsRegister.csv")
with open(rights_path, "r", encoding="utf-8") as f:
    reader = csv.DictReader(f)
    rights = list(reader)

errors = []
for i, r in enumerate(rights):
    slug = r.get("workSlug", "").strip()
    if not slug:
        errors.append(f"Row {i+1}: missing workSlug")
    if r.get("licence") != "public_domain":
        errors.append(f"Row {i+1} ({slug}): licence is '{r.get('licence')}' != 'public_domain'")
    if not r.get("deathYearNote", "").strip():
        errors.append(f"Row {i+1} ({slug}): missing deathYearNote")
    if not r.get("sourceUrl", "").strip().startswith("http"):
        errors.append(f"Row {i+1} ({slug}): invalid sourceUrl '{r.get('sourceUrl')}'")
    if not r.get("proofLink", "").strip().startswith("http"):
        errors.append(f"Row {i+1} ({slug}): invalid proofLink '{r.get('proofLink')}'")
    if not r.get("checkedBy", "").strip():
        errors.append(f"Row {i+1} ({slug}): missing checkedBy")

print(f"Total rows inspected: {len(rights)}")
print(f"Total errors found: {len(errors)}")
if errors:
    for e in errors[:10]:
        print("  Error:", e)
else:
    print("ALL 99 ROWS IN rightsRegister.csv ARE FULLY COMPLIANT!")
