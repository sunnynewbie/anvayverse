"""Validator tests: schemas reject bad docs, accept good ones. No network."""

import json
from pathlib import Path

import jsonschema

SCHEMAS = Path(__file__).resolve().parents[1] / "schemas"


def load(name: str) -> dict:
    return json.loads((SCHEMAS / f"{name}.json").read_text(encoding="utf-8"))


def good_work() -> dict:
    return {
        "slug": "hanuman-chalisa",
        "title": {"gu": "હનુમાન ચાલીસા", "gujlish": "Hanuman Chalisa"},
        "deityId": "D06",
        "formId": "chalisa",
        "status": "pending",
        "version": 1,
        "stanzas": [
            {
                "order": 1,
                "label": {"gu": "દોહા", "gujlish": "Doha"},
                "text": "॥ દોહા ॥",
                "meaning": None,
                "isRefrain": False,
            }
        ],
    }


def test_works_accepts_good() -> None:
    jsonschema.validate(good_work(), load("works"))


def test_works_rejects_missing_gujlish() -> None:
    bad = good_work()
    bad["title"] = {"gu": "હનુમાન ચાલીસા"}  # missing gujlish
    try:
        jsonschema.validate(bad, load("works"))
    except jsonschema.ValidationError:
        return
    raise AssertionError("bad doc should have been rejected")


def test_works_rejects_bad_status() -> None:
    bad = good_work()
    bad["status"] = "probably fine"
    try:
        jsonschema.validate(bad, load("works"))
    except jsonschema.ValidationError:
        return
    raise AssertionError("bad status should have been rejected")


def test_taxonomy_rejects_missing_label() -> None:
    try:
        jsonschema.validate({"id": "D06", "gu": "હનુમાન"}, load("taxonomy"))
    except jsonschema.ValidationError:
        return
    raise AssertionError("missing gujlish should have been rejected")
