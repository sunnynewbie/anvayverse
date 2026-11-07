"""Build candidate_works from raw_sources (Step 6). meaning=null always."""

from __future__ import annotations

import json
import os
import re
from typing import Any

from src.pipeline.parse import (
    detect_scheme,
    gujlish_guess,
    looks_mixed_content,
    normalize_text,
    slugify,
    split_stanzas,
    strip_markup,
    to_gujarati,
    to_iast,
)

_SCAN_RE = re.compile(r"<pages\s+index=\"([^\"]+)\"[^>]*>", re.IGNORECASE)


def scan_index(raw_content: str) -> str:
    """Return the <pages index=...> scan filename if verse is transcluded, else ''."""
    m = _SCAN_RE.search(raw_content or "")
    return m.group(1) if m else ""


def parse_record(raw: dict[str, Any], catalog: dict[str, dict[str, str]] | None = None) -> dict[str, Any]:
    """Parse one raw row into a candidate_work (or rejected). Never invents."""
    norm = normalize_text(raw.get("content", ""))
    clean = strip_markup(norm)
    scan = scan_index(raw.get("content", ""))
    cat = (catalog or {}).get(raw.get("title", ""), {})
    base: dict[str, Any] = {
        "source": raw.get("source", ""),
        "sourceUrl": raw.get("url", ""),
        "revisionId": str(raw.get("revisionId", "")),
        "licence": raw.get("licence", ""),
        "retrievedOn": raw.get("retrievedOn", ""),
        "bookYear": raw.get("bookYear", "") or cat.get("bookYear", ""),
        "yearSource": raw.get("yearSource", ""),
        "traditional": raw.get("traditional", "") or cat.get("traditional", ""),
        "ocr": raw.get("ocr", ""),
        "title_gu": raw.get("title", ""),
        "reviewState": "parsed",
        "meaning_check": "meaning=null",
        "scanRef": scan,
    }
    if not clean:
        reason = "empty-scan-unavailable" if scan else "empty-after-strip"
        return {**base, "status": "rejected", "rejectReason": reason,
                "verseSource": ("scan-transclusion-missing:" + scan if scan else "inline-empty"),
                "slug": "", "stanzas": []}
    if len(clean.replace(" ", "").replace("\n", "")) < 20:
        return {**base, "status": "rejected", "rejectReason": "too-short-noise",
                "verseSource": "inline", "slug": "", "stanzas": []}
    if looks_mixed_content(clean):
        return {**base, "status": "rejected", "rejectReason": "mixed-content",
                "verseSource": "inline",
                "slug": "", "stanzas": []}
    stanzas_text = split_stanzas(clean)
    if not stanzas_text:
        return {**base, "status": "rejected", "rejectReason": "empty-after-strip",
                "slug": "", "stanzas": []}
    title_gu = raw.get("title", "")
    title_gujlish = gujlish_guess(title_gu)
    language = cat.get("language", "") or ("gu" if detect_scheme(title_gu) != "deva" else "hi")
    try:
        from indic_transliteration import __version__ as _itrans_ver
    except Exception:
        _itrans_ver = "unknown"
    stanzas = []
    for i, t in enumerate(stanzas_text):
        gu_text = to_gujarati(t)
        converted = gu_text != t
        stanzas.append({
            "order": i + 1,
            "label": {"gu": "", "gujlish": ""},
            "text": gu_text,
            "textDeva": t,
            "script": "gu",
            "transliteratedBy": f"indic-transliteration {_itrans_ver}" if converted else "",
            "iast": to_iast(gu_text),
            "meaning": None,
            "isRefrain": False,
        })
    return {
        **base,
        "verseSource": "inline",
        "slug": slugify(title_gujlish) or slugify(title_gu),
        "title": {"gu": title_gu, "gujlish": title_gujlish},
        "needsLabelReview": True,
        "author": cat.get("author", ""),
        "catalogAuthor": cat.get("author", ""),
        "formId": cat.get("formId", ""),
        "catalogFormId": cat.get("formId", ""),
        "deityId": cat.get("deityId", ""),
        "catalogDeityId": cat.get("deityId", ""),
        "language": language,
        "script": "gu",
        "status": "parsed",
        "stanzas": stanzas,
    }


def parse_all(store: Any, dry_run: bool = False, limit: int = 0) -> list[dict[str, Any]]:
    """Parse all raw_sources into candidate_works (idempotent overwrite)."""
    return _parse_matching(store, None, dry_run, limit)


def parse_titles(store: Any, titles: list[str], dry_run: bool = False) -> list[dict[str, Any]]:
    """Parse only matching raw titles, merging into candidate_works (others untouched)."""
    return _parse_matching(store, set(titles), dry_run, 0)


def _parse_matching(store: Any, only: set[str] | None, dry_run: bool, limit: int) -> list[dict[str, Any]]:
    """Shared parse core. None=all (overwrite); set=merge selected titles."""
    import csv as _csv

    raws = store.read_all("raw_sources")
    if limit:
        raws = raws[:limit]
    if only is not None:
        raws = [r for r in raws if r.get("title") in only]
    catalog: dict[str, dict[str, str]] = {}
    cpath = "data/seed/catalog.csv"
    try:
        with open(cpath, newline="", encoding="utf-8") as f:
            for row in _csv.DictReader(f):
                catalog[row["title"]] = row
    except FileNotFoundError:
        pass
    out = [parse_record(r, catalog) for r in raws]
    if dry_run:
        return out
    serial = [{**c, "stanzas": json.dumps(c["stanzas"], ensure_ascii=False),
               "title": json.dumps(c.get("title", {}), ensure_ascii=False)} for c in out]
    if getattr(store, "name", "csv") == "mongo":
        from src.common.db import get_mongo_client

        db = get_mongo_client()[os.environ.get("MONGODB_DB", "bhaktivani")]
        if only is None:
            db["candidate_works"].delete_many({})
        for c in out:
            key = c.get("slug") or (c.get("sourceUrl", "") + "#" + c.get("revisionId", ""))
            db["candidate_works"].update_one({"slug": key}, {"$set": {**c, "slug": key}}, upsert=True)
    elif only is None:
        store.replace_all("candidate_works", serial)
    else:
        merged = [r for r in store.read_all("candidate_works")
                  if r.get("title_gu") not in only]
        store.replace_all("candidate_works", merged + serial)
    return out
