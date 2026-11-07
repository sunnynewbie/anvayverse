"""Review queue tests. No network; agent-records-only enforced."""

import csv

from src.pipeline.review import needs_eyes, review_export, review_import


def tagged(**kw) -> dict:
    base = {"slug": "s", "status": "parsed", "reviewState": "tagged",
            "title_gu": "T", "title": '{"gu": "T", "gujlish": "t"}',
            "author": "A", "deityId": "D05", "formId": "bhajan", "needsReview": False}
    base.update(kw)
    return base


class FakeStore:
    name = "csv"

    def __init__(self, rows: list[dict] | None = None) -> None:
        self.files: dict[str, list[dict]] = {"candidate_works": [dict(r) for r in (rows or [])]}

    def read_all(self, collection: str) -> list[dict]:
        return [dict(r) for r in self.files.get(collection, [])]

    def replace_all(self, collection: str, rows: list[dict]) -> None:
        self.files[collection] = [dict(r) for r in rows]

    def append(self, collection: str, row: dict) -> None:
        self.files.setdefault(collection, []).append(dict(row))


def test_needs_eyes() -> None:
    assert needs_eyes(tagged()) is True
    assert needs_eyes(tagged(reviewState="published", needsReview=False)) is False
    assert needs_eyes(tagged(status="rejected")) is False
    assert needs_eyes(tagged(reviewState="published", needsReview=True)) is True


def test_export_writes_csv_and_dry_run_clean(tmp_path) -> None:
    store = FakeStore([tagged(), tagged(slug="done", reviewState="published")])
    rows = review_export(store, out=tmp_path / "q.csv", dry_run=False)
    assert [r["slug"] for r in rows] == ["s"]
    with open(tmp_path / "q.csv", encoding="utf-8") as f:
        assert "correct_gujlish" in f.readline()
    store2 = FakeStore([tagged()])
    assert review_export(store2, out=tmp_path / "d.csv", dry_run=True)
    assert not (tmp_path / "d.csv").exists()


def test_import_approve_and_refusals(tmp_path) -> None:
    gated = tagged(reviewState="gate_passed", gatePassed=True,
                   gate='{"authorDeathYear": true, "licence": true, "noModernContent": true, "provenance": true, "humanApproved": false}')
    store = FakeStore([gated])
    p = tmp_path / "rev.csv"
    with open(p, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=["slug", "decision", "correct_gujlish", "correct_deityId", "correct_formId", "note"])
        w.writeheader()
        w.writerow({"slug": "s", "decision": "approve", "correct_gujlish": "", "correct_deityId": "", "correct_formId": "", "note": ""})
        w.writerow({"slug": "ghost", "decision": "approve", "correct_gujlish": "", "correct_deityId": "", "correct_formId": "", "note": ""})
        w.writerow({"slug": "s", "decision": "bogus", "correct_gujlish": "", "correct_deityId": "", "correct_formId": "", "note": ""})
    res = review_import(store, p)
    assert res["applied"] == ["s: approved"]
    assert len(res["refused"]) == 2
    assert store.files["candidate_works"][0]["reviewState"] == "approved"


def test_import_correct_updates_title_and_slug(tmp_path) -> None:
    store = FakeStore([tagged()])
    p = tmp_path / "rev.csv"
    with open(p, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=["slug", "decision", "correct_gujlish", "correct_deityId", "correct_formId", "note"])
        w.writeheader()
        w.writerow({"slug": "s", "decision": "correct", "correct_gujlish": "Mari Hundi", "correct_deityId": "D05", "correct_formId": "", "note": ""})
    res = review_import(store, p)
    assert res["applied"] == ["s: corrected"]
    row = store.files["candidate_works"][0]
    assert row["slug"] == "mari-hundi" and row["needsLabelReview"] is False
