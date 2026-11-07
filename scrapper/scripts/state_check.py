"""Check states across candidates/works/rights."""

import os
import sys
from collections import Counter

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from src.common.storage import CsvStore

store = CsvStore()
rows = store.read_all("candidate_works")
print("candidates:", len(rows))
print("states:", Counter(r.get("reviewState") for r in rows).most_common())
print("parsed-but-not-approved/published:",
      sum(1 for r in rows if r.get("status") == "parsed"
          and r.get("reviewState") not in ("approved", "published")))
works = store.read_all("works")
print("works:", len(works))
print("rights:", len(store.read_all("rightsRegister")))
print("versions:", len(store.read_all("contentVersions")))
print("work statuses:", Counter(w.get("status") for w in works).most_common())
