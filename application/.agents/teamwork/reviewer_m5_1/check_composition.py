# Check works.csv composition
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

crawled_slugs = set(w["slug"] for w in crawled)
work_slugs = set(w["slug"] for w in works)

print(f"Total works in works.csv: {len(works)}")
print(f"Total crawled stotras: {len(crawled)}")
print(f"Crawled stotras present in works.csv: {len(crawled_slugs.intersection(work_slugs))} of {len(crawled_slugs)}")

stotras_in_works = [w for w in works if w["formId"] == "stotra"]
print(f"Total works with formId == 'stotra' in works.csv: {len(stotras_in_works)}")

other_forms = [w for w in works if w["formId"] != "stotra"]
print(f"Total works with formId != 'stotra' in works.csv: {len(other_forms)}")

# Let's inspect the other forms in works.csv
forms_dist = {}
for w in works:
    f_id = w["formId"]
    forms_dist[f_id] = forms_dist.get(f_id, 0) + 1
print("All form IDs distribution in works.csv:", forms_dist)
