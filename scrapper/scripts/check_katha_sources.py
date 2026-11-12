"""Pre-fetch compliance check (scrapper/project.md §8): robots.txt for candidate sources.
Fetches robots.txt ONLY. No content pages are crawled."""
import sys
import urllib.request
import urllib.robotparser

sys.stdout.reconfigure(encoding="utf-8")
UA = "BhaktiVaniBot/0.1"
SITES = {
    "en-wikisource": ("https://en.wikisource.org/robots.txt", [
        "https://en.wikisource.org/wiki/The_Katha_Sarit_Sagara",
        "https://en.wikisource.org/w/api.php?action=parse&page=The_Katha_Sarit_Sagara",
    ]),
    "gutenberg": ("https://www.gutenberg.org/robots.txt", [
        "https://www.gutenberg.org/files/52309/52309-h/52309-h.htm",
        "https://www.gutenberg.org/ebooks/52309",
    ]),
}

for name, (robots, urls) in SITES.items():
    print(f"\n=== {name}: {robots}")
    req = urllib.request.Request(robots, headers={"User-Agent": UA})
    try:
        body = urllib.request.urlopen(req, timeout=20).read().decode("utf-8", "replace")
    except Exception as e:  # noqa: BLE001
        print("  fetch failed:", e)
        continue
    rp = urllib.robotparser.RobotFileParser()
    rp.parse(body.splitlines())
    for u in urls:
        print(f"  can_fetch({UA!r}, {u}) = {rp.can_fetch(UA, u)}")
    print(f"  crawl_delay = {rp.crawl_delay(UA)}")
    # Show relevant policy lines / comments
    for line in body.splitlines():
        low = line.lower()
        if line.startswith("#") and any(k in low for k in ("automat", "robot", "human", "bot", "mirror", "harvest", "policy")):
            print("  |", line[:200])
        if low.startswith(("disallow: /files", "disallow: /ebooks", "disallow: /wiki/", "disallow: /w/", "crawl-delay")):
            print("  |", line[:200])
