"""Fetch raw pages into raw_sources (Step 5). Append-only + hash cache."""

from __future__ import annotations

import csv
import hashlib
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

CATALOG = Path(__file__).resolve().parents[2] / "data" / "seed" / "catalog.csv"


def content_hash(text: str) -> str:
    """SHA256 of NFC-normalized text (hex)."""
    import unicodedata

    return hashlib.sha256(unicodedata.normalize("NFC", text).encode("utf-8")).hexdigest()


def load_catalog(path: Path = CATALOG) -> list[dict[str, str]]:
    """Load seed catalog rows."""
    with open(path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def fetch_titles(store: Any, titles: list[tuple[str, str]], session: Any = None, dry_run: bool = False) -> list[dict[str, Any]]:
    """Fetch (wiki, title) pairs. Skips unchanged (url+revisionId) cache. Append-only.

    titles: list of (wiki_key, title). wiki_key in gu/sa/hi-wikisource.
    Returns fetched-or-skipped records with status.
    """
    from src.common.http import get_session
    from src.sources.wikisource import WIKIS, get_page

    if dry_run:
        return [{"wiki": w, "title": t, "status": "would-fetch"} for w, t in titles]
    session = session or get_session()
    existing = {(r.get("url", ""), str(r.get("revisionId", ""))) for r in store.read_all("raw_sources")}
    records: list[dict[str, Any]] = []
    for wiki, title in titles:
        api_url = WIKIS.get(wiki)
        if not api_url:
            records.append({"wiki": wiki, "title": title, "status": "rejected:unknown-wiki"})
            continue
        try:
            page = get_page(session, api_url, title)
        except ValueError as e:
            records.append({"wiki": wiki, "title": title, "status": f"rejected:{e}"})
            continue
        site = api_url.replace("/w/api.php", "")
        url = site + "/w/index.php?title=" + title.replace(" ", "_") + f"&oldid={page['revisionId']}"
        key = (url, str(page["revisionId"]))
        h = content_hash(page["content"])
        if key in existing:
            records.append({"wiki": wiki, "title": page["title"], "status": "skipped:unchanged",
                            "url": url, "revisionId": page["revisionId"]})
            continue
        row = {
            "source": wiki,
            "title": page["title"],
            "url": url,
            "revisionId": page["revisionId"],
            "contributors": page["user"],
            "licence": "CC BY-SA",
            "attribution": f"{page['title']} contributors ({page['user']}, {page['timestamp']}) via {wiki}",
            "content": page["content"],
            "hash": h,
            "retrievedOn": datetime.now(timezone.utc).isoformat(),
        }
        store.append("raw_sources", row)  # append-only, never edit
        existing.add(key)
        records.append({"wiki": wiki, "title": page["title"], "status": "fetched",
                        "url": url, "revisionId": page["revisionId"], "hash": h[:12]})
    return records
