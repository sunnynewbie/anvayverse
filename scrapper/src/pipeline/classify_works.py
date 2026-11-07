"""Tag candidate_works with deity/form/occasion guesses (Step 7)."""

from __future__ import annotations

import json
import os
from typing import Any

from src.pipeline.classify import (
    load_keywords,
    load_taxonomy,
    pick_deity,
    pick_form,
    pick_occasions,
    score_deities,
)


def classify_record(candidate: dict[str, Any], keywords: dict[str, Any],
                    deities: dict[str, dict], forms: dict[str, dict]) -> dict[str, Any]:
    """Add classification + confidence to one candidate. Never invents text."""
    stanzas = candidate.get("stanzas", [])
    if isinstance(stanzas, str):
        stanzas = json.loads(stanzas)
    full_text = "\n".join(s.get("text", "") for s in stanzas) + "\n" + candidate.get("title_gu", "")
    title = candidate.get("title_gu", "")
    # Priors are the catalog values (kept in separate keys so guesses never feed back).
    catalog_deity = candidate.get("catalogDeityId", candidate.get("deityId", ""))
    catalog_form = candidate.get("catalogFormId", candidate.get("formId", ""))

    scores = score_deities(full_text, keywords)
    deity_id, d_conf, d_reasons = pick_deity(scores, catalog_deity)
    form_id, f_conf, f_reasons = pick_form(full_text, title, keywords, catalog_form)
    occasion_ids, o_reasons = pick_occasions(deity_id, full_text)

    d = deities.get(deity_id, {})
    f = forms.get(form_id, {})
    overall = "low" if "low" in (d_conf, f_conf) else ("medium" if "medium" in (d_conf, f_conf) else "high")
    needs_review = overall != "high" or "tie" in " ".join(d_reasons) or "disagrees" in " ".join(d_reasons + f_reasons)
    return {
        **candidate,
        "deityId": deity_id,
        "deity": {"gu": d.get("gu", ""), "gujlish": d.get("gujlish", "")},
        "formId": form_id,
        "form": {"gu": f.get("gu", ""), "gujlish": f.get("gujlish", "")},
        "occasionIds": occasion_ids,
        "confidence": overall,
        "reasons": d_reasons + f_reasons + o_reasons,
        "scores": scores,
        "needsReview": needs_review,
        "reviewState": "tagged",
    }


def classify_all(store: Any, dry_run: bool = False) -> list[dict[str, Any]]:
    """Classify all parsed candidates (rejected rows pass through)."""
    keywords = load_keywords()
    deities, _, forms = load_taxonomy()
    rows = store.read_all("candidate_works")
    out: list[dict[str, Any]] = []
    for r in rows:
        if r.get("status") != "parsed":
            out.append(r)
            continue
        if r.get("reviewState") not in ("parsed", "tagged"):
            out.append(r)  # approved/published/gate_passed rows are frozen
            continue
        out.append(classify_record(r, keywords, deities, forms))
    if dry_run:
        return out
    if getattr(store, "name", "csv") == "mongo":
        from src.common.db import get_mongo_client

        db = get_mongo_client()[os.environ.get("MONGODB_DB", "bhaktivani")]
        for c in out:
            if c.get("status") != "parsed":
                continue
            db["candidate_works"].update_one({"slug": c.get("slug")}, {"$set": c}, upsert=True)
    else:
        serial = []
        for c in out:
            row = dict(c)
            for k in ("stanzas", "title", "deity", "form", "occasionIds", "reasons", "scores"):
                if k in row and not isinstance(row[k], str):
                    row[k] = json.dumps(row[k], ensure_ascii=False)
            serial.append(row)
        store.replace_all("candidate_works", serial)
    return out
