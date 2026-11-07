"""Wikisource source (Tier 1, CC BY-SA). MediaWiki API page fetch. No scraping."""

from __future__ import annotations

import urllib.parse
from typing import Any

WIKIS = {
    "gu-wikisource": "https://gu.wikisource.org/w/api.php",
    "sa-wikisource": "https://sa.wikisource.org/w/api.php",
    "hi-wikisource": "https://hi.wikisource.org/w/api.php",
}


def search_titles(session: Any, api_url: str, query: str, limit: int = 5) -> list[str]:
    """Search page titles via API (used to resolve exact titles, not to invent)."""
    from src.common.http import polite_get
    from src.sources.registry import log_request

    params = {"action": "query", "list": "search", "srsearch": query, "srlimit": limit, "format": "json", "maxlag": 5}
    url = api_url + "?" + urllib.parse.urlencode(params)
    resp = polite_get(session, url)
    log_request(url, resp.status_code, licence="CC BY-SA")
    if resp.status_code != 200:
        raise RuntimeError(f"wikisource search failed: {resp.status_code}")
    return [r["title"] for r in resp.json().get("query", {}).get("search", [])]


def get_page(session: Any, api_url: str, title: str) -> dict[str, Any]:
    """Fetch latest revision content for a title. Raises on missing page."""
    from src.common.http import polite_get
    from src.sources.registry import log_request

    params = {
        "action": "query",
        "prop": "revisions",
        "titles": title,
        "rvprop": "ids|timestamp|user|content",
        "rvslots": "main",
        "redirects": 1,
        "format": "json",
        "maxlag": 5,
    }
    url = api_url + "?" + urllib.parse.urlencode(params)
    resp = polite_get(session, url)
    log_request(url, resp.status_code, licence="CC BY-SA")
    if resp.status_code != 200:
        raise RuntimeError(f"wikisource fetch failed {title}: {resp.status_code}")
    data = resp.json()
    pages = data.get("query", {}).get("pages", {})
    for page in pages.values():
        if "missing" in page:
            raise ValueError(f"page missing: {title}")
        rev = (page.get("revisions") or [{}])[0]
        content = ((rev.get("slots") or {}).get("main") or {}).get("*", "") or rev.get("*", "")
        return {
            "pageid": page.get("pageid", ""),
            "title": page.get("title", title),
            "revisionId": rev.get("revid", ""),
            "user": rev.get("user", ""),
            "timestamp": rev.get("timestamp", ""),
            "content": content,
        }
    raise ValueError(f"page missing: {title}")


def category_members(session: Any, api_url: str, category: str, limit: int = 3) -> list[str]:
    """List member titles of a Category (bounded; MVP default 3)."""
    from src.common.http import polite_get
    from src.sources.registry import log_request

    params = {"action": "query", "list": "categorymembers", "cmtitle": f"Category:{category}",
              "cmlimit": limit, "format": "json", "maxlag": 5}
    url = api_url + "?" + urllib.parse.urlencode(params)
    resp = polite_get(session, url)
    log_request(url, resp.status_code, licence="CC BY-SA")
    if resp.status_code != 200:
        raise RuntimeError(f"category fetch failed {category}: {resp.status_code}")
    return [m["title"] for m in resp.json().get("query", {}).get("categorymembers", [])]
