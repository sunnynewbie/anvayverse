"""Classifier tests. No network; PD sample text only."""

from src.pipeline.classify import pick_deity, pick_form, pick_occasions, score_deities

KW = {"deities": {"D06": ["હનુમાન", "hanuman"], "D05": ["કૃષ્ણ", "krishna"]},
      "forms": {"chalisa": ["ચાલીસા", "chalisa"], "bhajan": ["ભજન", "bhajan"]}}


def test_score_counts_gu_and_gujlish() -> None:
    s = score_deities("હનુમાન hanuman krishna", KW)
    assert s == {"D06": 2, "D05": 1}  # whole-word hits per keyword


def test_score_ignores_substrings() -> None:
    s = score_deities("વિલાસ આરામ", {"deities": {"D04": ["રામ"]}, "forms": {}})
    assert s == {}


def test_score_matches_inflected_roots() -> None:
    s = score_deities("ગોવિંદો પ્રાણ", {"deities": {"D05": ["ગોવિંદ"]}, "forms": {}})
    assert s == {"D05": 1}


def test_pick_clear_winner_high_with_margin() -> None:
    kw = {"deities": {"D06": ["હનુમાન", "hanuman", "maruti"], "D05": ["કૃષ્ણ"]}}
    did, conf, _ = pick_deity(score_deities("હનુમાન hanuman maruti", kw), "D06")
    assert (did, conf) == ("D06", "high")


def test_pick_tie_low_and_flagged() -> None:
    did, conf, reasons = pick_deity({"D05": 1, "D06": 1}, "")
    assert conf == "low" and any("tie" in r for r in reasons)


def test_pick_no_hits_falls_back_to_catalog() -> None:
    did, conf, reasons = pick_deity({}, "D05")
    assert (did, conf) == ("D05", "low")


def test_pick_no_hits_no_prior_goes_other() -> None:
    did, conf, reasons = pick_deity({}, "")
    assert (did, conf) == ("D00", "low")


def test_pick_disagree_medium() -> None:
    did, conf, reasons = pick_deity({"D06": 3}, "D05")
    assert (did, conf) == ("D06", "medium")


def test_form_title_weighs_double() -> None:
    did, conf, _ = pick_form("some verse", "હનુમાન ચાલીસા", KW, "")
    assert did == "chalisa"


def test_form_body_mention_never_overrides_catalog() -> None:
    did, conf, reasons = pick_form("જ્યાં રમ્યા રાસ", "આજ મારાં નયણાં", KW, "prabhatiya")
    assert did == "prabhatiya" and conf == "low"
    assert any("title-silent" in r for r in reasons)


def test_form_unknown_goes_other() -> None:
    did, conf, reasons = pick_form("કોઈ અજાણી પંક્તિઓ અહીં", "અજાણ્યું શીર્ષક", KW, "")
    assert did == "other" and conf == "low"


def test_section_tag_unanimous_neighbor() -> None:
    from src.pipeline.classify import section_tag

    rows = [
        {"deityId": "D04", "scores": {"D04": 2}, "reasons": []},
        {"deityId": "", "scores": {}, "reasons": []},
        {"deityId": "D04", "scores": {"D04": 1}, "reasons": []},
    ]
    assert section_tag(rows) == 1
    assert rows[1]["deityId"] == "D04" and "section-neighbor:D04" in rows[1]["reasons"]


def test_section_tag_split_neighbors_abstains() -> None:
    from src.pipeline.classify import section_tag

    rows = [
        {"deityId": "D04", "scores": {"D04": 2}, "reasons": []},
        {"deityId": "", "scores": {}, "reasons": []},
        {"deityId": "D05", "scores": {"D05": 1}, "reasons": []},
    ]
    assert section_tag(rows) == 0
    assert rows[1]["deityId"] == ""


def test_occasions_weekday_default() -> None:
    ids, reasons = pick_occasions("D06", "verse")
    assert ids == ["var-mangal", "var-shani"]
    assert any("must-confirm" in r for r in reasons)
