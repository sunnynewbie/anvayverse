"""Registry tests. No network: session is faked."""

from src.common.storage import CsvStore
from src.sources.registry import check_sources, load_sources, robots_allows


class FakeResp:
    def __init__(self, text: str, status_code: int = 200) -> None:
        self.text = text
        self.status_code = status_code


class FakeSession:
    def __init__(self, text: str) -> None:
        self._text = text
        self.urls: list[str] = []

    def get(self, url: str, timeout: int = 20) -> FakeResp:
        self.urls.append(url)
        return FakeResp(self._text)


def test_load_sources_has_tier1() -> None:
    sources = load_sources()
    tier1 = [s for s in sources if s["tier"] == 1]
    assert len(tier1) == 5
    names = {s["name"] for s in sources}
    assert {"wikidata", "gu-wikisource", "commons"} <= names
    for s in tier1:
        assert s["allowed"] is True


def test_robots_allows_api() -> None:
    assert robots_allows("User-agent: *\nDisallow: /search\n") is True
    assert robots_allows("User-agent: *\nDisallow: /\n") is False
    assert robots_allows("User-agent: *\nDisallow: /w/\n", path="/w/api.php") is False


def test_check_sources_dry_run_no_network(tmp_path) -> None:
    store = CsvStore(base=tmp_path)
    records = check_sources(store, dry_run=True)
    assert len(records) == len(load_sources())
    assert list(tmp_path.glob("*.csv")) == []


def test_check_sources_persists_csv(tmp_path, monkeypatch) -> None:
    monkeypatch.setenv("MONGODB_DB", "bhaktivani-test")
    store = CsvStore(base=tmp_path)
    session = FakeSession("User-agent: *\nDisallow: /search\n")
    records = check_sources(store, session=session, dry_run=False)  # type: ignore[arg-type]
    assert len(records) == len(load_sources())
    allowed = [r for r in records if r.get("allowed")]
    assert all(r["robotsChecked"] for r in allowed)
    pending = [r for r in records if not r.get("allowed")]
    assert pending and all(r["needsHumanReview"] and not r["robotsChecked"] for r in pending)
    assert len(store.read_all("source_registry")) == len(records)
    # idempotent rerun
    check_sources(store, session=session, dry_run=False)  # type: ignore[arg-type]
    assert len(store.read_all("source_registry")) == len(records)


def test_check_sources_flags_disallow_no_bypass(tmp_path) -> None:
    store = CsvStore(base=tmp_path)
    session = FakeSession("User-agent: *\nDisallow: /\n")
    records = check_sources(store, session=session, dry_run=False)  # type: ignore[arg-type]
    allowed = [r for r in records if r.get("allowed")]
    assert allowed
    assert all(r["robotsChecked"] and r["robotsAllowed"] is False for r in allowed)
    assert all(r["needsHumanReview"] for r in records)
    assert len(store.read_all("source_registry")) == len(records)
