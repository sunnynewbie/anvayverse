# Inspect the 3 stanzas in detail
import csv
import json
from pathlib import Path

ROOT = Path(r"C:\Users\sunny\bhajan_scapper\application")
with open(ROOT / "data" / "csv" / "works.csv", "r", encoding="utf-8") as f:
    works = {w["slug"]: w for w in csv.DictReader(f)}

targets = [
    ("madhurashtakam-stotram", 1),
    ("shani-stotram-dasharatha-krutam", 2),
    ("surya-ashtaka-stotram", 4)
]

for slug, order in targets:
    w = works.get(slug)
    stanzas = json.loads(w["stanzas"])
    s = next((s for s in stanzas if s["order"] == order), None)
    print(f"=== {slug} Stanza {order} ===")
    print("IAST:      ", s.get("iast"))
    print("Devanagari:", s.get("textDeva"))
    print("Gujarati:  ", s.get("text"))
    print()
