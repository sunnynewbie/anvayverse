"""Source registry (Step 3). Robots check + idempotent seed. No scraping."""

from __future__ import annotations

import os
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import yaml

CONFIG = Path(__file__).resolve().parents[2] / "config" / "sources.yaml"
LOG_FILE = Path(__file__).resolve().parents[2] / "logs" / "fetch.log"


def load_sources(path: Path = CONFIG) -> list[dict[str, Any]]:
    """Load tier-1 sources from YAML."""
    with open(path, encoding="utf-8") as f:
        data = yaml.safe_load(f) or {}
    sources = data.get("sources", [])
    if not sources:
        raise ValueError("config/sources.yaml has no sources")
    for s in sources:
        for key in ("name", "licence", "termsUrl", "tier", "allowed"):
            if key not in s:
                raise ValueError(f"source missing {key}: {s.get('name')}")
    return sources


def robots_allows(robots_text: str, path: str = "/w/api.php") -> bool:
    """Minimal robots check: Disallow for our path + User-agent * blocks us."""
    lines = [ln.strip() for ln in robots_text.splitlines() if ln.strip() and not ln.strip().startswith("#")]
    in_wildcard = False
    disallows: list[str] = []
    for ln in lines:
        low = ln.lower()
        if low.startswith("user-agent:"):
            agent = ln.split(":", 1)[1].strip()
            in_wildcard = agent in ("*", "BhaktiVaniBot", "BhaktiVaniBot/0.1")
        elif low.startswith("disallow:") and in_wildcard:
            rule = ln.split(":", 1)[1].strip()
            if rule:
                disallows.append(rule)
    for rule in disallows:
        if rule == "/" or path.startswith(rule):
            return False
    return True


def log_request(url: str, status: int, licence: str = "", revision: str = "") -> None:
    """Append one line per request: time, URL, status, licence, revision."""
    LOG_FILE.parent.mkdir(parents=True, exist_ok=True)
    ts = datetime.now(timezone.utc).isoformat()
    with open(LOG_FILE, "a", encoding="utf-8") as f:
        f.write(f"{ts} url={url} status={status} licence={licence} revision={revision}\n")


def check_sources(store: Any, session: Any = None, dry_run: bool = False) -> list[dict[str, Any]]:
    """Fetch robots.txt per source, record robotsChecked. Idempotent.

    Never bypass: robots truth is recorded per source. Hard STOP (raise)
    only if YAML allowed=false. A robots Disallow on /w/api.php is
    recorded as robotsAllowed=False + needsHumanReview=True and flagged
    for the human (Wikimedia allows official API/dump use under API
    etiquette: UA + maxlag + 1 req/s; Step 5 must prefer dumps).
    No verse content is fetched here. In dry-run mode, no network/writes.
    """
    from src.common.http import get_session, polite_get

    sources = load_sources()
    if dry_run:
        return [{**s, "robotsChecked": False, "robotsAllowed": None, "needsHumanReview": None} for s in sources]
    session = session or get_session()
    records: list[dict[str, Any]] = []
    for s in sources:
        if not s.get("allowed", False):
            # Tier-2-pending: recorded, never fetched. No fetch, no raise.
            records.append({**s, "robotsChecked": False, "robotsAllowed": None,
                            "needsHumanReview": True,
                            "reviewNote": "tier-2-pending: per-item human sign-off required before any fetch",
                            "checkedOn": datetime.now(timezone.utc).isoformat()})
            continue
        resp = polite_get(session, s["robotsUrl"])
        log_request(s["robotsUrl"], resp.status_code, licence=s.get("licence", ""))
        if resp.status_code != 200:
            raise RuntimeError(f"robots fetch failed {s['name']}: {resp.status_code}")
        allowed = robots_allows(resp.text)
        records.append({**s, "robotsChecked": True, "robotsAllowed": allowed,
                        "needsHumanReview": (not allowed),
                        "reviewNote": ("" if allowed else "robots Disallow covers /w/api.php for generic crawlers; official API/dump use per Wikimedia etiquette (UA+maxlag+throttle) needs human sign-off before Step 5 fetch"),
                        "checkedOn": datetime.now(timezone.utc).isoformat()})
    _persist(store, records)
    return records


def _persist(store: Any, records: list[dict[str, Any]]) -> None:
    """Write registry records (CSV overwrite / Mongo upsert)."""
    if getattr(store, "name", "csv") == "mongo":
        from src.common.db import get_mongo_client

        db = get_mongo_client()[os.environ.get("MONGODB_DB", "bhaktivani")]
        for r in records:
            db["source_registry"].update_one({"name": r["name"]}, {"$set": r}, upsert=True)
    else:
        store.replace_all("source_registry", records)
