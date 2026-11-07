"""Storage tests: CSV works without DB; mongo stays unwired without URI."""

import os

from src.common.storage import CsvStore, backend_name, get_store


def test_default_backend_is_csv(monkeypatch) -> None:
    monkeypatch.delenv("STORAGE_BACKEND", raising=False)
    assert backend_name() == "csv"
    assert get_store().name == "csv"


def test_csv_append_read_roundtrip(tmp_path) -> None:
    store = CsvStore(base=tmp_path)
    assert store.ping() is True
    assert store.read_all("works") == []
    store.append("works", {"slug": "a", "title": "x"})
    rows = store.read_all("works")
    assert len(rows) == 1
    assert rows[0]["slug"] == "a"


def test_csv_append_evolves_header_without_losing(tmp_path) -> None:
    store = CsvStore(base=tmp_path)
    store.append("t", {"a": "1"})
    store.append("t", {"a": "2", "b": "1942"})
    rows = store.read_all("t")
    assert len(rows) == 2
    assert rows[0]["a"] == "1" and rows[0]["b"] == ""
    assert rows[1]["b"] == "1942"


def test_mongo_unwired_without_uri(monkeypatch) -> None:
    monkeypatch.setenv("STORAGE_BACKEND", "mongo")
    monkeypatch.delenv("MONGODB_URI", raising=False)
    store = get_store()
    assert store.name == "mongo"
    try:
        store.ping()
    except RuntimeError as e:
        assert "MONGODB_URI" in str(e)
        return
    raise AssertionError("mongo ping without URI should fail loudly")
