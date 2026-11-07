"""Gate tests. No network; checks are pure."""

import pytest

from src.pipeline.gate import (
    approve_slug,
    check_death_year,
    check_licence,
    check_no_modern,
    check_provenance,
    compute_gate,
)

AUTHORS = {"A": {"name": "A", "deathYear": "1623"},
           "Missing": {"name": "Missing", "deathYear": ""}}


def good() -> dict:
    return {"slug": "s", "author": "A", "licence": "CC BY-SA",
            "sourceUrl": "u", "retrievedOn": "t", "revisionId": "1",
            "status": "parsed", "reviewState": "tagged",
            "stanzas": [{"meaning": None}]}


def test_death_year_cutoff() -> None:
    assert check_death_year("A", AUTHORS)[0] is True
    assert check_death_year("Nobody", AUTHORS) == (False, "author-unknown")
    assert check_death_year("Missing", AUTHORS) == (False, "death-year-missing")
    assert check_death_year("A", {"A": {"deathYear": "1970"}})[0] is False


def test_licence_allowlist() -> None:
    for lic in ("CC BY-SA", "CC0", "CC BY", "public domain"):
        assert check_licence(lic)[0] is True
    assert check_licence("All rights reserved")[0] is False
    assert check_licence("")[0] is False


def test_no_modern_refuses_meaning() -> None:
    assert check_no_modern(good())[0] is True
    bad = good()
    bad["stanzas"] = [{"meaning": "I wrote this"}]
    assert check_no_modern(bad) == (False, "meaning-present")


def test_provenance_requires_all() -> None:
    assert check_provenance(good())[0] is True
    bad = good()
    del bad["revisionId"]
    assert check_provenance(bad)[0] is False


def test_gate_passes_machine_human_pending() -> None:
    rec = compute_gate(good(), AUTHORS)
    assert rec["gatePassed"] is True and rec["reviewState"] == "gate_passed"
    assert rec["gate"]["humanApproved"] is False  # agent never approves


def test_gate_fails_loudly() -> None:
    bad = good()
    bad["author"] = "Nobody"
    rec = compute_gate(bad, AUTHORS)
    assert rec["gatePassed"] is False and rec["reviewState"] == "tagged"


class FakeStore:
    name = "csv"

    def __init__(self, rows: list[dict]) -> None:
        self.rows = [dict(r) for r in rows]

    def read_all(self, collection: str) -> list[dict]:
        return [dict(r) for r in self.rows]

    def replace_all(self, collection: str, rows: list[dict]) -> None:
        self.rows = [dict(r) for r in rows]


def test_approve_refuses_ungated() -> None:
    store = FakeStore([{**good(), "gatePassed": False, "slug": "s"}])
    with pytest.raises(ValueError):
        approve_slug(store, "s")


def test_approve_sets_human_only() -> None:
    store = FakeStore([{**good(), "gatePassed": True, "slug": "s", "gate": {"humanApproved": False}}])
    rec = approve_slug(store, "s", by="reviewer")
    assert rec["humanApproved"] is True and rec["reviewState"] == "approved"
