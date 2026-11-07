"""Apply section-neighbor deity tags + 'other' form to Sasindhu rows (gate/state untouched)."""

import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from collections import Counter

from src.common.storage import CsvStore
from src.pipeline.classify import load_taxonomy, section_tag

store = CsvStore()
rows = store.read_all("candidate_works")
deities, _, forms = load_taxonomy()
other_form = forms.get("other", {"gu": "અન્ય", "gujlish": "Other"})

book = [r for r in rows if r.get("source") == "archive-dli-bhajan-sasindhu"
        and r.get("status") == "parsed"]
print("book parsed rows:", len(book))
n_section = section_tag(book)
n_other = 0
n_d00 = 0
d00 = deities.get("D00", {"gu": "અન્ય", "gujlish": "Other"})
for r in book:
    if not r.get("formId"):
        r["formId"] = "other"
        r["form"] = json.dumps({"gu": other_form.get("gu", ""), "gujlish": other_form.get("gujlish", "")},
                               ensure_ascii=False)
        n_other += 1
    if not r.get("deityId"):
        r["deityId"] = "D00"
        r["deity"] = json.dumps({"gu": d00.get("gu", ""), "gujlish": d00.get("gujlish", "")},
                                ensure_ascii=False)
        rreasons = r.get("reasons", [])
        if isinstance(rreasons, str):
            try:
                rreasons = json.loads(rreasons)
            except (ValueError, TypeError):
                rreasons = []
        r["reasons"] = json.dumps(list(rreasons) + ["deity-other"], ensure_ascii=False)
        n_d00 += 1
    if r.get("deityId") and not r.get("deity"):
        d = deities.get(r["deityId"], {})
        r["deity"] = json.dumps({"gu": d.get("gu", ""), "gujlish": d.get("gujlish", "")},
                                ensure_ascii=False)
store.replace_all("candidate_works", rows)
print("section-tagged:", n_section, "| form->other:", n_other, "| deity->D00:", n_d00)
print("deities now:", Counter(r.get("deityId", "") for r in book).most_common(10))
print("forms now:", Counter(r.get("formId", "") for r in book).most_common(10))
