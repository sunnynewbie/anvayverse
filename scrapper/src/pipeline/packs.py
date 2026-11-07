"""Offline packs (Step 10) + takedown (Step 11). Packs never include blocked/pending."""

from __future__ import annotations

import json
import os
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

PUBLISHABLE = {"public_domain", "permission_granted", "own_content", "licensed"}
DEFAULT_PACK_DIR = Path(__file__).resolve().parents[2] / "data" / "exports" / "packs"


def pack_dir() -> Path:
    """Pack output dir (idempotent mkdir, overridable via PACK_DIR)."""
    d = Path(os.environ.get("PACK_DIR", str(DEFAULT_PACK_DIR)))
    d.mkdir(parents=True, exist_ok=True)
    return d


def eligible_work(work: dict[str, Any]) -> tuple[bool, str]:
    """Published status + non-empty verse required."""
    if work.get("status") not in PUBLISHABLE:
        return False, f"status-{work.get('status')}-not-publishable"
    stanzas = work.get("stanzas", [])
    if isinstance(stanzas, str):
        try:
            stanzas = json.loads(stanzas)
        except (ValueError, TypeError):
            return False, "stanzas-unparseable"
    if not stanzas:
        return False, "no-stanzas"
    return True, "eligible"


def _as_obj(work: dict[str, Any]) -> dict[str, Any]:
    """Parse JSON-string columns back to objects for pack output."""
    out = dict(work)
    for k in ("title", "deity", "form", "occasionIds", "stanzas"):
        v = out.get(k)
        if isinstance(v, str):
            try:
                out[k] = json.loads(v)
            except (ValueError, TypeError):
                pass
    return out


def build_packs(store: Any, out: Path | None = None, dry_run: bool = False) -> dict[str, Any]:
    """Write per-deity JSON packs + manifest. Returns {packs, skipped}."""
    works = [_as_obj(w) for w in store.read_all("works")]
    groups: dict[str, list[dict]] = {}
    skipped: list[dict[str, str]] = []
    for w in works:
        ok, reason = eligible_work(w)
        if not ok:
            skipped.append({"slug": w.get("slug", ""), "reason": reason})
            continue
        groups.setdefault(w.get("deityId", "unclassified") or "unclassified", []).append(w)
    result = {"packs": sorted(groups), "works": sum(len(v) for v in groups.values()), "skipped": skipped}
    if dry_run:
        return result
    dest = out or pack_dir()
    dest.mkdir(parents=True, exist_ok=True)
    for did, items in groups.items():
        items.sort(key=lambda w: w.get("slug", ""))
        (dest / f"{did}.json").write_text(
            json.dumps({"deityId": did, "works": items}, ensure_ascii=False, indent=2), encoding="utf-8")
    (dest / "index.json").write_text(
        json.dumps({"generatedOn": datetime.now(timezone.utc).isoformat(),
                    "packs": result["packs"], "works": result["works"]}, ensure_ascii=False, indent=2),
        encoding="utf-8")
    # remove stale packs for deities with no eligible works left
    for f in dest.glob("D*.json"):
        if f.stem not in groups:
            f.unlink()
    return result


def block_slug(store: Any, slug: str, reason: str, by: str = "human", dry_run: bool = False) -> dict[str, Any]:
    """Takedown: status=blocked + reason/date, version bump, packs rebuilt."""
    if not reason.strip():
        raise ValueError("block requires --reason")
    works = store.read_all("works")
    target = next((w for w in works if w.get("slug") == slug), None)
    if target is None:
        raise ValueError(f"unknown slug: {slug}")
    if dry_run:
        return {"slug": slug, "would_block": True, "reason": reason}
    target["status"] = "blocked"
    target["blockedReason"] = reason
    target["blockedOn"] = datetime.now(timezone.utc).isoformat()
    target["blockedBy"] = by
    _upsert(store, "works", [target])
    # mirror onto candidate for consistency (best effort)
    try:
        cands = store.read_all("candidate_works")
        for c in cands:
            if c.get("slug") == slug:
                c["reviewState"] = "blocked"
        store.replace_all("candidate_works", cands)
    except Exception:
        pass
    _bump(store, f"block:{slug}:{reason}")
    packs = build_packs(store)
    return {"slug": slug, "status": "blocked", "packs": packs["packs"]}


def _upsert(store: Any, collection: str, docs: list[dict[str, Any]]) -> None:
    """Upsert by slug (CSV merge / Mongo update)."""
    if getattr(store, "name", "csv") == "mongo":
        from src.common.db import get_mongo_client

        db = get_mongo_client()[os.environ.get("MONGODB_DB", "bhaktivani")]
        for d in docs:
            db[collection].update_one({"slug": d.get("slug")}, {"$set": d}, upsert=True)
        return
    existing = {r.get("slug"): r for r in store.read_all(collection)}
    for d in docs:
        flat = {k: (v if isinstance(v, str) or v is None else json.dumps(v, ensure_ascii=False)) for k, v in d.items()}
        existing[d.get("slug")] = {**existing.get(d.get("slug"), {}), **flat}
    store.replace_all(collection, list(existing.values()))


def _bump(store: Any, changes: str) -> int:
    """Append a contentVersions row (takedown always changes output)."""
    row = {"version": "", "date": datetime.now(timezone.utc).isoformat(), "changes": changes,
           "slugs": "", "worksHash": f"block-{datetime.now(timezone.utc).isoformat()}"}
    prev = store.read_all("contentVersions")
    row["version"] = str((max(int(r.get("version", 0)) for r in prev) + 1) if prev else 1)
    if getattr(store, "name", "csv") == "mongo":
        import os as _os

        from src.common.db import get_mongo_client

        get_mongo_client()[_os.environ.get("MONGODB_DB", "bhaktivani")]["contentVersions"].insert_one(dict(row))
    else:
        store.append("contentVersions", {k: str(v) for k, v in row.items()})
    return int(row["version"])
