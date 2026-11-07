# Check stanzas text and IAST quality across newly crawled stotras
import csv
import json
from pathlib import Path

csv_path = Path(r"C:\Users\sunny\bhajan_scapper\application\data\csv\works.csv")
with open(csv_path, "r", encoding="utf-8") as f:
    reader = csv.DictReader(f)
    works = list(reader)

crawled_path = Path(r"C:\Users\sunny\bhajan_scapper\application\data\raw\classical_stotras_crawled.json")
with open(crawled_path, "r", encoding="utf-8") as f:
    crawled = json.load(f)

crawled_slugs = [w["slug"] for w in crawled]
new_works = [w for w in works if w["slug"] in crawled_slugs]

print(f"Inspecting {len(new_works)} newly crawled works in works.csv:\n")

for i, w in enumerate(new_works[:6]):
    slug = w["slug"]
    stanzas = json.loads(w["stanzas"])
    print(f"=== Work {i+1}: {slug} (Deity: {w['deityId']}, Form: {w['formId']}) ===")
    print(f"Total Stanzas: {len(stanzas)}")
    s0 = stanzas[0]
    print(f"Stanza 1 Order: {s0.get('order')}")
    print(f"Gujarati:   {s0.get('text')}")
    print(f"Devanagari: {s0.get('textDeva')}")
    print(f"IAST:       {s0.get('iast')}")
    print(f"Meaning:    {s0.get('meaning')}")
    print(f"Script:     {s0.get('script')}")
    print(f"TransliteratedBy: {s0.get('transliteratedBy')}")
    print()
