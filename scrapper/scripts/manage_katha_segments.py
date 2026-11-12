#!/usr/bin/env python3
"""
Manifest and coordinator for Vikram & Betaal KATHA segments.
Tracks the conversion of each story from the master CSV into validated
multilingual KATHA scene envelopes.
"""
import csv
import json
from pathlib import Path

ROOT = Path("c:/Users/sunny/bhajan_scapper")
CSV_PATH = ROOT / "scripts/data/katha/katha-vikram-betaal-universe.csv"
SEG_DIR = ROOT / "scrapper/data/katha/vikram-betaal/segments"
MANIFEST_PATH = ROOT / "scrapper/data/katha/vikram-betaal/segments_manifest.json"

def get_story_slug(title_en: str) -> str:
    s = title_en.lower()
    s = s.replace("prologue:", "").replace("finale:", "")
    s = s.replace("'", "").replace('"', "")
    for ch in [",", ":", ";", "?", "!", ".", "&", "(", ")"]:
        s = s.replace(ch, " ")
    return "-".join(s.split())

def update_manifest():
    with open(CSV_PATH, 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        rows = list(reader)

    stories_meta = []
    for r in rows:
        code = r["story_id"]
        slug = get_story_slug(r["major_story_title_en"])
        seg_file = SEG_DIR / f"{slug}.json"
        
        status = "converted" if seg_file.exists() else "pending"
        word_count = len(r.get("full_story_en", "").split())
        
        entry = {
            "story_id": code,
            "story_sequence": int(r["story_sequence"]),
            "slug": slug,
            "title_en": r["major_story_title_en"],
            "title_hi": r["major_story_title_hi"],
            "title_gu": r["major_story_title_gu"],
            "source_word_count": word_count,
            "status": status,
            "segment_file": seg_file.name if seg_file.exists() else None,
            "canonical_story_key": f"vikram-betaal.vetala-panchavimshati.{slug}"
        }
        stories_meta.append(entry)

    manifest = {
        "universe": "Vikram & Betaal (Kathasaritsagara)",
        "total_stories": len(stories_meta),
        "converted_count": sum(1 for s in stories_meta if s["status"] == "converted"),
        "pending_count": sum(1 for s in stories_meta if s["status"] == "pending"),
        "stories": stories_meta
    }

    MANIFEST_PATH.parent.mkdir(parents=True, exist_ok=True)
    with open(MANIFEST_PATH, 'w', encoding='utf-8') as mf:
        json.dump(manifest, mf, ensure_ascii=False, indent=2)

    print(f"[OK] Segment manifest written to {MANIFEST_PATH}")
    print(f"     Converted: {manifest['converted_count']}/{manifest['total_stories']} stories")
    for s in stories_meta:
        mark = "✓" if s["status"] == "converted" else "·"
        print(f"     {mark} [{s['story_id']}] {s['slug']} ({s['source_word_count']} source words)")

if __name__ == '__main__':
    update_manifest()
