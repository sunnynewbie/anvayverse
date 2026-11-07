"""Dump parsed stanzas to data/review/stanza_review.md for human review."""

import json
import os
import sys
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from src.common.storage import CsvStore

rows = CsvStore().read_all("candidate_works")
parsed = [r for r in rows if r["status"] == "parsed"]
out: list[str] = [
    "# Stanza review (Step 6)",
    "",
    "For each work reply: stanza splits OK, or corrected splits.",
    "Also supply the hand-spelled Gujlish title per work.",
    "",
]
for r in parsed:
    stanzas = json.loads(r["stanzas"])
    title = json.loads(r["title"])
    out.append(f"## {r['title_gu']}")
    out.append(
        f"- slug: {r['slug']} | stanzas: {len(stanzas)} | author: {r.get('author')} "
        f"| form: {r.get('formId')} | deity: {r.get('deityId')}"
    )
    out.append(f"- gujlish-guess (ITRANS, needs correction): {title.get('gujlish')}")
    out.append("")
    for s in stanzas:
        out.append(f"### Stanza {s['order']}")
        out.append(s["text"])
        out.append("")

path = Path("data/review/stanza_review.md")
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text("\n".join(out), encoding="utf-8")
print(f"wrote {path}: {len(parsed)} works")
