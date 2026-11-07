"""Publish approved candidates to works + rightsRegister (Step 9). Refuses otherwise."""

from __future__ import annotations

import hashlib
import json
import os
from datetime import datetime, timezone
from typing import Any

# CC BY-SA source material (with attribution) publishes as licensed.
STATUS_FOR_LICENCE = {"cc by-sa": "licensed", "cc by": "licensed", "cc0": "public_domain",
                      "public domain": "public_domain", "pd": "public_domain"}


def is_true(v: Any) -> bool:
    """CSV stores bools as strings; interpret explicitly (never bool('False'))."""
    return str(v).strip().lower() in ("true", "1", "yes")


def eligible(candidate: dict[str, Any]) -> tuple[bool, str]:
    """Every gate field must be true + reviewState approved. Returns (ok, reason)."""
    gate = candidate.get("gate", {})
    if isinstance(gate, str):
        gate = json.loads(gate)
    for field in ("authorDeathYear", "licence", "noModernContent", "provenance", "humanApproved"):
        if not is_true(gate.get(field)):
            return False, f"gate-{field}-false"
    if not is_true(candidate.get("gatePassed")):
        return False, "gate-not-passed"
    if candidate.get("reviewState") == "published":
        return True, "already-published"
    if candidate.get("reviewState") != "approved":
        return False, f"state-{candidate.get('reviewState')}-not-approved"
    return True, "eligible"


def to_work(candidate: dict[str, Any], authors: dict[str, dict[str, Any]]) -> dict[str, Any]:
    """Build a §7.1 works document. Stanzas embedded, meaning stays null."""
    def _j(v: Any) -> Any:
        return json.loads(v) if isinstance(v, str) and v.startswith(("{", "[")) else v

    stanzas = _j(candidate.get("stanzas", []))
    author = authors.get(candidate.get("author", ""), {})
    licence = str(candidate.get("licence", ""))
    if not licence or licence.strip().upper().startswith("TBD"):
        from src.pipeline.gate import source_licence as _src_lic

        licence = _src_lic(candidate.get("source", "")) or licence
    return {
        "_id": candidate.get("slug", ""),
        "slug": candidate.get("slug", ""),
        "title": _j(candidate.get("title", {})),
        "deityId": candidate.get("deityId", ""),
        "deity": _j(candidate.get("deity", {})),
        "formId": candidate.get("formId", ""),
        "form": _j(candidate.get("form", {})),
        "occasionIds": _j(candidate.get("occasionIds", [])),
        "authorId": author.get("wikidataId", ""),
        "authorName": candidate.get("author", ""),
        "language": candidate.get("language", "gu"),
        "script": candidate.get("script", "gu") or "gu",
        "durationMin": None,
        "status": STATUS_FOR_LICENCE.get(licence.strip().lower(), "pending"),
        "version": 1,
        "stanzas": [
            {"order": s.get("order"), "label": s.get("label", {"gu": "", "gujlish": ""}),
             "text": s.get("text", ""), "textDeva": s.get("textDeva", s.get("text", "")),
             "script": s.get("script", "gu") or "gu",
             "transliteratedBy": s.get("transliteratedBy", ""),
             "iast": s.get("iast", ""),
             "meaning": None, "isRefrain": bool(s.get("isRefrain", False))}
            for s in stanzas
        ],
    }


def to_rights(candidate: dict[str, Any], authors: dict[str, dict[str, Any]]) -> dict[str, Any]:
    """Proof row per work: source, licence, death year, links, checker."""
    author = authors.get(candidate.get("author", ""), {})
    return {
        "workSlug": candidate.get("slug", ""),
        "sourceUrl": candidate.get("sourceUrl", ""),
        "revisionId": str(candidate.get("revisionId", "")),
        "licence": candidate.get("licence", ""),
        "authorName": candidate.get("author", ""),
        "authorDeathYear": author.get("deathYear", ""),
        "deathDateRaw": author.get("deathDateRaw", ""),
        "deathYearNote": "P570 recorded verbatim from Wikidata (human-pinned QID); reviewer to confirm",
        "proofLink": author.get("sourceUrl", ""),
        "checkedBy": candidate.get("approvedBy", "human"),
        "checkedOn": datetime.now(timezone.utc).isoformat(),
    }


def publish_all(store: Any, dry_run: bool = False, forms: list[str] | None = None,
                require_deity: bool = False) -> dict[str, Any]:
    """Publish eligible candidates. Refuses the rest. Version bumps only on change.

    forms: only publish these formIds (famous-forms-first batches).
    require_deity: skip rows with empty deityId (schema needs Dxx).
    """
    authors = {r.get("name", ""): r for r in store.read_all("authors")}
    rows = store.read_all("candidate_works")
    published: list[dict[str, Any]] = []
    refused: list[dict[str, str]] = []
    skipped: list[dict[str, str]] = []
    for r in rows:
        if r.get("status") != "parsed":
            continue
        if forms and r.get("formId", "") not in forms:
            skipped.append({"slug": r.get("slug", ""), "reason": f"form-{r.get('formId')}-not-in-batch"})
            continue
        if require_deity and not r.get("deityId", ""):
            skipped.append({"slug": r.get("slug", ""), "reason": "deity-unknown"})
            continue
        ok, reason = eligible(r)
        if not ok:
            refused.append({"slug": r.get("slug", ""), "reason": reason})
            continue
        published.append(to_work(r, authors))
    rights = [to_rights(r, authors) for r in rows
              if r.get("status") == "parsed" and r.get("slug") in {w["slug"] for w in published}]
    result: dict[str, Any] = {"published": [w["slug"] for w in published],
                              "refused": refused, "skipped": skipped, "version": None}
    if dry_run:
        return result
    _upsert(store, "works", published, key="slug")
    _upsert(store, "rightsRegister", rights, key="workSlug")
    _drop_orphans(store, {r.get("slug", "") for r in rows if r.get("status") == "parsed"})
    result["version"] = _maybe_bump_version(store, [w for w in store.read_all("works")])
    # mark published state on candidates
    for r in rows:
        if r.get("slug") in result["published"]:
            r["reviewState"] = "published"
    _upsert(store, "candidate_works", [r for r in rows if r.get("slug") in result["published"]], key="slug")
    return result
    # mark published state on candidates
    for r in rows:
        if r.get("slug") in result["published"]:
            r["reviewState"] = "published"
    _upsert(store, "candidate_works", [r for r in rows if r.get("slug") in result["published"]], key="slug")
    return result


def _upsert(store: Any, collection: str, docs: list[dict[str, Any]], key: str) -> None:
    """Upsert docs by key (CSV overwrite-merge / Mongo update)."""
    if getattr(store, "name", "csv") == "mongo":
        from src.common.db import get_mongo_client

        db = get_mongo_client()[os.environ.get("MONGODB_DB", "bhaktivani")]
        for d in docs:
            db[collection].update_one({key: d.get(key)}, {"$set": d}, upsert=True)
        return
    existing = {r.get(key): r for r in store.read_all(collection)}
    for d in docs:
        flat = {k: (v if isinstance(v, str) or v is None else json.dumps(v, ensure_ascii=False)) for k, v in d.items()}
        existing[d.get(key)] = flat
    store.replace_all(collection, list(existing.values()))


def _drop_orphans(store: Any, live_slugs: set[str]) -> None:
    """Remove works/rights rows whose candidate slug no longer exists (e.g. slug renamed)."""
    if getattr(store, "name", "csv") == "mongo":
        from src.common.db import get_mongo_client

        db = get_mongo_client()[os.environ.get("MONGODB_DB", "bhaktivani")]
        db["works"].delete_many({"slug": {"$nin": sorted(live_slugs)}})
        db["rightsRegister"].delete_many({"workSlug": {"$nin": sorted(live_slugs)}})
        return
    works = [r for r in store.read_all("works") if r.get("slug") in live_slugs]
    rights = [r for r in store.read_all("rightsRegister") if r.get("workSlug") in live_slugs]
    store.replace_all("works", works)
    store.replace_all("rightsRegister", rights)


def _canon(doc: dict[str, Any]) -> dict[str, Any]:
    """Normalize stored rows (JSON strings) and live docs to one hashable shape."""
    out = {}
    for k, v in doc.items():
        if isinstance(v, str) and v.startswith(("{", "[")):
            try:
                v = json.loads(v)
            except (ValueError, TypeError):
                pass
        out[k] = v
    return out


def _maybe_bump_version(store: Any, published: list[dict[str, Any]]) -> int | None:
    """Append a contentVersions row only when published set/hash changed."""
    canon = sorted((_canon(w) for w in published), key=lambda w: str(w.get("slug", "")))
    digest = hashlib.sha256(json.dumps(canon, sort_keys=True, ensure_ascii=False).encode()).hexdigest()[:16]
    prev = store.read_all("contentVersions") if hasattr(store, "read_all") else []
    if prev:
        last = prev[-1]
        # old rows stored full slug lists; new rows store count + hash
        old_slugs = set((last.get("slugs") or "").split(",")) if last.get("slugs") else None
        new_slugs = {w["slug"] for w in published}
        same_set = (old_slugs == new_slugs) if old_slugs is not None else (
            str(last.get("slugsCount", "")) == str(len(published)))
        if last.get("worksHash") == digest and same_set:
            return int(last.get("version", 0))  # unchanged: no bump (idempotent)
    version = (max(int(r.get("version", 0)) for r in prev) + 1) if prev else 1
    row = {"version": version, "date": datetime.now(timezone.utc).isoformat(),
           "changes": f"publish:{len(published)}", "slugsCount": str(len(published)),
           "worksHash": digest}
    if getattr(store, "name", "csv") == "mongo":
        from src.common.db import get_mongo_client

        get_mongo_client()[os.environ.get("MONGODB_DB", "bhaktivani")]["contentVersions"].insert_one(dict(row))
    else:
        store.append("contentVersions", {k: str(v) for k, v in row.items()})
    return version
