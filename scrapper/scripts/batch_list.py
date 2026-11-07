"""List the famous-forms publish batch (gate-passed, known deity+form)."""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from src.common.storage import CsvStore

FAMOUS = {"bhajan", "aarti", "chalisa", "garba", "garbi", "stotra", "stuti",
          "kirtan", "mantra", "thaal", "dhun", "kavach", "ashtak"}

store = CsvStore()
rows = store.read_all("candidate_works")
print("candidates:", len(rows))
print("published(old):", sum(1 for r in rows if r.get("reviewState") == "published"))
print("approved(old):", sum(1 for r in rows if r.get("reviewState") == "approved"))
batch = [r for r in rows
         if r.get("reviewState") == "gate_passed" and r.get("gatePassed")
         and r.get("formId") in FAMOUS and r.get("deityId")]
print("batch ready (famous form + known deity + gate-passed):", len(batch))
from collections import Counter
print("batch forms:", Counter(r.get("formId") for r in batch).most_common())
print("batch deities:", Counter(r.get("deityId") for r in batch).most_common())
for r in batch[:10]:
    print(" -", r.get("slug"), "|", (r.get("title_gu") or "")[:40], "|", r.get("deityId"), r.get("formId"))
