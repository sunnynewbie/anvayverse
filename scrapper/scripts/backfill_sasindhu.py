"""Backfill Sasindhu raw rows lost to the append-header bug (values from approved sources.yaml)."""

import os
import sys

import yaml

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from src.common.storage import CsvStore

with open("config/sources.yaml", encoding="utf-8") as f:
    cfg = {s["name"]: s for s in (yaml.safe_load(f) or {}).get("sources", [])}
item = cfg["archive-dli-bhajan-sasindhu"]

store = CsvStore()
rows = store.read_all("raw_sources")
fixed = 0
cleaned = 0
for r in rows:
    if None in r:  # residue of the old misaligned appends
        del r[None]
        cleaned += 1
    if r.get("source") == "archive-dli-bhajan-sasindhu" and not r.get("bookYear"):
        r["bookYear"] = str(item["knownYear"])
        r["yearSource"] = "metadata:" + str(item.get("yearNote", ""))
        r["traditional"] = "True"
        fixed += 1
store.replace_all("raw_sources", rows)
print("backfilled:", fixed, "cleaned:", cleaned, "of", len(rows))
