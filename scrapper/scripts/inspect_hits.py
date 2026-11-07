"""Inspect deity keyword hits in Govindo stanzas."""

import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from src.common.storage import CsvStore

WANT = ("સંત", "ગુру", "રામ", "કૃષ્ણ", "શામળ", "ગિરધારી", "મીરા")
WANT = ("સંત", "ગુરુ", "રામ", "કૃષ્ણ", "શામળ", "ગિરધારી", "મીરા")
rows = {r["title_gu"]: r for r in CsvStore().read_all("candidate_works")}
r = rows["ગોવિંદો પ્રાણ અમારો"]
stanzas = json.loads(r["stanzas"]) if isinstance(r["stanzas"], str) else r["stanzas"]
for s in stanzas:
    for ln in s["text"].splitlines():
        toks = set(re.findall(r"[^\s।॥,;!?()\"'—–\-\[\]]+", ln))
        hits = [t for t in toks if t in WANT]
        if hits:
            print("st", s["order"], hits, ":", ln[:90])
