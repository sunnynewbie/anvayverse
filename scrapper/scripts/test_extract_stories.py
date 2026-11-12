#!/usr/bin/env python3
"""
Test extractor for all 26 Vikram & Betaal stories from crawled Tawney chapters.
"""
import json
import re
from pathlib import Path

ROOT = Path("c:/Users/sunny/bhajan_scapper/scrapper/data/katha/vikram-betaal/raw")

def clean_text(t: str) -> str:
    t = re.sub(r'[*†]?\[\[?\d+\]?\]\(https?://[^\)]+\)', '', t)
    t = re.sub(r'\[\^?\d+\]', '', t)
    t = re.sub(r'​\d+', '', t)
    t = re.sub(r'[ \t]+', ' ', t)
    t = re.sub(r'\n{3,}', '\n\n', t)
    return t.strip()

for ch in range(75, 100):
    f = ROOT / f"tawney-ch{ch:03d}.json"
    data = json.loads(f.read_text(encoding="utf-8"))
    md = data["markdown"]
    m = re.search(r'CHAPTER\s+([LXVIC]+)\.?', md, re.I)
    ch_num = m.group(1) if m else "NONE"
    
    story_matches = list(re.finditer(r'(?:Story of|_Here begins|Then king Trivikramasena came up to that mendicant|Then king Trivikramasena again went|Then the heroic king Trivikramasena|Then the king went back)', md, re.I))
    markers = [m.group(0) for m in story_matches]
    print(f"Ch {ch} ({ch_num}): found {len(story_matches)} story markers -> {markers[:3]}")
