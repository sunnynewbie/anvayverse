# Inspect rightsRegister entries for new stotras
import csv
from pathlib import Path

rights_path = Path(r"C:\Users\sunny\bhajan_scapper\application\data\csv\rightsRegister.csv")
with open(rights_path, "r", encoding="utf-8") as f:
    reader = csv.DictReader(f)
    rights = list(reader)

# Let's inspect some samples
print(f"Total rights records: {len(rights)}")
for i, r in enumerate(rights[:8]):
    print(f"=== Record {i+1}: {r['workSlug']} ===")
    print(f"Author:          {r['authorName']}")
    print(f"Death Year:      {r['authorDeathYear']}")
    print(f"Death Year Note: {r['deathYearNote']}")
    print(f"Licence:         {r['licence']}")
    print(f"Source URL:      {r['sourceUrl']}")
    print(f"Proof Link:      {r['proofLink']}")
    print(f"Checked By:      {r['checkedBy']}")
    print()
