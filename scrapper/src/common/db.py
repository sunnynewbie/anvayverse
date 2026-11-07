"""MongoDB helper. Kept but NOT wired by default (Step 1).

Nothing connects on import. Callers must opt in via
STORAGE_BACKEND=mongo + MONGODB_URI. CSV is the default path.
"""

from __future__ import annotations

import json
import os
from pathlib import Path
from typing import Any

SCHEMAS_DIR = Path(__file__).resolve().parents[2] / "schemas"


def load_schema(name: str) -> dict[str, Any]:
    """Load a JSON Schema validator by collection name."""
    path = SCHEMAS_DIR / f"{name}.json"
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def get_mongo_client(uri: str | None = None):  # type: ignore[no-untyped-def]
    """Create a MongoClient. Raises if MONGODB_URI is missing.

    Never called in csv mode. Import of pymongo is lazy so csv
    mode works without a live DB.
    """
    uri = uri or os.environ.get("MONGODB_URI", "")
    if not uri:
        raise RuntimeError("MONGODB_URI is not set (mongo backend is unwired by default).")
    from pymongo import MongoClient

    return MongoClient(uri, serverSelectionTimeoutMS=5000)


def ensure_validators(db, dry_run: bool = False) -> list[str]:
    """Apply $jsonSchema validators on collection creation (idempotent).

    In dry-run mode, only reports what would be applied.
    """
    from pymongo.errors import CollectionInvalid

    applied: list[str] = []
    for schema_file in sorted(SCHEMAS_DIR.glob("*.json")):
        name = schema_file.stem
        if name == "taxonomy":
            # taxonomy.json validates single labels, not a collection; skip.
            continue
        schema = json.loads(schema_file.read_text(encoding="utf-8"))
        if dry_run:
            applied.append(name)
            continue
        try:
            db.create_collection(name, validator={"$jsonSchema": _to_mongo_schema(schema)})
        except CollectionInvalid:
            db.command({"collMod": name, "validator": {"$jsonSchema": _to_mongo_schema(schema)}})
        applied.append(name)
    return applied


def _to_mongo_schema(schema: dict[str, Any]) -> dict[str, Any]:
    """Adapt a JSON Schema draft-07 dict for Mongo $jsonSchema.

    Mongo $jsonSchema does not accept "integer" in `type` (BASN alias "int"
    belongs in `bsonType`). Recurses into nested objects/arrays and strips
    keys Mongo rejects ($schema/title/description).
    """

    def convert(value: Any) -> Any:
        if isinstance(value, dict):
            out: dict[str, Any] = {}
            for k, v in value.items():
                if k in ("$schema", "title", "description"):
                    continue
                if k == "type":
                    # Move integer/int types to bsonType (Mongo requirement)
                    if v == "integer":
                        out["bsonType"] = "int"
                    elif isinstance(v, list) and any(t == "integer" for t in v):
                        out["bsonType"] = ["int" if t == "integer" else t for t in v]
                    else:
                        out[k] = v
                else:
                    out[k] = convert(v)
            return out
        if isinstance(value, list):
            return [convert(v) for v in value]
        return value

    return convert(schema)
