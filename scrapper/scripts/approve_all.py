"""Batch-approve every gate-passed row in ONE rewrite (same rules as approve_slug)."""

import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from src.common.storage import get_store

store = get_store()
rows = store.read_all("candidate_works")
ok, refused = 0, []
for r in rows:
    if r.get("reviewState") != "gate_passed":
        continue
    if str(r.get("gatePassed")).lower() not in ("true", "1", "yes"):
        refused.append((r.get("slug"), "gate-not-passed"))
        continue
    r["humanApproved"] = True
    g = r.get("gate", {})
    if isinstance(g, str):
        try:
            g = json.loads(g)
        except (ValueError, TypeError):
            refused.append((r.get("slug"), "gate-unparseable"))
            continue
    g["humanApproved"] = True
    r["gate"] = g
    r["reviewState"] = "approved"
    r["approvedBy"] = "human-full-list"
    ok += 1
store.replace_all("candidate_works", rows)
print("approved:", ok, "refused:", len(refused))
for slug, reason in refused[:10]:
    print("REFUSED", slug, reason)
