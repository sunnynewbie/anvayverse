"""Fetch-raw tests. No network: polite_get faked."""

from src.common.storage import CsvStore
from src.pipeline.fetch_raw import content_hash, fetch_titles


class FakeResp:
    def __init__(self, payload: dict, status_code: int = 200) -> None:
        self._payload = payload
        self.status_code = status_code

    def json(self) -> dict:
        return self._payload


def _page_payload(title: str, revid: int = 11, user: str = "U", text: str = "verse") -> dict:
    return {"query": {"pages": {"1": {"pageid": 1, "title": title,
            "revisions": [{"revid": revid, "user": user, "timestamp": "2020-01-01T00:00:00Z",
                            "slots": {"main": {"*": text}}}]}}}}


def test_hash_stable() -> None:
    assert content_hash("a") == content_hash("a")
    assert len(content_hash("a")) == 64


def test_fetch_appends_and_caches_unchanged(tmp_path, monkeypatch) -> None:
    store = CsvStore(base=tmp_path)
    monkeypatch.setattr("src.common.http.polite_get", lambda s, u, **k: FakeResp(_page_payload("T")))
    first = fetch_titles(store, [("hi-wikisource", "T")])
    assert first[0]["status"] == "fetched"
    second = fetch_titles(store, [("hi-wikisource", "T")])
    assert second[0]["status"] == "skipped:unchanged"
    assert len(store.read_all("raw_sources")) == 1  # append-only, no dup


def test_fetch_missing_rejected_not_invented(tmp_path, monkeypatch) -> None:
    store = CsvStore(base=tmp_path)
    missing = {"query": {"pages": {"-1": {"title": "Nope", "missing": True}}}}
    monkeypatch.setattr("src.common.http.polite_get", lambda s, u, **k: FakeResp(missing))
    recs = fetch_titles(store, [("hi-wikisource", "Nope")])
    assert recs[0]["status"].startswith("rejected:")
    assert store.read_all("raw_sources") == []


def test_fetch_dry_run_writes_nothing(tmp_path) -> None:
    store = CsvStore(base=tmp_path)
    recs = fetch_titles(store, [("hi-wikisource", "T")], dry_run=True)
    assert recs[0]["status"] == "would-fetch"
    assert list(tmp_path.glob("*.csv")) == []
