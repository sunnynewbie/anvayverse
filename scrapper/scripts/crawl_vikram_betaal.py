"""
Crawl4AI harvester: Vikram & Betaal (Vetala Panchavimshati) from English Wikisource.

Source : C. H. Tawney (1884), The Katha Sarit Sagara, Vol. 2, Book XII, Ch. 75-99
Licence: Public Domain (registered as `en-wikisource` in config/sources.yaml)

Rules followed (scrapper/project.md §2, §8):
  - Only /wiki/ article pages (robots.txt disallows /w/ and the API).
  - Source must be `allowed: true` in config/sources.yaml or the script refuses.
  - User-Agent BhaktiVaniBot/0.1 (contact from env BOT_CONTACT).
  - >= 5 s between requests (Wikimedia Crawl-delay), exponential backoff on 429/5xx.
  - Cache by URL: an already-fetched chapter is never re-fetched unless --refresh.
  - Raw output is evidence: written once to data/katha/vikram-betaal/raw/, never edited.
  - Every request logged to logs/crawl_vikram_betaal.jsonl.
  - No story text is invented or rewritten here; this step only harvests.

Usage (repo root):
  <crawl4ai python> scrapper/scripts/crawl_vikram_betaal.py discover
  <crawl4ai python> scrapper/scripts/crawl_vikram_betaal.py fetch [--only 75,76] [--dry-run] [--refresh]
"""
from __future__ import annotations

import argparse
import asyncio
import hashlib
import json
import os
import re
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any
from urllib.parse import unquote

if sys.platform == "win32":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")

import yaml  # type: ignore
from crawl4ai import AsyncWebCrawler, BrowserConfig, CacheMode, CrawlerRunConfig

ROOT = Path(__file__).resolve().parents[1]
SOURCES_YAML = ROOT / "config" / "sources.yaml"
OUT_DIR = ROOT / "data" / "katha" / "vikram-betaal"
RAW_DIR = OUT_DIR / "raw"
LOG_FILE = ROOT / "logs" / "crawl_vikram_betaal.jsonl"

SOURCE_NAME = "en-wikisource"
SITE = "https://en.wikisource.org"
INDEX_URL = f"{SITE}/wiki/The_Katha_Sarit_Sagara"
CHAPTER_RANGE = range(75, 100)  # Ch. 75..99 -> VB-01..VB-25 (VB-00 frame lives in Ch. 75)
MIN_DELAY_S = 5.0
MAX_RETRIES = 4
UA = f"BhaktiVaniBot/0.1 (contact: {os.environ.get('BOT_CONTACT', 'set BOT_CONTACT in env')})"

# Chapter -> CSV story codes (from katha-vikram-betaal-universe.csv, public_domain_reference column)
CHAPTER_TO_CODES: dict[int, list[str]] = {75: ["VB-00", "VB-01"]}
CHAPTER_TO_CODES.update({ch: [f"VB-{ch - 74:02d}"] for ch in range(76, 100)})


# --------------------------------------------------------------------------- helpers
def assert_source_allowed() -> dict[str, Any]:
    reg = yaml.safe_load(SOURCES_YAML.read_text(encoding="utf-8"))
    for s in reg.get("sources", []):
        if s.get("name") == SOURCE_NAME:
            if not s.get("allowed"):
                sys.exit(f"REFUSED: source '{SOURCE_NAME}' is not allowed in {SOURCES_YAML}")
            return s
    sys.exit(f"REFUSED: source '{SOURCE_NAME}' not registered in {SOURCES_YAML}")


def log(entry: dict[str, Any]) -> None:
    LOG_FILE.parent.mkdir(parents=True, exist_ok=True)
    entry = {"time": datetime.now(timezone.utc).isoformat(), **entry}
    with LOG_FILE.open("a", encoding="utf-8") as f:
        f.write(json.dumps(entry, ensure_ascii=False) + "\n")


class Throttle:
    def __init__(self, min_delay: float) -> None:
        self.min_delay = min_delay
        self.last = 0.0

    async def wait(self) -> None:
        gap = time.monotonic() - self.last
        if gap < self.min_delay:
            await asyncio.sleep(self.min_delay - gap)
        self.last = time.monotonic()


async def polite_fetch(crawler: AsyncWebCrawler, throttle: Throttle, url: str,
                       selector: str | None = ".mw-parser-output") -> Any:
    if "/w/" in url.replace(SITE, "", 1)[:3] or not url.startswith(f"{SITE}/wiki/"):
        raise ValueError(f"URL outside allowed /wiki/ scope: {url}")
    cfg = CrawlerRunConfig(cache_mode=CacheMode.BYPASS, css_selector=selector,
                           word_count_threshold=1, check_robots_txt=True)
    delay = MIN_DELAY_S
    for attempt in range(1, MAX_RETRIES + 1):
        await throttle.wait()
        res = await crawler.arun(url=url, config=cfg)
        status = getattr(res, "status_code", None)
        log({"url": url, "status": status, "success": res.success, "attempt": attempt,
             "licence": "Public Domain", "source": SOURCE_NAME})
        if res.success and (status is None or status < 400):
            return res
        if status in (429, 500, 502, 503, 504):
            print(f"  [{status}] backoff {delay:.0f}s (attempt {attempt}/{MAX_RETRIES})")
            await asyncio.sleep(delay)
            delay *= 2
            continue
        raise RuntimeError(f"Fetch failed {url}: status={status} err={res.error_message}")
    raise RuntimeError(f"Gave up after {MAX_RETRIES} retries: {url}")


def revision_id(html: str) -> int | None:
    m = re.search(r'"wgRevisionId"\s*:\s*(\d+)', html or "")
    return int(m.group(1)) if m else None


def wiki_links(res: Any) -> list[tuple[str, str]]:
    out: list[tuple[str, str]] = []
    for l in (res.links or {}).get("internal", []):
        href = l.get("href", "")
        if href.startswith(f"{SITE}/wiki/") and "Special:" not in href:
            out.append((href.split("#")[0], (l.get("text") or "").strip()))
    seen, uniq = set(), []
    for h, t in out:
        if h not in seen:
            seen.add(h)
            uniq.append((h, t))
    return uniq


# --------------------------------------------------------------------------- discover
async def discover() -> None:
    assert_source_allowed()
    throttle = Throttle(MIN_DELAY_S)
    browser = BrowserConfig(headless=True, user_agent=UA)
    async with AsyncWebCrawler(config=browser) as crawler:
        print(f"Index: {INDEX_URL}")
        res = await polite_fetch(crawler, throttle, INDEX_URL)
        links = [(h, t) for h, t in wiki_links(res) if "Katha_Sarit_Sagara" in h]
        for h, t in links:
            print(f"  {unquote(h)}  | {t}")

        # Follow Volume 2 index if chapters are not linked directly
        vol2 = [h for h, _ in links if re.search(r"Volume_2|Vol\._?2|/Volume_II", h, re.I)]
        chapters: dict[int, str] = {}
        candidates = links
        if vol2:
            print(f"\nVolume 2 index: {vol2[0]}")
            r2 = await polite_fetch(crawler, throttle, vol2[0])
            candidates = [(h, t) for h, t in wiki_links(r2) if "Katha_Sarit_Sagara" in h]
            for h, t in candidates:
                print(f"  {unquote(h)}  | {t}")
        for h, t in candidates:
            m = re.search(r"Chapter[_ ]([0-9]+|[LXVIC]+)\b", unquote(h) + " " + t)
            if m and m.group(1).isdigit() and int(m.group(1)) in CHAPTER_RANGE:
                chapters.setdefault(int(m.group(1)), h)

        # The index lists only Ch. 1-56; Vol. 2 chapters use the same subpage pattern
        # (Ch. 75 verified 200 on 2026-11-12). Each URL is re-validated during fetch.
        for ch in CHAPTER_RANGE:
            chapters.setdefault(ch, f"{INDEX_URL}/Chapter_{ch}")

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    (OUT_DIR / "chapter_urls.json").write_text(
        json.dumps({str(k): v for k, v in sorted(chapters.items())}, indent=2), encoding="utf-8")
    missing = [c for c in CHAPTER_RANGE if c not in chapters]
    print(f"\nResolved {len(chapters)}/25 chapter URLs -> {OUT_DIR / 'chapter_urls.json'}")
    if missing:
        print(f"Missing chapters: {missing}  (STOP: confirm URLs before fetch)")


# --------------------------------------------------------------------------- fetch
def clean_markdown(md: str) -> str:
    """Strip Wikisource chrome only; never alters story wording."""
    lines, out = md.splitlines(), []
    for ln in lines:
        s = ln.strip()
        if s.startswith(("Retrieved from", "Category:", "This work is in the public domain", "Public domain")):
            break
        if re.match(r"^\[?[←→]", s) or s.lower().startswith(("sister projects", "edit")):
            continue
        if re.match(r"^\[(Chapter \d+|The Katha Sarit Sagara)\]\(", s) or s.startswith("by [Somadeva]") \
                or re.match(r"^Chapter \d+$", s) or re.match(r"^\d+\[The Katha Sarit Sagara\]", s):
            continue  # header navigation
        out.append(ln)
    text = "\n".join(out)
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text.strip()


async def fetch(only: list[int] | None, dry_run: bool, refresh: bool) -> None:
    src = assert_source_allowed()
    urls_file = OUT_DIR / "chapter_urls.json"
    if not urls_file.exists():
        sys.exit("Run `discover` first.")
    urls = {int(k): v for k, v in json.loads(urls_file.read_text(encoding="utf-8")).items()}
    targets = [c for c in CHAPTER_RANGE if (not only or c in only) and c in urls]

    RAW_DIR.mkdir(parents=True, exist_ok=True)
    plan = []
    for ch in targets:
        dest = RAW_DIR / f"tawney-ch{ch:03d}.json"
        action = "skip-cached" if dest.exists() and not refresh else "fetch"
        plan.append((ch, urls[ch], dest, action))
        print(f"  {action:12s} Ch.{ch} {','.join(CHAPTER_TO_CODES[ch]):13s} {unquote(urls[ch])}")
    if dry_run:
        n = sum(1 for p in plan if p[3] == "fetch")
        print(f"\nDRY RUN: {n} pages would be fetched (~{n * MIN_DELAY_S:.0f}s minimum). Nothing fetched.")
        return

    throttle = Throttle(MIN_DELAY_S)
    browser = BrowserConfig(headless=True, user_agent=UA)
    manifest_path = OUT_DIR / "manifest.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8")) if manifest_path.exists() else {"chapters": {}}
    async with AsyncWebCrawler(config=browser) as crawler:
        for ch, url, dest, action in plan:
            if action == "skip-cached":
                continue
            print(f"Fetching Ch.{ch} ...", flush=True)
            res = await polite_fetch(crawler, throttle, url)
            raw_md = res.markdown if isinstance(res.markdown, str) else getattr(res.markdown, "raw_markdown", str(res.markdown))
            text = clean_markdown(raw_md)
            digest = hashlib.sha256(text.encode("utf-8")).hexdigest()
            record = {
                "source": SOURCE_NAME,
                "url": url,
                "retrievedAt": datetime.now(timezone.utc).isoformat(),
                "revisionId": revision_id(res.html),
                "licence": src.get("licence"),
                "work": "The Katha Sarit Sagara, Vol. 2 (C. H. Tawney, 1884)",
                "book": "Book XII: Shashankavati (Vetala Panchavimshati)",
                "chapter": ch,
                "storyCodes": CHAPTER_TO_CODES[ch],
                "sha256": digest,
                "wordCount": len(text.split()),
                "markdown": text,          # nav chrome stripped, wording untouched
                "rawMarkdown": raw_md,     # untouched crawl output (evidence)
            }
            if dest.exists():
                old = json.loads(dest.read_text(encoding="utf-8"))
                if old.get("sha256") == digest:
                    print(f"  unchanged (sha256 match) -> kept existing evidence")
                    continue
                dest = dest.with_name(f"{dest.stem}.rev{record['revisionId']}.json")  # append-only
            dest.write_text(json.dumps(record, ensure_ascii=False, indent=2), encoding="utf-8")
            manifest["chapters"][str(ch)] = {k: record[k] for k in
                                            ("url", "retrievedAt", "revisionId", "sha256", "wordCount", "storyCodes")}
            manifest["chapters"][str(ch)]["file"] = dest.name
            manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
            print(f"  saved {dest.name}  words={record['wordCount']}  rev={record['revisionId']}")
    print(f"\nDone. Manifest: {manifest_path}")


def main() -> None:
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("discover")
    f = sub.add_parser("fetch")
    f.add_argument("--only", type=lambda s: [int(x) for x in s.split(",") if x])
    f.add_argument("--dry-run", action="store_true")
    f.add_argument("--refresh", action="store_true")
    a = ap.parse_args()
    if a.cmd == "discover":
        asyncio.run(discover())
    else:
        asyncio.run(fetch(a.only, a.dry_run, a.refresh))


if __name__ == "__main__":
    main()
