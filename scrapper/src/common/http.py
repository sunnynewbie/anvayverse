"""Shared HTTP session. UA + 1 req/s throttle + backoff + request log."""

from __future__ import annotations

import os
import time

import requests

_last_request_at: float = 0.0


def user_agent() -> str:
    """BhaktiVaniBot UA with contact from env."""
    contact = os.environ.get("BHAKTIVANI_CONTACT", "you@example.com")
    return f"BhaktiVaniBot/0.1 (contact: {contact})"


def get_session() -> requests.Session:
    """Return a shared-shape session (new instance, consistent headers)."""
    s = requests.Session()
    s.headers.update({"User-Agent": user_agent()})
    return s


def polite_get(session: requests.Session, url: str, timeout: int = 20, retries: int = 3) -> requests.Response:
    """GET with 1 req/s throttle + exponential backoff on 429/5xx."""
    global _last_request_at
    wait = 1.0 - (time.time() - _last_request_at)
    if wait > 0:
        time.sleep(wait)
    backoff = 1.0
    resp: requests.Response | None = None
    for attempt in range(retries):
        resp = session.get(url, timeout=timeout)
        _last_request_at = time.time()
        if resp.status_code < 500 and resp.status_code != 429:
            return resp
        if attempt < retries - 1:
            time.sleep(backoff)
            backoff *= 2.0
    assert resp is not None
    return resp
