"""Storage abstraction: csv (default, no DB) or mongo (opt-in, unwired).

CSV files in data/csv/<collection>.csv mirror Mongo collections.
"""

from __future__ import annotations

import csv
import os
from pathlib import Path
from typing import Any, Protocol

# works rows carry full stanza JSON; raise the csv module ceiling once.
try:
    csv.field_size_limit(2 ** 31 - 1)
except (OverflowError, ValueError):
    pass

DEFAULT_CSV_DIR = Path(__file__).resolve().parents[2] / "data" / "csv"


def backend_name() -> str:
    """Return active backend: 'csv' (default) or 'mongo'."""
    return os.environ.get("STORAGE_BACKEND", "csv").strip().lower() or "csv"


def csv_dir() -> Path:
    """Return CSV directory, creating it idempotently."""
    d = Path(os.environ.get("CSV_DIR", str(DEFAULT_CSV_DIR)))
    d.mkdir(parents=True, exist_ok=True)
    return d


class Store(Protocol):
    """Minimal store interface used by the pipeline."""

    name: str

    def ping(self) -> bool:
        ...

    def append(self, collection: str, row: dict[str, Any]) -> None:
        ...

    def read_all(self, collection: str) -> list[dict[str, Any]]:
        ...


class CsvStore:
    """CSV-backed store. No external service required."""

    name = "csv"

    def __init__(self, base: Path | None = None) -> None:
        self.base = base or csv_dir()

    def _path(self, collection: str) -> Path:
        return self.base / f"{collection}.csv"

    def ping(self) -> bool:
        self.base.mkdir(parents=True, exist_ok=True)
        return self.base.is_dir()

    def append(self, collection: str, row: dict[str, Any]) -> None:
        """Append a row. Evolves the header when new keys appear (old rows get '')."""
        import json as _json

        path = self._path(collection)
        flat = {k: (v if isinstance(v, str) else _json.dumps(v, ensure_ascii=False))
                for k, v in row.items() if v is not None}
        flat = {k: (v if v is not None else "") for k, v in flat.items()}
        path.parent.mkdir(parents=True, exist_ok=True)
        if not path.exists() or path.stat().st_size == 0:
            with open(path, "w", newline="", encoding="utf-8") as f:
                writer = csv.DictWriter(f, fieldnames=list(flat.keys()))
                writer.writeheader()
                writer.writerow(flat)
            return
        with open(path, newline="", encoding="utf-8") as f:
            reader = csv.DictReader(f)
            fields = list(reader.fieldnames or [])
            old_rows = list(reader)
        if any(k not in fields for k in flat):
            fields = fields + [k for k in flat if k not in fields]
            with open(path, "w", newline="", encoding="utf-8") as f:
                writer = csv.DictWriter(f, fieldnames=fields)
                writer.writeheader()
                for r in old_rows:
                    writer.writerow({k: r.get(k, "") for k in fields})
        with open(path, "a", newline="", encoding="utf-8") as f:
            writer = csv.DictWriter(f, fieldnames=fields)
            writer.writerow({k: flat.get(k, "") for k in fields})

    def read_all(self, collection: str) -> list[dict[str, Any]]:
        path = self._path(collection)
        if not path.exists():
            return []
        with open(path, newline="", encoding="utf-8") as f:
            return list(csv.DictReader(f))

    def replace_all(self, collection: str, rows: list[dict[str, Any]]) -> None:
        """Overwrite collection CSV idempotently (sorted write, same output on rerun)."""
        import json as _json

        path = self._path(collection)
        path.parent.mkdir(parents=True, exist_ok=True)
        if not rows:
            if path.exists():
                path.unlink()
            return
        fieldnames = sorted({k for r in rows for k in r.keys()})
        flat_rows = [
            {k: (r.get(k) if isinstance(r.get(k), str) or r.get(k) is None else _json.dumps(r.get(k), ensure_ascii=False)) for k in fieldnames}
            for r in sorted(rows, key=lambda r: str(r.get("id", "")))
        ]
        with open(path, "w", newline="", encoding="utf-8") as f:
            writer = csv.DictWriter(f, fieldnames=fieldnames)
            writer.writeheader()
            writer.writerows(flat_rows)


class MongoStore:
    """Mongo-backed store. Only used when explicitly wired."""

    name = "mongo"

    def __init__(self, uri: str | None = None, db_name: str | None = None) -> None:
        self._uri = uri or os.environ.get("MONGODB_URI", "")
        self._db_name = db_name or os.environ.get("MONGODB_DB", "bhaktivani")

    def ping(self) -> bool:
        from .db import get_mongo_client

        client = get_mongo_client(self._uri or None)
        client.admin.command("ping")
        return True

    def append(self, collection: str, row: dict[str, Any]) -> None:
        from .db import get_mongo_client

        client = get_mongo_client(self._uri or None)
        client[self._db_name][collection].insert_one(row)

    def read_all(self, collection: str) -> list[dict[str, Any]]:
        from .db import get_mongo_client

        client = get_mongo_client(self._uri or None)
        return list(client[self._db_name][collection].find())


def get_store() -> Store:
    """Return the active store. Defaults to CSV; mongo only if wired."""
    if backend_name() == "mongo":
        return MongoStore()
    return CsvStore()
