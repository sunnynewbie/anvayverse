"""Fetch ebook songs into raw_sources (year-only test path). Append-only + cache."""

from __future__ import annotations

from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import yaml

from src.pipeline.chapterize import find_year, split_songs
from src.pipeline.fetch_raw import content_hash

CONFIG = Path(__file__).resolve().parents[2] / "config" / "sources.yaml"


def get_item(name: str) -> dict[str, Any]:
    """Load one source item from sources.yaml (must exist and be allowed)."""
    with open(CONFIG, encoding="utf-8") as f:
        data = yaml.safe_load(f) or {}
    for s in data.get("sources", []):
        if s.get("name") == name:
            if not s.get("allowed", False):
                raise PermissionError(f"source not allowed, STOP: {name}")
            return s
    raise ValueError(f"unknown source: {name}")


def fetch_ebook(store: Any, item: str, limit: int = 5, session: Any = None, dry_run: bool = False) -> dict[str, Any]:
    """Download item text, split into songs, store raw rows. Returns summary."""
    from src.common.http import get_session
    from src.sources.archive_org import download_text

    cfg = get_item(item)
    if dry_run:
        return {"item": item, "status": "would-fetch", "limit": limit, "year": "", "songs": []}
    session = session or get_session()
    text, sha1 = download_text(session, cfg["fileUrl"])
    if sha1 != (cfg.get("fileSha1") or sha1):
        raise ValueError(f"sha1 mismatch for {item}: file changed since review")
    year = find_year(text)
    year_source = "text"
    if not year and cfg.get("knownYear"):
        year = str(cfg["knownYear"])
        year_source = "metadata:" + str(cfg.get("yearNote", "archive-record"))
    songs = split_songs(text, limit=limit)
    existing = {(r.get("url", ""), str(r.get("revisionId", ""))) for r in store.read_all("raw_sources")}
    fetched, skipped = 0, 0
    base_url = cfg.get("termsUrl", cfg.get("siteUrl", ""))
    for song in songs:
        url = f"{base_url}#song={song['title'][:40]}"
        key = (url, sha1[:12])
        if key in existing:
            skipped += 1
            continue
        store.append("raw_sources", {
            "source": item,
            "title": song["title"],
            "url": url,
            "revisionId": sha1[:12],
            "contributors": "",
            "licence": "TBD-pending-gate",
            "attribution": f"{song['title']} via {item} ({base_url})",
            "content": song["text"],
            "hash": content_hash(song["text"]),
            "retrievedOn": datetime.now(timezone.utc).isoformat(),
            "bookYear": year,
            "yearSource": year_source,
            "traditional": True,
            "ocr": True,
        })
        existing.add(key)
        fetched += 1
    return {"item": item, "status": "fetched", "year": year, "yearSource": year_source,
            "fetched": fetched, "skipped": skipped, "songs": [s["title"] for s in songs]}
