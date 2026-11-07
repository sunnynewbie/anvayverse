"""Keyword classifier (Step 7). Deity + form by rules, occasion by defaults."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

TAXONOMY_DIR = Path(__file__).resolve().parents[2] / "data" / "taxonomy"

# Reviewer-must-confirm weekday hints (§4.2). Hanuman takes both var days.
VAR_DEFAULTS: dict[str, list[str]] = {
    "D01": ["var-budh"],
    "D02": ["var-som"],
    "D03": ["var-guru"],
    "D04": [],
    "D05": [],
    "D06": ["var-mangal", "var-shani"],
    "D07": ["var-shukra"],
    "D08": ["var-shukra"],
    "D09": [],
    "D10": [],
    "D11": ["var-ravi"],
    "D12": ["var-shani"],
    "D13": ["var-guru"],
    "D14": ["var-guru"],
    "D15": [],
    "D16": ["tahevar-guru-purnima"],
    "D17": [],
}


def load_keywords(base: Path = TAXONOMY_DIR) -> dict[str, Any]:
    """Load Gujarati+Gujlish keyword table."""
    with open(base / "keywords.json", encoding="utf-8") as f:
        return json.load(f)


def load_taxonomy(base: Path = TAXONOMY_DIR) -> tuple[dict[str, dict], dict[str, dict], dict[str, dict]]:
    """Return (deities, occasions, forms) keyed by id."""

    def _load(fname: str) -> dict[str, dict]:
        with open(base / fname, encoding="utf-8") as f:
            return {r["id"]: r for r in json.load(f)}

    return _load("deities.json"), _load("occasions.json"), _load("forms.json")


def count_hits(text: str, words: list[str]) -> int:
    """Whole-word/phrase hits only (no substring false positives like રાસ/राम inside words)."""
    import re as _re

    low = text.lower()
    tokens = set(_re.findall(r"[^\s।॥,;!?()\"'—–\-\[\]]+", text))
    n = 0
    for w in words:
        if w.isascii():
            if _re.search(r"\b" + _re.escape(w.lower()) + r"\b", low):
                n += 1
        elif w in tokens:
            n += 1
        elif len(w) >= 4 and any(t.startswith(w) for t in tokens):
            # inflected forms: ગોવિંદો/શામળા share the keyword root
            n += 1
    return n


def score_deities(text: str, keywords: dict[str, Any]) -> dict[str, int]:
    """Count keyword hits per deity (whole-word only)."""
    scores: dict[str, int] = {}
    for did, words in keywords.get("deities", {}).items():
        hits = count_hits(text, words)
        if hits:
            scores[did] = hits
    return scores


def pick_deity(scores: dict[str, int], catalog_deity: str = "") -> tuple[str, str, list[str]]:
    """Return (deityId, confidence, reasons). Ties/empty -> low + flag."""
    if not scores:
        if catalog_deity:
            return catalog_deity, "low", ["no-keyword-hits:catalog-prior"]
        return "D00", "low", ["no-keyword-hits:other"]
    ranked = sorted(scores.items(), key=lambda kv: (-kv[1], kv[0]))
    if len(ranked) > 1 and ranked[0][1] == ranked[1][1]:
        tied = sorted(d for d, s in ranked if s == ranked[0][1])
        if catalog_deity in tied:
            return catalog_deity, "low", [f"tie:{'+'.join(tied)}:catalog-breaks-tie"]
        return tied[0], "low", [f"tie:{'+'.join(tied)}:alpha-pick-needs-review"]
    winner = ranked[0][0]
    if catalog_deity and winner != catalog_deity:
        return winner, "medium", [f"keyword:{winner}={ranked[0][1]}:catalog-disagrees:{catalog_deity}"]
    margin = ranked[0][1] - (ranked[1][1] if len(ranked) > 1 else 0)
    conf = "high" if margin >= 2 else "medium"
    return winner, conf, [f"keyword:{winner}={ranked[0][1]}:margin={margin}"]


def pick_form(text: str, title: str, keywords: dict[str, Any], catalog_form: str = "") -> tuple[str, str, list[str]]:
    """Return (formId, confidence, reasons). Title decides; body only supports.

    A body mention (e.g. રાસ dance in a prabhatiya) must never override the
    title/catalog genre — it is recorded as supporting evidence only.
    """
    title_scores: dict[str, int] = {}
    body_notes: list[str] = []
    for fid, words in keywords.get("forms", {}).items():
        th = count_hits(title, words)
        if th:
            title_scores[fid] = th
        bh = count_hits(text, words)
        if bh:
            body_notes.append(f"mentioned:{fid}={bh}")
    if title_scores:
        ranked = sorted(title_scores.items(), key=lambda kv: (-kv[1], kv[0]))
        winner = ranked[0][0]
        if catalog_form and winner != catalog_form:
            return winner, "medium", [f"title:{winner}:catalog-disagrees:{catalog_form}"] + body_notes
        return winner, "high", [f"title:{winner}"] + body_notes
    if catalog_form:
        return catalog_form, "low", ["title-silent:catalog-prior"] + body_notes
    return "other", "low", ["no-keyword-hits:other"] + body_notes


def section_tag(rows: list[dict[str, Any]], window: int = 5) -> int:
    """Fill empty deityId from unanimous keyword-voted neighbors in book order.

    Only votes from rows with real keyword evidence (scores non-empty) count;
    single pass, no chaining. Returns number of rows tagged. NeedsReview untouched.
    """
    import json as _json

    def _scores(r: dict[str, Any]) -> dict:
        s = r.get("scores", {})
        if isinstance(s, str):
            try:
                s = _json.loads(s)
            except (ValueError, TypeError):
                return {}
        return s if isinstance(s, dict) else {}

    tagged = 0
    for i, r in enumerate(rows):
        if r.get("deityId"):
            continue
        votes: set[str] = set()
        for j in range(max(0, i - window), min(len(rows), i + window + 1)):
            if j == i:
                continue
            for did, n in _scores(rows[j]).items():
                if n:
                    votes.add(did)
        if len(votes) == 1:
            (did,) = votes
            r["deityId"] = did
            rreasons = r.get("reasons", [])
            if isinstance(rreasons, str):
                try:
                    rreasons = _json.loads(rreasons)
                except (ValueError, TypeError):
                    rreasons = []
            rreasons = list(rreasons) + [f"section-neighbor:{did}"]
            r["reasons"] = _json.dumps(rreasons, ensure_ascii=False)
            tagged += 1
    return tagged


def pick_occasions(deity_id: str, text: str) -> tuple[list[str], list[str]]:
    """Weekday defaults per deity + any Tahevar names mentioned. Always needs confirm."""
    ids = list(VAR_DEFAULTS.get(deity_id, []))
    reasons = ["weekday-default:reviewer-must-confirm"] if ids else ["no-default-for-deity"]
    tahevar = {"Navratri": "tahevar-navratri", "Diwali": "tahevar-diwali",
               "Janmashtami": "tahevar-janmashtami", "Mahashivratri": "tahevar-mahashivratri"}
    for gu_key, oid in tahevar.items():
        if gu_key.lower() in text.lower():
            ids.append(oid)
            reasons.append(f"mentioned:{oid}")
    return ids, reasons
