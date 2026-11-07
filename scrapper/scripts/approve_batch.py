"""Approve the famous-forms batch (human authorized). Then publish/packs run via CLI."""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from src.common.storage import get_store
from src.pipeline.gate import approve_slug

FAMOUS = {"bhajan", "aarti", "chalisa", "garba", "garbi", "stotra", "stuti",
          "kirtan", "mantra", "thaal", "dhun", "kavach", "ashtak", "prabhatiya"}

store = get_store()
rows = store.read_all("candidate_works")
batch = [r for r in rows
         if r.get("reviewState") == "gate_passed" and str(r.get("gatePassed")).lower() == "true"
         and r.get("formId") in FAMOUS and r.get("deityId")]
print("batch:", len(batch))
ok, fail = 0, 0
for r in batch:
    try:
        approve_slug(store, r["slug"], by="human-batch-approve")
        ok += 1
    except ValueError as e:
        print("REFUSED", r.get("slug"), e)
        fail += 1
print("approved:", ok, "refused:", fail)
