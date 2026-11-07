"""Seed taxonomy (Step 2). Idempotent, works on csv + mongo."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

TAXONOMY_DIR = Path(__file__).resolve().parents[2] / "data" / "taxonomy"

FILES = {"deities": "deities.json", "occasions": "occasions.json", "forms": "forms.json"}


def load_taxonomy_files(base: Path = TAXONOMY_DIR) -> dict[str, list[dict[str, Any]]]:
    """Load deities/occasions/forms JSON files."""
    out: dict[str, list[dict[str, Any]]] = {}
    for collection, fname in FILES.items():
        with open(base / fname, encoding="utf-8") as f:
            data = json.load(f)
        if not isinstance(data, list):
            raise ValueError(f"{fname} must be a list")
        out[collection] = data
    return out


def check_dual_labels(rows: list[dict[str, Any]], collection: str) -> None:
    """Fail loudly if any label misses gu or gujlish."""
    for row in rows:
        if not row.get("gu") or not row.get("gujlish"):
            raise ValueError(f"{collection} missing gu/gujlish: {row.get('id')}")
        if not row.get("id"):
            raise ValueError(f"{collection} missing id: {row}")


def seed_taxonomy(store: Any, dry_run: bool = False) -> dict[str, int]:
    """Seed taxonomy idempotently. Returns counts per collection."""
    data = load_taxonomy_files()
    for collection, rows in data.items():
        check_dual_labels(rows, collection)
    ids: dict[str, int] = {}
    if dry_run:
        return {k: len(v) for k, v in data.items()}
    if getattr(store, "name", "csv") == "mongo":
        from src.common.db import get_mongo_client
        import os

        client = get_mongo_client()
        db = client[os.environ.get("MONGODB_DB", "bhaktivani")]
        for collection, rows in data.items():
            for row in rows:
                db[collection].update_one({"id": row["id"]}, {"$set": row}, upsert=True)
            ids[collection] = len(rows)
    else:
        for collection, rows in data.items():
            store.replace_all(collection, rows)
            ids[collection] = len(rows)
    return ids
