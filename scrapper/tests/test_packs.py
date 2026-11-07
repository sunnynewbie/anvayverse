"""Packs + takedown tests. No network."""

import json

import pytest

from src.pipeline.packs import block_slug, build_packs, eligible_work


def work(slug: str, deity: str = "D05", status: str = "licensed") -> dict:
    return {"slug": slug, "deityId": deity, "status": status,
            "stanzas": [{"order": 1, "text": "verse"}]}


class FakeStore:
    name = "csv"

    def __init__(self, works: list[dict] | None = None) -> None:
        self.files: dict[str, list[dict]] = {"works": [dict(w) for w in (works or [])]}

    def read_all(self, collection: str) -> list[dict]:
        return [dict(r) for r in self.files.get(collection, [])]

    def replace_all(self, collection: str, rows: list[dict]) -> None:
        self.files[collection] = [dict(r) for r in rows]

    def append(self, collection: str, row: dict) -> None:
        self.files.setdefault(collection, []).append(dict(row))


def test_eligible_refuses_blocked_pending_empty() -> None:
    assert eligible_work(work("a"))[0] is True
    assert eligible_work(work("b", status="blocked"))[0] is False
    assert eligible_work(work("c", status="pending"))[0] is False
    assert eligible_work(work("d", status="licensed") | {"stanzas": []})[0] is False


def test_build_packs_groups_and_manifest(tmp_path) -> None:
    store = FakeStore([work("a", "D05"), work("b", "D04"), work("c", "D05", "blocked")])
    res = build_packs(store, out=tmp_path, dry_run=False)
    assert res == {"packs": ["D04", "D05"], "works": 2,
                   "skipped": [{"slug": "c", "reason": "status-blocked-not-publishable"}]}
    assert json.loads((tmp_path / "D05.json").read_text())["works"][0]["slug"] == "a"
    assert json.loads((tmp_path / "index.json").read_text())["works"] == 2


def test_build_packs_dry_run_writes_nothing(tmp_path) -> None:
    store = FakeStore([work("a")])
    res = build_packs(store, out=tmp_path, dry_run=True)
    assert res["works"] == 1 and list(tmp_path.glob("*.json")) == []


def test_build_packs_removes_stale(tmp_path) -> None:
    (tmp_path / "D09.json").write_text("{}")
    store = FakeStore([work("a", "D05")])
    build_packs(store, out=tmp_path)
    assert not (tmp_path / "D09.json").exists()


def test_block_requires_reason() -> None:
    with pytest.raises(ValueError):
        block_slug(FakeStore([work("a")]), "a", " ")


def test_block_unknown_slug() -> None:
    with pytest.raises(ValueError):
        block_slug(FakeStore(), "nope", "spam")


def test_block_status_version_rebuild(tmp_path) -> None:
    store = FakeStore([work("a", "D05"), work("b", "D05")])
    import os

    os.environ["PACK_DIR"] = str(tmp_path)
    try:
        build_packs(store)
        assert (tmp_path / "D05.json").exists()
        res = block_slug(store, "a", "test-takedown", dry_run=False)
        assert res["status"] == "blocked"
        assert store.files["works"][0]["status"] == "blocked"
        assert len(store.files["contentVersions"]) == 1
        pack = json.loads((tmp_path / "D05.json").read_text())
        assert [w["slug"] for w in pack["works"]] == ["b"]  # blocked gone from pack
    finally:
        del os.environ["PACK_DIR"]
