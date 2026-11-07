"""Wikidata source (Tier 1, CC0). Search entities + P570 death date. Polite API use."""

from __future__ import annotations

import re
from typing import Any

API = "https://www.wikidata.org/w/api.php"

_YEAR_RE = re.compile(r"([+-]?\d{1,4})")


def search_entities(session: Any, name: str) -> list[dict[str, Any]]:
    """Search Wikidata for a name. Returns [{id,label,description}]."""
    from src.common.http import polite_get
    from src.sources.registry import log_request

    params = {
        "action": "wbsearchentities",
        "search": name,
        "language": "en",
        "format": "json",
        "limit": 5,
        "maxlag": 5,
    }
    qs = "&".join(f"{k}={v}" for k, v in params.items())
    # NOTE: requests will encode; keep simple by passing params dict via URL build
    import urllib.parse

    url = API + "?" + urllib.parse.urlencode(params)
    _ = qs
    resp = polite_get(session, url)
    log_request(url, resp.status_code, licence="CC0")
    if resp.status_code != 200:
        raise RuntimeError(f"wikidata search failed {name}: {resp.status_code}")
    data = resp.json()
    out = []
    for e in data.get("search", []):
        out.append({"id": e.get("id", ""), "label": e.get("label", ""), "description": e.get("description", "")})
    return out


def get_death_year(session: Any, qid: str) -> tuple[int | None, str | None]:
    """Fetch P570 (date of death) for a QID. Returns (year, raw_time)."""
    from src.common.http import polite_get
    from src.sources.registry import log_request
    import urllib.parse

    params = {"action": "wbgetentities", "ids": qid, "props": "claims", "format": "json", "maxlag": 5}
    url = API + "?" + urllib.parse.urlencode(params)
    resp = polite_get(session, url)
    log_request(url, resp.status_code, licence="CC0", revision=qid)
    if resp.status_code != 200:
        raise RuntimeError(f"wikidata entity fetch failed {qid}: {resp.status_code}")
    data = resp.json()
    try:
        claims = data["entities"][qid]["claims"]
        for stmt in claims.get("P570", []):
            t = stmt["mainsnak"]["datavalue"]["value"]["time"]
            m = _YEAR_RE.search(t or "")
            if m:
                year = int(m.group(1))
                return year, t
    except (KeyError, TypeError, ValueError):
        pass
    return None, None
