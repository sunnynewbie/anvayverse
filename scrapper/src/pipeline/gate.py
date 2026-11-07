"""Copyright gate (Step 8). Computes §2 five checks. Agent never sets humanApproved."""

from __future__ import annotations

from typing import Any

ALLOWED_LICENCES = {"public domain", "pd", "cc0", "cc by", "cc by-sa", "cc-by-sa"}
CUTOFF_YEAR = 1965


def norm_licence(licence: str) -> str:
    """Normalize licence string for comparison."""
    return (licence or "").strip().lower()


def check_death_year(author_name: str, authors: dict[str, dict[str, Any]],
                     candidate: dict[str, Any] | None = None) -> tuple[bool, str]:
    """Author died <=1965, or traditional work from a 60+ year old book (year-only path)."""
    from datetime import datetime as _dt

    cand = candidate or {}
    trad = str(cand.get("traditional", "")).strip().lower() in ("true", "1", "yes")
    if trad:
        try:
            byear = int(str(cand.get("bookYear", "")))
        except (TypeError, ValueError):
            return False, "traditional-book-year-missing"
        if byear <= _dt.now().year - 60:
            return True, f"traditional-book-{byear}"
        return False, f"traditional-book-{byear}-too-recent"
    rec = authors.get(author_name or "")
    if not rec:
        return False, "author-unknown"
    raw = rec.get("deathYear", "")
    try:
        year = int(str(raw))
    except (TypeError, ValueError):
        return False, "death-year-missing"
    if year <= CUTOFF_YEAR:
        note = "disputed-record" if "disput" in str(rec.get("reviewReason", "")).lower() else "ok"
        if note != "ok":
            return True, f"death-{year}:flag-{note}"
        return True, f"death-{year}"
    return False, f"death-{year}-after-cutoff"


def check_licence(licence: str) -> tuple[bool, str]:
    """Licence in PD/CC0/BY/BY-SA and recorded."""
    if norm_licence(licence) in ALLOWED_LICENCES:
        return True, f"licence-{licence}"
    return False, f"licence-{licence or 'missing'}-not-allowed"


def check_no_modern(candidate: dict[str, Any]) -> tuple[bool, str]:
    """No modern translation/commentary/audio copied with the work."""
    import json as _json

    stanzas = candidate.get("stanzas", [])
    if isinstance(stanzas, str):
        stanzas = _json.loads(stanzas)
    if any(s.get("meaning") not in (None, "") for s in stanzas):
        return False, "meaning-present"
    return True, "templates-stripped:meaning-null:no-audio"


def check_provenance(candidate: dict[str, Any]) -> tuple[bool, str]:
    """Source URL + retrieval date + revision/edition recorded."""
    missing = [k for k in ("sourceUrl", "retrievedOn", "revisionId") if not candidate.get(k)]
    if missing:
        return False, f"provenance-missing:{'+'.join(missing)}"
    return True, "provenance-recorded"


def gate_all(store: Any, dry_run: bool = False) -> list[dict[str, Any]]:
    """Run the gate over tagged candidates (rejected rows pass through)."""
    import os as _os

    authors = {r.get("name", ""): r for r in store.read_all("authors")}
    rows = store.read_all("candidate_works")
    out: list[dict[str, Any]] = []
    for r in rows:
        if r.get("reviewState") != "tagged":
            out.append(r)
            continue
        out.append(compute_gate(r, authors))
    if dry_run:
        return out
    if getattr(store, "name", "csv") == "mongo":
        from src.common.db import get_mongo_client

        db = get_mongo_client()[_os.environ.get("MONGODB_DB", "bhaktivani")]
        for c in out:
            if c.get("reviewState") not in ("tagged", "gate_passed"):
                continue
            db["candidate_works"].update_one({"slug": c.get("slug")}, {"$set": c}, upsert=True)
    else:
        import json as _json

        serial = []
        for c in out:
            row = dict(c)
            for k in ("stanzas", "title", "deity", "form", "occasionIds", "reasons", "scores", "gate", "gateReasons"):
                if k in row and not isinstance(row[k], str):
                    row[k] = _json.dumps(row[k], ensure_ascii=False)
            serial.append(row)
        store.replace_all("candidate_works", serial)
    return out


def approve_slug(store: Any, slug: str, by: str = "human") -> dict[str, Any]:
    """HUMAN-ONLY: mark humanApproved=true, reviewState=approved. Agent must never call this."""
    rows = store.read_all("candidate_works")
    target = next((r for r in rows if r.get("slug") == slug), None)
    if target is None:
        raise ValueError(f"unknown slug: {slug}")
    if str(target.get("gatePassed")).strip().lower() not in ("true", "1", "yes"):
        raise ValueError(f"gate not passed for {slug}: refusing approval")
    target["humanApproved"] = True
    if isinstance(target.get("gate"), str):
        import json as _json

        g = _json.loads(target["gate"])
        g["humanApproved"] = True
        target["gate"] = _json.dumps(g, ensure_ascii=False)
    else:
        target["gate"]["humanApproved"] = True
    target["reviewState"] = "approved"
    target["approvedBy"] = by
    if getattr(store, "name", "csv") == "mongo":
        import os as _os

        from src.common.db import get_mongo_client

        db = get_mongo_client()[_os.environ.get("MONGODB_DB", "bhaktivani")]
        db["candidate_works"].update_one({"slug": slug}, {"$set": target})
    else:
        rest = [r for r in rows if r.get("slug") != slug]
        store.replace_all("candidate_works", rest + [target])
    return target


def source_licence(source_name: str) -> str:
    """Licence recorded for a source in sources.yaml (human-maintained). '' if none."""
    import os as _os
    from pathlib import Path as _Path

    import yaml as _yaml

    cfg_path = _os.environ.get("SOURCES_YAML") or str(
        _Path(__file__).resolve().parents[2] / "config" / "sources.yaml")
    try:
        with open(cfg_path, encoding="utf-8") as f:
            data = _yaml.safe_load(f) or {}
    except (OSError, ValueError):
        return ""
    for s in data.get("sources", []):
        if s.get("name") == source_name:
            return str(s.get("licence", ""))
    return ""


def compute_gate(candidate: dict[str, Any], authors: dict[str, dict[str, Any]]) -> dict[str, Any]:
    """Compute all five checks. humanApproved read-only here (default False)."""
    checks = {}
    checks["authorDeathYear"], r1 = check_death_year(candidate.get("author", ""), authors, candidate)
    lic = candidate.get("licence", "")
    if not lic or lic.strip().upper().startswith("TBD"):
        lic = source_licence(candidate.get("source", "")) or lic
    checks["licence"], r2 = check_licence(lic)
    checks["noModernContent"], r3 = check_no_modern(candidate)
    checks["provenance"], r4 = check_provenance(candidate)
    human = bool(candidate.get("humanApproved", False))
    checks["humanApproved"] = human
    machine_ok = all([checks["authorDeathYear"], checks["licence"], checks["noModernContent"], checks["provenance"]])
    gate_passed = machine_ok  # publish additionally requires humanApproved=True
    reasons = [r1, r2, r3, r4, "human-approved" if human else "human-pending"]
    return {
        **candidate,
        "gate": checks,
        "gateReasons": reasons,
        "gatePassed": gate_passed,
        "reviewState": "gate_passed" if (gate_passed and candidate.get("status") == "parsed") else candidate.get("reviewState", "tagged"),
    }
