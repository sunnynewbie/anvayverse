"""Human review queue (§10). Export pending work, import human decisions. Agent only records."""

from __future__ import annotations

import csv
import json
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

DEFAULT_EXPORT = Path(__file__).resolve().parents[2] / "data" / "review" / "review_queue.csv"

COLUMNS = ["slug", "title_gu", "title_gujlish", "author", "deathYear", "deityId", "formId",
           "occasionIds", "confidence", "reasons", "sourceUrl", "licence", "gateReasons",
           "reviewState", "needsLabelReview", "decision", "correct_gujlish",
           "correct_deityId", "correct_formId", "note"]


def _j(v: Any) -> Any:
    if isinstance(v, str) and v.startswith(("{", "[")):
        try:
            return json.loads(v)
        except (ValueError, TypeError):
            pass
    return v


def needs_eyes(row: dict[str, Any]) -> bool:
    """True if a human decision is still outstanding on this row."""
    if row.get("status") != "parsed":
        return False
    if row.get("reviewState") in ("tagged", "gate_passed"):
        return True
    if str(row.get("needsReview")).strip().lower() in ("true", "1", "yes"):
        return True
    return False


def review_export(store: Any, out: str | Path | None = None, dry_run: bool = False) -> list[dict[str, Any]]:
    """Write pending candidates to CSV (+ Markdown twin). Returns exported rows."""
    authors = {r.get("name", ""): r for r in store.read_all("authors")}
    rows = []
    for r in store.read_all("candidate_works"):
        if not needs_eyes(r):
            continue
        title = _j(r.get("title", {}))
        author = authors.get(r.get("author", ""), {})
        rows.append({
            "slug": r.get("slug", ""), "title_gu": r.get("title_gu", ""),
            "title_gujlish": title.get("gujlish", "") if isinstance(title, dict) else "",
            "author": r.get("author", ""), "deathYear": author.get("deathYear", ""),
            "deityId": r.get("deityId", ""), "formId": r.get("formId", ""),
            "occasionIds": r.get("occasionIds", ""), "confidence": r.get("confidence", ""),
            "reasons": r.get("reasons", ""), "sourceUrl": r.get("sourceUrl", ""),
            "licence": r.get("licence", ""), "gateReasons": r.get("gateReasons", ""),
            "reviewState": r.get("reviewState", ""),
            "needsLabelReview": r.get("needsLabelReview", ""),
            "decision": "", "correct_gujlish": "", "correct_deityId": "",
            "correct_formId": "", "note": "",
        })
    if dry_run:
        return rows
    dest = Path(out) if out else DEFAULT_EXPORT
    dest.parent.mkdir(parents=True, exist_ok=True)
    with open(dest, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=COLUMNS)
        w.writeheader()
        w.writerows(rows)
    md = dest.with_suffix(".md")
    lines = ["# Review queue", "", f"Exported {datetime.now(timezone.utc).isoformat()} — fill `decision` + correction columns, then `review-import`.", ""]
    for r in rows:
        lines.append(f"## {r['title_gu']} (`{r['slug']}`)")
        lines.append(f"- author: {r['author']} (d. {r['deathYear']}) | deity: {r['deityId']} | form: {r['formId']} | conf: {r['confidence']}")
        lines.append(f"- gate: {r['gateReasons']} | state: {r['reviewState']}")
        lines.append("")
    md.write_text("\n".join(lines), encoding="utf-8")
    return rows


def review_import(store: Any, path: str | Path, dry_run: bool = False) -> dict[str, Any]:
    """Apply human decisions from a reviewed CSV. Agent records only."""
    from src.pipeline.gate import approve_slug
    from src.pipeline.parse import slugify

    applied: list[str] = []
    refused: list[str] = []
    with open(path, newline="", encoding="utf-8") as f:
        decisions = list(csv.DictReader(f))
    rows = store.read_all("candidate_works")
    by_slug = {r.get("slug", ""): r for r in rows}
    for d in decisions:
        slug = (d.get("slug") or "").strip()
        decision = (d.get("decision") or "").strip().lower()
        if not slug or not decision:
            continue
        target = by_slug.get(slug)
        if target is None:
            refused.append(f"{slug}: unknown-slug")
            continue
        try:
            if decision == "approve":
                if not dry_run:
                    approve_slug(store, slug, by="review-import")
                    rows = store.read_all("candidate_works")
                    by_slug = {r.get("slug", ""): r for r in rows}
                applied.append(f"{slug}: approved")
            elif decision in ("correct", "fix"):
                new_title = (d.get("correct_gujlish") or "").strip()
                new_deity = (d.get("correct_deityId") or "").strip()
                new_form = (d.get("correct_formId") or "").strip()
                if new_title:
                    title = _j(target.get("title", {}))
                    if isinstance(title, dict):
                        title["gujlish"] = new_title
                        target["title"] = json.dumps(title, ensure_ascii=False)
                    new_slug = slugify(new_title)
                    if new_slug and new_slug != slug:
                        target["slug"] = new_slug
                        by_slug[new_slug] = target
                    target["needsLabelReview"] = False
                if new_deity:
                    target["deityId"] = new_deity
                if new_form:
                    target["formId"] = new_form
                if not dry_run:
                    _save(store, rows)
                applied.append(f"{slug}: corrected")
            else:
                refused.append(f"{slug}: unknown-decision:{decision}")
        except ValueError as e:
            refused.append(f"{slug}: {e}")
    return {"applied": applied, "refused": refused}


def _save(store: Any, rows: list[dict[str, Any]]) -> None:
    """Persist candidate rows (CSV merge / Mongo upsert)."""
    if getattr(store, "name", "csv") == "mongo":
        import os as _os

        from src.common.db import get_mongo_client

        db = get_mongo_client()[_os.environ.get("MONGODB_DB", "bhaktivani")]
        for r in rows:
            db["candidate_works"].update_one({"slug": r.get("slug")}, {"$set": r}, upsert=True)
    else:
        store.replace_all("candidate_works", rows)
