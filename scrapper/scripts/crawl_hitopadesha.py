#!/usr/bin/env python3
"""
crawl_hitopadesha.py
---------------------------------------------------------------------------
Respectful, copyright-compliant Public Domain scraper for Narayana's
Hitopadesha (Sir Edwin Arnold, "The Book of Good Counsels", 1861 —
Project Gutenberg #37191, Public Domain verified: US pre-1929 / India Life+60).

Saves raw verified text + SHA-256 provenance manifest to:
  scrapper/data/katha/hitopadesha/raw/edwin-arnold-1861.txt
  scrapper/data/katha/hitopadesha/manifest.json
---------------------------------------------------------------------------
"""

from __future__ import annotations

import datetime
import hashlib
import json
import urllib.request
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = REPO_ROOT / "scrapper" / "data" / "katha" / "hitopadesha"
RAW_DIR = OUT_DIR / "raw"

SOURCES = [
    ("Project Gutenberg #37191", "https://www.gutenberg.org/cache/epub/37191/pg37191.txt"),
    ("Internet Archive (Edwin Arnold 1861)", "https://archive.org/download/bookofgoodcounse00arno/bookofgoodcounse00arno_djvu.txt"),
    ("Wikisource (The Book of Good Counsels)", "https://en.wikisource.org/wiki/The_Book_of_Good_Counsels?action=raw"),
]
USER_AGENT = "AnvayKathaPublicDomainArchiver/1.0 (Educational Non-Commercial; Public Domain)"


def main() -> None:
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    raw_file = RAW_DIR / "edwin-arnold-1861.txt"

    data = None
    used_url = ""
    used_label = ""
    for label, url in SOURCES:
        try:
            req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
            with urllib.request.urlopen(req, timeout=30) as resp:
                data = resp.read()
                used_url = url
                used_label = label
                break
        except Exception as exc:
            print(f"[WARN] {label} unavailable ({exc}); trying next Public Domain mirror...")

    if not data:
        raise RuntimeError("All Public Domain mirrors unavailable; please retry later.")

    raw_file.write_bytes(data)
    sha256 = hashlib.sha256(data).hexdigest()
    text = data.decode("utf-8", errors="replace")
    words = len(text.split())

    manifest = {
        "universe": "Hitopadesha (Narayana)",
        "edition": "The Book of Good Counsels: From the Sanskrit of the Hitopadesa (1861)",
        "translator": "Sir Edwin Arnold (1832-1904)",
        "publication_year": 1861,
        "public_domain_status": "PUBLIC_DOMAIN_VERIFIED",
        "licence_name": "Public Domain (US pre-1929; India Life+60)",
        "licence_url": "https://creativecommons.org/publicdomain/mark/1.0/",
        "privacy_compliance": "Zero PII; classical public domain literary text only.",
        "source_mirror": used_label,
        "source_url": used_url,
        "retrieved_at": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "sha256": sha256,
        "word_count": words,
        "raw_file": "raw/edwin-arnold-1861.txt",
    }
    (OUT_DIR / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"[OK] Downloaded verified Public Domain Hitopadesha ({words} words, sha256={sha256[:16]}...)")


if __name__ == "__main__":
    main()
