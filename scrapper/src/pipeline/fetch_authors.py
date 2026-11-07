"""Fetch authors from Wikidata (Step 4). Never auto-select ambiguous matches."""

from __future__ import annotations

import json
import os
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

SEED = Path(__file__).resolve().parents[2] / "data" / "seed" / "authors.json"
PINS = Path(__file__).resolve().parents[2] / "data" / "seed" / "author_pins.json"


def load_seed_names(path: Path = SEED) -> list[str]:
    """Load seed author names."""
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    if not isinstance(data, list) or not all(isinstance(n, str) for n in data):
        raise ValueError("authors.json must be a list of names")
    return data


def load_pins(path: Path = PINS) -> dict[str, str]:
    """Load human-confirmed name->QID pins (empty if file missing)."""
    if not path.exists():
        return {}
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    if not isinstance(data, dict):
        raise ValueError("author_pins.json must be an object")
    return {str(k): str(v) for k, v in data.items()}


def resolve_author(name: str, candidates: list[dict[str, Any]]) -> tuple[str | None, bool, str]:
    """Decide wikidataId. Returns (qid_or_None, needsReview, reason).

    Rules: 0 candidates -> needsReview (not found). >=2 -> needsReview
    (ambiguous, never auto-select). 1 -> select it.
    """
    if not candidates:
        return None, True, "no-match"
    if len(candidates) >= 2:
        top = candidates[0]
        # Even if top looks exact, multiple hits = ambiguous per spec.
        return None, True, f"ambiguous:{len(candidates)}:top={top.get('id')}"
    return candidates[0]["id"], False, ""


def fetch_authors(store: Any, session: Any = None, names: list[str] | None = None, dry_run: bool = False) -> list[dict[str, Any]]:
    """Search Wikidata per name, fetch P570 for single matches. Idempotent."""
    from src.common.http import get_session
    from src.sources.wikidata import get_death_year, search_entities

    names = names if names is not None else load_seed_names()
    pins = load_pins()
    if dry_run:
        return [{"name": n, "wikidataId": pins.get(n), "deathYear": None, "needsReview": None} for n in names]
    session = session or get_session()
    records: list[dict[str, Any]] = []
    for name in names:
        candidates = search_entities(session, name)
        pinned = pins.get(name)
        if pinned:
            # Human-confirmed: use pin directly, still record candidates as evidence.
            qid, needs_review, reason = pinned, False, "human-pinned"
            if not any(c.get("id") == pinned for c in candidates):
                needs_review, reason = True, f"pin-not-in-search:{pinned}"
                death_year, death_raw = None, None
            else:
                death_year, death_raw = get_death_year(session, pinned)
                if death_year is None:
                    needs_review, reason = True, "missing-P570"
        else:
            qid, needs_review, reason = resolve_author(name, candidates)
            death_year = death_raw = None
            if qid and not needs_review:
                death_year, death_raw = get_death_year(session, qid)
                if death_year is None:
                    needs_review = True
                    reason = "missing-P570"
            else:
                needs_review = True
        records.append({
            "name": name,
            "wikidataId": qid or "",
            "deathYear": death_year if death_year is not None else "",
            "deathDateRaw": death_raw or "",
            "candidates": json.dumps(candidates, ensure_ascii=False),
            "needsReview": needs_review,
            "reviewReason": reason,
            "sourceUrl": f"https://www.wikidata.org/wiki/{qid}" if qid else "",
            "checkedOn": datetime.now(timezone.utc).isoformat(),
        })
    _persist(store, records)
    return records


def _persist(store: Any, records: list[dict[str, Any]]) -> None:
    """Persist authors (CSV overwrite / Mongo upsert by name)."""
    if getattr(store, "name", "csv") == "mongo":
        from src.common.db import get_mongo_client

        db = get_mongo_client()[os.environ.get("MONGODB_DB", "bhaktivani")]
        for r in records:
            db["authors"].update_one({"name": r["name"]}, {"$set": r}, upsert=True)
    else:
        store.replace_all("authors", records)
