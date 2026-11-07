"""Verify every published work has all-true gate + human approval in candidate row."""

import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from src.common.storage import CsvStore

store = CsvStore()
cands = {r.get("slug"): r for r in store.read_all("candidate_works")}
works = store.read_all("works")
bad = []
for w in works:
    c = cands.get(w.get("slug"))
    if c is None:
        bad.append((w.get("slug"), "no-candidate"))
        continue
    g = c.get("gate", {})
    if isinstance(g, str):
        try:
            g = json.loads(g)
        except (ValueError, TypeError):
            bad.append((w.get("slug"), "gate-unparseable"))
            continue
    missing = [k for k in ("authorDeathYear", "licence", "noModernContent", "provenance", "humanApproved")
               if not str(g.get(k)).lower() in ("true", "1", "yes")]
    if missing or c.get("reviewState") not in ("approved", "published"):
        bad.append((w.get("slug"), f"gate={missing} state={c.get('reviewState')}"))
print("works:", len(works), "bad:", len(bad))
for slug, reason in bad[:15]:
    print("BAD", slug, reason)
