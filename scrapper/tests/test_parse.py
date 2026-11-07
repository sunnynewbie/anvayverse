"""Parse tests. No network; public-domain sample text only."""

from src.pipeline.parse import (
    detect_scheme,
    looks_mixed_content,
    normalize_text,
    split_stanzas,
    strip_markup,
    to_gujarati,
    to_iast,
)
from src.pipeline.parse_works import parse_record


def test_normalize_nfc_and_danda() -> None:
    assert "॥" in normalize_text("a || b")
    assert normalize_text("x  y") == "x y"


def test_strip_templates_and_nav() -> None:
    raw = "{{header|title=X}}\nવૈષ્ણવજન\n← prev\n[[શ્રેણી:ભજન]]"
    clean = strip_markup(raw)
    assert "{{" not in clean and "←" not in clean and "શ્રેણી" not in clean
    assert "વૈષ્ણવજન" in clean


def test_split_blank_lines() -> None:
    assert len(split_stanzas("a\n\nb\n\nc")) == 3


def test_split_danda_markers() -> None:
    assert len(split_stanzas("પદ એક ॥1॥ પદ બે ॥2॥")) == 2


def test_detect_scheme() -> None:
    assert detect_scheme("વૈષ્ણવજન") == "gu"
    assert detect_scheme("हनुमान") == "deva"
    assert detect_scheme("hello") == ""


def test_to_gujarati_leaves_gujarati_verbatim() -> None:
    assert to_gujarati("વૈષ્ણવજન") == "વૈષ્ણવજન"


def test_to_gujarati_converts_devanagari() -> None:
    out = to_gujarati("हनुमान")
    assert out == "હનુમાન"
    assert detect_scheme(out) == "gu"


def test_parse_record_dual_script_hindi() -> None:
    raw = {"source": "s", "title": "T", "url": "u", "revisionId": "1",
           "content": "जय हनुमान ज्ञान गुन सागर\n\nराम दूत अतुलित बल धामा"}
    rec = parse_record(raw, {"T": {"author": "A", "formId": "chalisa", "deityId": "D06", "language": "hi"}})
    assert rec["status"] == "parsed" and rec["language"] == "hi" and rec["script"] == "gu"
    assert rec["stanzas"][0]["textDeva"] == "जय हनुमान ज्ञान गुन सागर"
    assert detect_scheme(rec["stanzas"][0]["text"]) == "gu"
    assert rec["stanzas"][0]["transliteratedBy"].startswith("indic-transliteration")
    assert all(s["meaning"] is None for s in rec["stanzas"])


def test_mixed_content_flagged() -> None:
    assert looks_mixed_content("verse\nTranslation: hello") is True
    assert looks_mixed_content("વૈષ્ણવજન તો") is False


def test_iast_nonempty_for_gujarati() -> None:
    assert to_iast("વૈષ્ણવ") != ""


def test_parse_record_meaning_null_and_review() -> None:
    raw = {"source": "gu-wikisource", "title": "T", "url": "u", "revisionId": "1",
           "content": "પ્રથમ પદ અહીં લખેલું છે ભજનનું\n\nબીજું પદ અહીં લખેલું છે ભજનનું"}
    rec = parse_record(raw, {"T": {"author": "A", "formId": "bhajan", "deityId": "D05"}})
    assert rec["status"] == "parsed"
    assert all(s["meaning"] is None for s in rec["stanzas"])
    assert rec["needsLabelReview"] is True and len(rec["stanzas"]) == 2


def test_strip_stray_braces_and_spam() -> None:
    raw = "{{justify|\n{{Left margin|4em|x}}\n}}\nClick Below to Download Free [https://x.y/z PDF] Print It\nવૈષ્ણવજન"
    clean = strip_markup(raw)
    assert "{{" not in clean and "}}" not in clean
    assert "http" not in clean and "Click Below" not in clean
    assert "વૈષ્ણવજન" in clean


def test_parse_rejects_too_short_noise() -> None:
    from src.pipeline.parse_works import parse_record as _pr

    raw = {"source": "s", "title": "T", "url": "u", "revisionId": "1", "content": "ઝુ"}
    rec = _pr(raw)
    assert rec["status"] == "rejected" and rec["rejectReason"] == "too-short-noise"


def test_parse_record_rejects_scan_without_verse() -> None:
    raw = {"source": "gu-wikisource", "title": "T", "url": "u", "revisionId": "1",
           "content": '{{header|title=T}}\n{{justify|{{Left margin|4em|<pages index="X.pdf" from="1" to="2"></pages>}}}}'}
    rec = parse_record(raw)
    assert rec["status"] == "rejected" and rec["rejectReason"] == "empty-scan-unavailable"
    assert rec["verseSource"] == "scan-transclusion-missing:X.pdf"


class FakeStore:
    name = "csv"

    def __init__(self, rows: list[dict] | None = None) -> None:
        self.files: dict[str, list[dict]] = {"raw_sources": [], "candidate_works": [dict(r) for r in (rows or [])]}

    def read_all(self, collection: str) -> list[dict]:
        return [dict(r) for r in self.files.get(collection, [])]

    def replace_all(self, collection: str, rows: list[dict]) -> None:
        self.files[collection] = [dict(r) for r in rows]

    def append(self, collection: str, row: dict) -> None:
        self.files.setdefault(collection, []).append(dict(row))


def test_parse_titles_merges_without_touching_others() -> None:
    from src.pipeline.parse_works import parse_titles

    store = FakeStore([{"title_gu": "Old", "slug": "old", "reviewState": "published", "humanApproved": True}])
    store.files["raw_sources"] = [
        {"source": "s", "title": "New", "url": "u2", "revisionId": "2",
         "content": "પ્રથમ પદ અહીં લખેલું છે ભજનનું\n\nબીજું પદ અહીં લખેલું છે ભજનનું"}]
    out = parse_titles(store, ["New"])
    assert [r["status"] for r in out] == ["parsed"]
    kept = {r["title_gu"]: r for r in store.files["candidate_works"]}
    assert kept["Old"]["humanApproved"] is True  # untouched
    assert kept["New"]["slug"] != ""


def test_classify_skips_approved_and_published() -> None:
    from src.pipeline.classify_works import classify_all

    store = FakeStore([
        {"title_gu": "New", "slug": "new", "status": "parsed", "reviewState": "parsed",
         "stanzas": "[]", "deityId": "", "formId": ""},
        {"title_gu": "Old", "slug": "old", "status": "parsed", "reviewState": "published",
         "deityId": "D05", "formId": "bhajan"},
    ])
    out = classify_all(store)
    by_slug = {r["slug"]: r for r in out}
    assert by_slug["old"]["reviewState"] == "published"  # frozen
    assert by_slug["new"]["reviewState"] == "tagged"
