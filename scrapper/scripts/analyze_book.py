"""Analyze the 7027 parsed book songs: verse quality vs missing metadata."""

import json
import os
import random
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from collections import Counter

from src.common.storage import CsvStore

store = CsvStore()
book = [r for r in store.read_all("candidate_works")
        if r.get("source") == "archive-dli-bhajan-sasindhu" and r.get("status") == "parsed"]
print("parsed book songs:", len(book))

# field completeness
for k in ("deityId", "formId", "confidence", "gatePassed"):
    filled = sum(1 for r in book if r.get(k))
    print(f"{k}: {filled}/{len(book)}")

print("gate reasons:", Counter(
    tuple(sorted(json.loads(r["gateReasons"]))) if isinstance(r.get("gateReasons"), str) else ()
    for r in book).most_common(3))

# verse quality sample
random.seed(7)
sample = random.sample(book, 8)
odd_char = re.compile(r"[^a-zA-Z\u0A80-\u0AFF\u0900-\u097F\s।॥.,;:!?()\"'\-–—\d૦-૯]")
for r in sample:
    stanzas = json.loads(r["stanzas"])
    n_st = len(stanzas)
    total = sum(len(s["text"]) for s in stanzas)
    odd = sum(len(odd_char.findall(s["text"])) for s in stanzas)
    iast_ok = sum(1 for s in stanzas if s.get("iast"))
    print("---", (r.get("title_gu") or "")[:40], "| stanzas:", n_st,
          "| chars:", total, "| odd-chars:", odd, "| iast:", iast_ok, "/", n_st)
    print("   first:", stanzas[0]["text"][:120].replace("\n", " / "))
