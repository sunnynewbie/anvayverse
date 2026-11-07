"""Crawl4AI runner utility for Bhakti Vani.
Uses the local Crawl4AI installation at C:\\Users\\sunny\\crawl4ai-local\\.venv
"""
import sys
import asyncio
from typing import Optional

# Ensure UTF-8 output on Windows consoles
if sys.platform == "win32":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")

from crawl4ai import AsyncWebCrawler, CrawlerRunConfig, CacheMode


async def crawl_devotional_page(url: str, css_selector: Optional[str] = None) -> str:
    """Crawl a webpage using local Crawl4AI and extract clean markdown."""
    config = CrawlerRunConfig(
        cache_mode=CacheMode.BYPASS,
        css_selector=css_selector,
        word_count_threshold=5,
    )
    async with AsyncWebCrawler(headless=True) as crawler:
        result = await crawler.arun(url=url, config=config)
        if not result.success:
            print(f"[ERROR] Failed to crawl {url}: {result.error_message}", file=sys.stderr)
            return ""
        return result.markdown


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python crawl_url.py <URL> [css_selector]")
        sys.exit(1)

    target_url = sys.argv[1]
    selector = sys.argv[2] if len(sys.argv) > 2 else None

    print(f"Crawling with local Crawl4AI: {target_url} ...")
    content = asyncio.run(crawl_devotional_page(target_url, selector))
    print("\n--- Extracted Content Preview ---")
    print(content[:1000] if content else "(No content extracted)")
