"""Reprocess exported CSV -> raw_sources with cross-connections to deities/forms.

Reads a CSV with columns:
  title_gu, title_gujlish, content, relation, deity_gu, deity_gujlish,
  form_gu, form_gujlish, source_url, licence, language,
  occasion_ids, author, author_death_year

Resolves deity/form names to taxonomy IDs (many-to-many, duplication allowed).
Dedupes by source_url. Append-only: never edits existing raw_sources records.
"""
from __future__ import annotations

import csv
import hashlib
import json
import os
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from src.common.logging import get_logger

log = get_logger("reprocess_csv")

TAXONOMY_DIR = Path(__file__).resolve().parents[2] / "data" / "taxonomy"

REQUIRED_COLUMNS = {"title_gu", "title_gujlish", "content", "source_url"}


def _load_taxonomy(name: str) -> list[dict[str, Any]]:
    path = TAXONOMY_DIR / f"{name}.json"
    if not path.exists():
        log.warning("taxonomy file missing: %s", path)
        return []
    return json.loads(path.read_text(encoding="utf-8"))


def _match_deity(gu: str, gujlish: str, taxonomy: list[dict[str, Any]]) -> list[str]:
    """Match deity by exact gu or gujlish name (case-insensitive). Returns list of IDs."""
    if not gu and not gujlish:
        return []
    ids = []
    gu_l = (gu or "").strip().lower()
    gj_l = (gujlish or "").strip().lower()
    for item in taxonomy:
        item_gu = (item.get("gu") or "").strip().lower()
        item_gj = (item.get("gujlish") or "").strip().lower()
        if (gu_l and gu_l == item_gu) or (gj_l and gj_l == item_gj):
            ids.append(item["id"])
    return ids


def _match_form(gu: str, gujlish: str, taxonomy: list[dict[str, Any]]) -> list[str]:
    """Match form by exact gu or gujlish name (case-insensitive). Returns list of IDs."""
    if not gu and not gujlish:
        return []
    ids = []
    gu_l = (gu or "").strip().lower()
    gj_l = (gujlish or "").strip().lower()
    for item in taxonomy:
        item_gu = (item.get("gu") or "").strip().lower()
        item_gj = (item.get("gujlish") or "").strip().lower()
        if (gu_l and gu_l == item_gu) or (gj_l and gj_l == item_gj):
            ids.append(item["id"])
    return ids


def _existing_urls(store: Any) -> set[str]:
    """Collect all source URLs already in raw_sources (for dedupe)."""
    rows = store.read_all("raw_sources")
    urls = set()
    for r in rows:
        url = r.get("url") or r.get("source_url") or ""
        if url:
            urls.add(url.strip())
    return urls


def _build_record(row: dict[str, str], deity_ids: list[str], form_ids: list[str],
                  source_batch: str) -> dict[str, Any]:
    content = row.get("content", "")
    url = row.get("source_url", "").strip()
    title = row.get("title_gu", "").strip()
    title_gujlish = row.get("title_gujlish", "").strip()
    licence = row.get("licence", "").strip()
    language = row.get("language", "").strip()
    relation = row.get("relation", "").strip()
    author = row.get("author", "").strip()
    author_death_year_str = row.get("author_death_year", "").strip()
    occasion_ids_str = row.get("occasion_ids", "").strip()

    # Derive relation if not set
    if not relation:
        has_deity = bool(deity_ids)
        has_form = bool(form_ids)
        if has_deity and has_form:
            relation = "both"
        elif has_deity:
            relation = "deity"
        elif has_form:
            relation = "form"
        else:
            relation = "none"

    # Parse occasion_ids (comma-separated)
    occasion_ids = [s.strip() for s in occasion_ids_str.split(",") if s.strip()] if occasion_ids_str else []

    # Parse author_death_year
    author_death_year: int | None = None
    if author_death_year_str:
        try:
            author_death_year = int(author_death_year_str)
        except ValueError:
            author_death_year = None

    content_hash = hashlib.sha256(content.encode("utf-8")).hexdigest()[:16]
    now = datetime.now(timezone.utc).isoformat()

    return {
        "url": url,
        "title": title,
        "title_gujlish": title_gujlish,
        "content": content,
        "relation": relation,
        "deityIds": deity_ids,
        "formIds": form_ids,
        "licence": licence,
        "language": language,
        "occasionIds": occasion_ids,
        "author": author,
        "authorDeathYear": author_death_year,
        "hash": content_hash,
        "sourceBatch": source_batch,
        "retrievedAt": now,
        "sourceName": "csv-reprocess",
    }


def reprocess_csv(store: Any, csv_path: str, dry_run: bool = False) -> dict[str, Any]:
    """Read CSV, resolve taxonomy, append to raw_sources. Returns summary dict."""
    path = Path(csv_path)
    if not path.exists():
        raise FileNotFoundError(f"CSV file not found: {csv_path}")

    with open(path, newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        fieldnames = reader.fieldnames or []
        missing = REQUIRED_COLUMNS - set(fieldnames)
        if missing:
            raise ValueError(f"CSV missing required columns: {missing}")
        rows = list(reader)

    deity_taxonomy = _load_taxonomy("deities")
    form_taxonomy = _load_taxonomy("forms")
    existing = _existing_urls(store)
    source_batch = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")

    appended = 0
    skipped_dup = 0
    skipped_match = 0
    errors: list[str] = []

    for i, row in enumerate(rows):
        url = (row.get("source_url") or "").strip()
        if not url:
            errors.append(f"row {i + 2}: empty source_url")
            continue

        if url in existing:
            skipped_dup += 1
            continue

        title = (row.get("title_gu") or "").strip()
        content = (row.get("content") or "").strip()
        if not title or not content:
            errors.append(f"row {i + 2}: missing title_gu or content")
            continue

        deity_gu = row.get("deity_gu", "")
        deity_gujlish = row.get("deity_gujlish", "")
        form_gu = row.get("form_gu", "")
        form_gujlish = row.get("form_gujlish", "")

        deity_ids = _match_deity(deity_gu, deity_gujlish, deity_taxonomy)
        form_ids = _match_form(form_gu, form_gujlish, form_taxonomy)

        if not deity_ids and not form_ids:
            skipped_match += 1

        record = _build_record(row, deity_ids, form_ids, source_batch)

        if dry_run:
            print(f"  [dry-run] would append url={url} deityIds={deity_ids} formIds={form_ids}")
        else:
            store.append("raw_sources", record)
            existing.add(url)

        appended += 1

    return {
        "appended": appended,
        "skipped_duplicate": skipped_dup,
        "skipped_no_match": skipped_match,
        "errors": errors,
        "sourceBatch": source_batch,
    }
