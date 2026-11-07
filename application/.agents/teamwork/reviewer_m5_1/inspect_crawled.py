# Inspect 33 crawled stotras
import json
from pathlib import Path

raw_path = Path(r"C:\Users\sunny\bhajan_scapper\application\data\raw\classical_stotras_crawled.json")
with open(raw_path, "r", encoding="utf-8") as f:
    data = json.load(f)

print(f"Total crawled works in snapshot: {len(data)}")
for i, w in enumerate(data):
    slug = w.get("slug")
    d_id = w.get("deityId")
    stanzas = w.get("stanzas", [])
    src = w.get("sourceUrl")
    title = w.get("title")
    print(f"{i+1:2d}. {slug:<30} | {d_id:<15} | Stanzas: {len(stanzas):2d} | Title: {title} | Source: {src}")
