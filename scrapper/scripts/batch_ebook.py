"""Batch-parse ebook raws by source (preserves other rows). Then classify + gate. Prints stats."""

import os
import sys
from collections import Counter

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from src.common.storage import get_store
from src.pipeline.classify_works import classify_all
from src.pipeline.gate import gate_all
from src.pipeline.parse_works import parse_titles

store = get_store()
titles = [r["title"] for r in store.read_all("raw_sources")
          if r.get("source") == "archive-dli-bhajan-sasindhu"]
print("ebook raws:", len(titles))
parsed = parse_titles(store, titles)
ok = [r for r in parsed if r["status"] == "parsed"]
print("parsed:", len(ok), "rejected:", len(parsed) - len(ok))
print("reject reasons:", Counter(r.get("rejectReason", "") for r in parsed if r["status"] != "parsed").most_common(5))
tagged = classify_all(store)
new_tagged = [r for r in tagged if r.get("reviewState") == "tagged" and r.get("status") == "parsed"]
print("newly tagged:", len(new_tagged))
print("forms:", Counter(r.get("formId", "") for r in new_tagged).most_common(8))
print("deities:", Counter(r.get("deityId", "") for r in new_tagged).most_common(8))
gated = gate_all(store)
gp = [r for r in gated if r.get("reviewState") == "gate_passed" and r.get("gatePassed") and not r.get("humanApproved")]
print("gate-passed pending human:", len(gp))
