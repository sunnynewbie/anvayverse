"""Publish tests. No network; refusal paths are the point."""

from src.pipeline.publish import eligible, publish_all, to_rights, to_work


def cand(**kw) -> dict:
    base = {"slug": "s", "author": "A", "licence": "CC BY-SA",
            "title": {"gu": "T", "gujlish": "T"}, "title_gu": "T",
            "deityId": "D05", "deity": {"gu": "g", "gujlish": "x"},
            "formId": "bhajan", "form": {"gu": "g", "gujlish": "x"},
            "occasionIds": [], "language": "gu", "status": "parsed",
            "reviewState": "approved", "gatePassed": True, "approvedBy": "human",
            "sourceUrl": "u", "revisionId": "1",
            "gate": {"authorDeathYear": True, "licence": True, "noModernContent": True,
                     "provenance": True, "humanApproved": True},
            "stanzas": [{"order": 1, "label": {"gu": "", "gujlish": ""},
                         "text": "verse", "iast": "verse", "meaning": None, "isRefrain": False}]}
    base.update(kw)
    return base


AUTHORS = {"A": {"name": "A", "wikidataId": "Q1", "deathYear": "1623",
                 "deathDateRaw": "+1623", "sourceUrl": "https://www.wikidata.org/wiki/Q1"}}


def test_eligible_requires_everything() -> None:
    assert eligible(cand())[0] is True
    ok, reason = eligible(cand(reviewState="gate_passed"))
    assert not ok and "not-approved" in reason
    g = dict(cand()["gate"])
    g["humanApproved"] = False
    ok, reason = eligible(cand(gate=g))
    assert not ok and reason == "gate-humanApproved-false"


def test_string_bools_from_csv() -> None:
    assert eligible(cand(gatePassed="False")) == (False, "gate-not-passed")
    assert eligible(cand(gatePassed="True"))[0] is True


def test_work_shape_and_rights() -> None:
    w = to_work(cand(), AUTHORS)
    assert w["status"] == "licensed" and w["authorId"] == "Q1"
    assert all(s["meaning"] is None for s in w["stanzas"])
    r = to_rights(cand(), AUTHORS)
    assert r["authorDeathYear"] == "1623" and r["checkedBy"] == "human"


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


def test_publish_copies_approved_refuses_rest() -> None:
    store = FakeStore()
    store.files["authors"] = [dict(AUTHORS["A"])]
    store.files["candidate_works"] = [cand(), cand(slug="no", reviewState="tagged")]
    res = publish_all(store)
    assert res["published"] == ["s"] and res["version"] == 1
    assert res["refused"] == [{"slug": "no", "reason": "state-tagged-not-approved"}]
    assert len(store.files["works"]) == 1 and len(store.files["rightsRegister"]) == 1


def test_publish_idempotent_no_bump() -> None:
    store = FakeStore()
    store.files["authors"] = [dict(AUTHORS["A"])]
    store.files["candidate_works"] = [cand()]
    first = publish_all(store)
    second = publish_all(store)
    assert (first["version"], second["version"]) == (1, 1)
    assert len(store.files["contentVersions"]) == 1


def test_publish_dry_run_writes_nothing() -> None:
    store = FakeStore()
    store.files["authors"] = [dict(AUTHORS["A"])]
    store.files["candidate_works"] = [cand()]
    res = publish_all(store, dry_run=True)
    assert res["published"] == ["s"] and store.files.get("works") is None


def test_publish_form_filter_and_deity_gate() -> None:
    store = FakeStore()
    store.files["authors"] = [dict(AUTHORS["A"])]
    store.files["candidate_works"] = [
        cand(), cand(slug="k", formId="kirtan"),
        cand(slug="u", deityId=""),
    ]
    res = publish_all(store, forms=["bhajan", "kirtan"], require_deity=True)
    assert res["published"] == ["s", "k"]
    assert res["skipped"] == [{"slug": "u", "reason": "deity-unknown"}]


def test_gate_source_licence_fallback(tmp_path, monkeypatch) -> None:
    import yaml

    from src.pipeline.gate import compute_gate

    cfg = {"sources": [{"name": "srcbook", "licence": "public domain",
                        "termsUrl": "u", "tier": 2, "allowed": True}]}
    p = tmp_path / "sources.yaml"
    p.write_text(yaml.safe_dump(cfg), encoding="utf-8")
    monkeypatch.setenv("SOURCES_YAML", str(p))
    c = cand(slug="e", author="", licence="TBD-pending-gate", reviewState="tagged",
             gatePassed=True, sourceUrl="u", retrievedOn="t", revisionId="1",
             gate={"authorDeathYear": True, "licence": True, "noModernContent": True,
                   "provenance": True, "humanApproved": False})
    c["source"] = "srcbook"
    rec = compute_gate(c, {})
    assert rec["gate"]["licence"] is True
