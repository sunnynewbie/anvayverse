"""Repair oversized contentVersions slugs field (keep version/date/changes/hash)."""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from src.common.storage import CsvStore

store = CsvStore()
rows = store.read_all("contentVersions")
fixed = []
for r in rows:
    slugs = r.get("slugs", "")
    fixed.append({
        "version": r.get("version", ""),
        "date": r.get("date", ""),
        "changes": r.get("changes", ""),
        "slugsCount": str(len([s for s in slugs.split(",") if s])) if slugs else r.get("slugsCount", ""),
        "worksHash": r.get("worksHash", ""),
    })
store.replace_all("contentVersions", fixed)
print("versions rows:", len(fixed))
for r in store.read_all("contentVersions"):
    print(r.get("version"), r.get("changes"), r.get("slugsCount"), (r.get("worksHash") or "")[:12])
