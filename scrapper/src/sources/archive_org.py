"""Archive.org / DLI ebook source (Tier 2, per-item approval). Plain-text download only."""

from __future__ import annotations

import hashlib
from typing import Any


MIRRORS = ["https://ia801509.us.archive.org", "https://ia601509.us.archive.org",
           "https://ia600102.us.archive.org", "https://ia800102.us.archive.org"]


def download_text(session: Any, file_url: str) -> tuple[str, str]:
    """Download a _djvu.txt file. Returns (text, sha1). Polite, logged, mirror fallback."""
    from src.common.http import polite_get
    from src.sources.registry import log_request

    urls = [file_url]
    if "/download/" in file_url:
        item_file = file_url.split("/download/", 1)[1]
        urls += [f"{m}/0/items/{item_file}" for m in MIRRORS]
    last_status = 0
    for url in urls:
        resp = polite_get(session, url, timeout=60)
        log_request(url, resp.status_code, licence="TBD-pending-gate")
        last_status = resp.status_code
        if resp.status_code == 200:
            resp.encoding = "utf-8"
            text = resp.text
            return text, hashlib.sha1(text.encode("utf-8")).hexdigest()
    raise RuntimeError(f"ebook download failed: {last_status}")
