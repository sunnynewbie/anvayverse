"""Inspect Sasindhu raw rows."""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from src.common.storage import CsvStore

rows = [r for r in CsvStore().read_all("raw_sources")
        if r.get("source") == "archive-dli-bhajan-sasindhu"]
print("n:", len(rows))
for r in rows[:3]:
    print({k: r.get(k) for k in ("title", "bookYear", "yearSource", "traditional", "licence")})
