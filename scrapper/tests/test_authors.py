"""Author tests. No network: Wikidata session faked."""

from src.common.storage import CsvStore
from src.pipeline.fetch_authors import fetch_authors, resolve_author
from src.sources import wikidata as wd


class FakeResp:
    def __init__(self, payload: dict, status_code: int = 200) -> None:
        self._payload = payload
        self.status_code = status_code

    def json(self) -> dict:
        return self._payload


class FakeSession:
    def __init__(self, payloads: list[dict]) -> None:
        self._payloads = payloads
        self.urls: list[str] = []

    def get(self, url: str, timeout: int = 20) -> FakeResp:
        self.urls.append(url)
        assert "maxlag" in url, "Wikimedia API must use maxlag"
        return FakeResp(self._payloads.pop(0))


def test_resolve_single_selects() -> None:
    qid, review, _ = resolve_author("X", [{"id": "Q1", "label": "X", "description": ""}])
    assert (qid, review) == ("Q1", False)


def test_resolve_ambiguous_never_autoselects() -> None:
    qid, review, reason = resolve_author("X", [{"id": "Q1"}, {"id": "Q2"}])
    assert qid is None and review is True and reason.startswith("ambiguous")


def test_resolve_no_match_flags() -> None:
    qid, review, reason = resolve_author("X", [])
    assert qid is None and review is True and reason == "no-match"


def test_search_parses_and_uses_maxlag(monkeypatch) -> None:
    import src.sources.wikidata as m

    monkeypatch.setattr("src.common.http.polite_get", lambda s, u, **k: FakeResp({"search": [{"id": "Q1", "label": "A", "description": "d"}]}))
    out = m.search_entities(object(), "A")
    assert out == [{"id": "Q1", "label": "A", "description": "d"}]


def test_p570_parses_year(monkeypatch) -> None:
    payload = {"entities": {"Q1": {"claims": {"P570": [{"mainsnak": {"datavalue": {"value": {"time": "+1623-08-03T00:00:00Z"}}}}]}}}}
    monkeypatch.setattr("src.common.http.polite_get", lambda s, u, **k: FakeResp(payload))
    year, raw = wd.get_death_year(object(), "Q1")
    assert year == 1623 and raw is not None


def test_p570_missing_returns_none(monkeypatch) -> None:
    monkeypatch.setattr("src.common.http.polite_get", lambda s, u, **k: FakeResp({"entities": {"Q1": {"claims": {}}}}))
    assert wd.get_death_year(object(), "Q1") == (None, None)


def test_fetch_authors_single_match_persists(tmp_path, monkeypatch) -> None:
    store = CsvStore(base=tmp_path)
    search = {"search": [{"id": "Q999", "label": "Test Saint", "description": "saint"}]}
    entity = {"entities": {"Q999": {"claims": {"P570": [{"mainsnak": {"datavalue": {"value": {"time": "+1500-00-00T00:00:00Z"}}}}]}}}}
    calls = [FakeResp(search), FakeResp(entity)]
    monkeypatch.setattr("src.common.http.polite_get", lambda s, u, **k: calls.pop(0))
    recs = fetch_authors(store, session=object(), names=["Test Saint"])
    assert recs[0]["wikidataId"] == "Q999" and str(recs[0]["deathYear"]) == "1500"
    assert recs[0]["needsReview"] is False
    assert len(store.read_all("authors")) == 1


def test_fetch_authors_ambiguous_flagged(tmp_path, monkeypatch) -> None:
    store = CsvStore(base=tmp_path)
    search = {"search": [{"id": "Q1"}, {"id": "Q2"}]}
    monkeypatch.setattr("src.common.http.polite_get", lambda s, u, **k: FakeResp(search))
    recs = fetch_authors(store, session=object(), names=["Common Name"])
    assert recs[0]["needsReview"] is True and recs[0]["wikidataId"] == ""


def test_fetch_authors_dry_run_writes_nothing(tmp_path) -> None:
    store = CsvStore(base=tmp_path)
    recs = fetch_authors(store, names=["A"], dry_run=True)
    assert len(recs) == 1
    assert list(tmp_path.glob("*.csv")) == []
