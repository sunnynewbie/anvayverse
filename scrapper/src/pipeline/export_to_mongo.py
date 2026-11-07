"""Export CSV files in data/csv/ to MongoDB collections.

Reads every *.csv, parses JSON-encoded fields, and upserts into MongoDB.
Upsert key per collection: slug or id (idempotent, safe to re-run).
"""
from __future__ import annotations

import csv
import json
import os
from pathlib import Path
from typing import Any

from src.common.logging import get_logger

log = get_logger("export_to_mongo")

# Upsert key per collection (field used to detect existing doc)
UPSERT_KEYS: dict[str, str] = {
    "works": "slug",
    "deities": "id",
    "occasions": "id",
    "forms": "id",
    "rightsRegister": "workSlug",
    "contentVersions": "version",
    "raw_sources": "url",
    "source_registry": "name",
    "candidate_works": "slug",
    "authors": "wikidataId",
}

# Fields that are JSON-encoded in CSV but stored as objects/arrays in Mongo
JSON_FIELDS: set[str] = {
    "title", "deity", "form", "label", "stanzas", "occasionIds",
    "gate", "reviewState", "deityIds", "formIds", "changes",
}


def _parse_cell(key: str, value: str) -> Any:
    """Parse a CSV cell. JSON-decode known fields, leave rest as strings."""
    if value is None or value == "":
        return None
    if key in JSON_FIELDS or (isinstance(value, str) and value[:1] in "[{"):
        try:
            return json.loads(value)
        except (json.JSONDecodeError, ValueError):
            return value
    # Try int for numeric-looking fields
    if isinstance(value, str) and value.isdigit() and key not in ("url", "sourceUrl"):
        try:
            return int(value)
        except ValueError:
            return value
    return value


def export_collection(store: Any, db: Any, collection: str, dry_run: bool = False) -> dict[str, int]:
    """Read one CSV collection and bulk upsert into MongoDB."""
    csv_path = Path(os.environ.get("CSV_DIR", "data/csv")) / f"{collection}.csv"
    if not csv_path.exists():
        return {"read": 0, "upserted": 0, "skipped": 0}

    with open(csv_path, newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        rows = list(reader)

    upsert_key = UPSERT_KEYS.get(collection, "slug")
    coll = db[collection]
    read = upserted = skipped = 0

    ops = []
    for row in rows:
        read += 1
        parsed: dict[str, Any] = {}
        for k, v in row.items():
            if k is None:
                continue
            parsed[k] = _parse_cell(k, v)

        key_val = parsed.get(upsert_key)
        if key_val is None or key_val == "":
            skipped += 1
            continue

        from pymongo import ReplaceOne
        ops.append(ReplaceOne({upsert_key: key_val}, parsed, upsert=True))

    if dry_run:
        return {"read": read, "upserted": len(ops), "skipped": skipped}

    # Bulk write in chunks of 500 to avoid message size limits
    from pymongo.errors import BulkWriteError
    for i in range(0, len(ops), 500):
        chunk = ops[i:i + 500]
        try:
            result = coll.bulk_write(chunk, ordered=False)
            upserted += result.upserted_count + result.modified_count
        except BulkWriteError as e:
            upserted += e.details.get("nUpserted", 0) + e.details.get("nModified", 0)
            log.error("bulk write partial error for %s: %s", collection, e.details.get("writeErrors", [])[:3])
            skipped += len(e.details.get("writeErrors", []))

    return {"read": read, "upserted": upserted, "skipped": skipped}


def export_all(dry_run: bool = False) -> dict[str, dict[str, int]]:
    """Export all CSV collections to MongoDB."""
    from src.common.db import get_mongo_client

    uri = os.environ.get("MONGODB_URI", "")
    if not uri:
        raise RuntimeError("MONGODB_URI is not set")

    client = get_mongo_client(uri)
    db_name = os.environ.get("MONGODB_DB", "bhaktivani")
    db = client[db_name]

    csv_dir = Path(os.environ.get("CSV_DIR", "data/csv"))
    csv_files = sorted(csv_dir.glob("*.csv"))
    collections = [f.stem for f in csv_files]

    results: dict[str, dict[str, int]] = {}
    for collection in collections:
        r = export_collection(None, db, collection, dry_run=dry_run)
        results[collection] = r

    client.close()
    return results
