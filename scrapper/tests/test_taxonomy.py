"""Step 2 tests: taxonomy JSONs valid, seed idempotent. No network."""

import json
from pathlib import Path

import jsonschema

from src.common.storage import CsvStore
from src.pipeline.seed_taxonomy import check_dual_labels, load_taxonomy_files, seed_taxonomy

TAX = Path(__file__).resolve().parents[1] / "data" / "taxonomy"
SCHEMA = json.loads((Path(__file__).resolve().parents[1] / "schemas" / "taxonomy.json").read_text(encoding="utf-8"))


def test_all_taxonomy_files_have_dual_labels() -> None:
    data = load_taxonomy_files()
    assert set(data) == {"deities", "occasions", "forms"}
    for collection, rows in data.items():
        assert len(rows) > 0
        check_dual_labels(rows, collection)
        for row in rows:
            if collection == "deities":
                jsonschema.validate(row, SCHEMA)


def test_no_duplicate_ids() -> None:
    for collection, rows in load_taxonomy_files().items():
        ids = [r["id"] for r in rows]
        assert len(ids) == len(set(ids)), f"dup in {collection}"


def test_fixed_gujlish_spelling() -> None:
    """Mataji spelling must be fixed (never Mataaji)."""
    text = (TAX / "deities.json").read_text(encoding="utf-8")
    assert "Mataji" in text
    assert "Mataaji" not in text


def test_seed_csv_idempotent(tmp_path) -> None:
    store = CsvStore(base=tmp_path)
    first = seed_taxonomy(store)
    second = seed_taxonomy(store)
    assert first == second
    assert first["deities"] >= 17
    assert first["forms"] >= 20
    assert len(store.read_all("deities")) == first["deities"]


def test_seed_dry_run_writes_nothing(tmp_path) -> None:
    store = CsvStore(base=tmp_path)
    counts = seed_taxonomy(store, dry_run=True)
    assert counts["deities"] >= 17
    assert list(tmp_path.glob("*.csv")) == []
