"""Ebook tests. No network; fixtures only."""

from src.pipeline.chapterize import find_year, split_songs
from src.pipeline.fetch_ebook import fetch_ebook
from src.pipeline.gate import check_death_year

SAMPLE = """શિવ કીર્તનાવલી
પ્રકાશક: વિદ્યાપીઠ
૧૯૩૫

૧. શિવ સ્તુતિ
હર હર મહાદેવ ।
ઓમ નમઃ શિવાય ॥

૨. બીલીપત્ર
બીલી મંગલમ ।
શિવ શંકર ॥
"""


def test_find_year() -> None:
    assert find_year(SAMPLE) == "1935"
    assert find_year("no year here") == ""
    assert find_year("printed 1970 later") == ""


def test_split_songs_skips_front_matter() -> None:
    songs = split_songs(SAMPLE)
    assert [s["title"] for s in songs] == ["શિવ સ્તુતિ", "બીલીપત્ર"]
    assert "મહાદેવ" in songs[0]["text"]


def test_split_limit() -> None:
    assert len(split_songs(SAMPLE, limit=1)) == 1


class FakeResp:
    def __init__(self, text: str, status_code: int = 200) -> None:
        self.text = text
        self.status_code = status_code


class FakeStore:
    name = "csv"

    def __init__(self) -> None:
        self.files: dict[str, list[dict]] = {}

    def read_all(self, collection: str) -> list[dict]:
        return [dict(r) for r in self.files.get(collection, [])]

    def replace_all(self, collection: str, rows: list[dict]) -> None:
        self.files[collection] = [dict(r) for r in rows]

    def append(self, collection: str, row: dict) -> None:
        self.files.setdefault(collection, []).append(dict(row))


def _item(tmp_path, **kw) -> str:
    import yaml

    src = {"name": "test-book", "fileUrl": "http://x/y.txt",
           "termsUrl": "http://x", "siteUrl": "http://x",
           "allowed": True}
    src.update(kw)
    cfg = {"sources": [src]}
    p = tmp_path / "sources.yaml"
    p.write_text(yaml.safe_dump(cfg), encoding="utf-8")
    return str(p)


def test_fetch_ebook_stores_songs_with_year(tmp_path, monkeypatch) -> None:
    import src.pipeline.fetch_ebook as m

    monkeypatch.setattr(m, "CONFIG", tmp_path / "sources.yaml")
    _item(tmp_path)
    monkeypatch.setattr("src.common.http.polite_get", lambda s, u, **k: FakeResp(SAMPLE))
    store = FakeStore()
    res = fetch_ebook(store, "test-book", limit=5)
    assert res["year"] == "1935" and res["fetched"] == 2
    rows = store.files["raw_sources"]
    assert rows[0]["bookYear"] == "1935" and rows[0]["traditional"] is True
    assert rows[0]["licence"] == "TBD-pending-gate"
    # rerun skips unchanged
    res2 = fetch_ebook(store, "test-book", limit=5)
    assert (res2["fetched"], res2["skipped"]) == (0, 2)


def test_fetch_ebook_refuses_disallowed(tmp_path, monkeypatch) -> None:
    import src.pipeline.fetch_ebook as m

    monkeypatch.setattr(m, "CONFIG", tmp_path / "sources.yaml")
    _item(tmp_path, allowed=False)
    try:
        fetch_ebook(FakeStore(), "test-book")
    except PermissionError:
        return
    raise AssertionError("disallowed item must raise")


def test_fetch_ebook_sha_mismatch(tmp_path, monkeypatch) -> None:
    import src.pipeline.fetch_ebook as m

    monkeypatch.setattr(m, "CONFIG", tmp_path / "sources.yaml")
    _item(tmp_path, fileSha1="deadbeef")
    monkeypatch.setattr("src.common.http.polite_get", lambda s, u, **k: FakeResp(SAMPLE))
    try:
        fetch_ebook(FakeStore(), "test-book")
    except ValueError as e:
        assert "sha1" in str(e)
        return
    raise AssertionError("sha mismatch must raise")


def test_fetch_ebook_known_year_fallback(tmp_path, monkeypatch) -> None:
    import src.pipeline.fetch_ebook as m

    monkeypatch.setattr(m, "CONFIG", tmp_path / "sources.yaml")
    _item(tmp_path, knownYear=1942, yearNote="dli-record")
    monkeypatch.setattr("src.common.http.polite_get", lambda s, u, **k: FakeResp("no year here\n\n૧. ગીત\nપદ પદ પદ"))
    store = FakeStore()
    res = fetch_ebook(store, "test-book", limit=5)
    assert res["year"] == "1942" and res["yearSource"] == "metadata:dli-record"


def test_gate_traditional_year_arm() -> None:
    ok, reason = check_death_year("", {}, {"traditional": True, "bookYear": "1942"})
    assert ok and "1942" in reason
    ok, _ = check_death_year("", {}, {"traditional": True, "bookYear": ""})
    assert not ok
    ok, _ = check_death_year("", {}, {"traditional": True, "bookYear": "2000"})
    assert not ok


def test_download_mirror_fallback(monkeypatch) -> None:
    from src.sources import archive_org as m

    monkeypatch.setattr("src.common.http.polite_get",
                        lambda s, u, **k: FakeResp("verse", 500 if "archive.org/download" in u else 200))
    text, _ = m.download_text(object(), "https://archive.org/download/ITEM/f.txt")
    assert text == "verse"
