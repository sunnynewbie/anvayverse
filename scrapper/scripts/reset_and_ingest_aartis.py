# -*- coding: utf-8 -*-
"""
Reset works.csv to a clean slate and ingest ONLY the newly verified, web-scraped Hindu Deity Aartis.
Rebuilds all offline packs so only clean, high-quality data is exported for the app.
"""

from __future__ import annotations

import csv
import json
import os
import shutil
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

import jsonschema

from src.common.storage import get_store
from src.pipeline.packs import build_packs

SCHEMAS = ROOT / "schemas"
WORKS_SCHEMA = json.loads((SCHEMAS / "works.json").read_text(encoding="utf-8"))

# Import data from ingest_web_aartis
from scripts.ingest_web_aartis import AARTIS_DATA


def clean_reset_and_ingest():
    store = get_store()
    works_path = ROOT / "data" / "csv" / "works.csv"
    backup_path = ROOT / "data" / "csv" / "works_legacy_backup.csv"

    # Verify backup exists
    if not backup_path.exists():
        if works_path.exists():
            shutil.copy(works_path, backup_path)
            print(f"Created backup at {backup_path}")

    fieldnames = [
        "_id", "authorId", "authorName", "deity", "deityId",
        "durationMin", "form", "formId", "language", "occasionIds",
        "script", "slug", "stanzas", "status", "title", "version"
    ]

    clean_rows = []
    print(f"Processing and validating {len(AARTIS_DATA)} core Aartis...")

    for item in AARTIS_DATA:
        stanzas_clean = []
        for s in item["stanzas"]:
            stanzas_clean.append({
                "order": s["order"],
                "label": s["label"],
                "text": s["text"],
                "textDeva": s["text"],
                "script": "gu",
                "transliteratedBy": "Bhakti Vani Verified Roman Transliteration",
                "iast": s["iast"],
                "meaning": None,
                "isRefrain": s["isRefrain"]
            })

        work_doc = {
            "slug": item["slug"],
            "title": item["title"],
            "deityId": item["deityId"],
            "deity": item["deity"],
            "formId": item["formId"],
            "form": item["form"],
            "occasionIds": item.get("occasionIds", []),
            "authorId": item.get("authorId"),
            "language": item.get("language", "gu"),
            "script": item.get("script", "gu"),
            "durationMin": item.get("durationMin"),
            "status": item["status"],
            "version": 1,
            "stanzas": stanzas_clean
        }

        # Validate against schema
        jsonschema.validate(work_doc, WORKS_SCHEMA)

        csv_row = {
            "_id": item["slug"],
            "authorId": item.get("authorId", "") or "",
            "authorName": item.get("authorName", ""),
            "deity": json.dumps(item["deity"], ensure_ascii=False),
            "deityId": item["deityId"],
            "durationMin": item.get("durationMin", "") or "",
            "form": json.dumps(item["form"], ensure_ascii=False),
            "formId": item["formId"],
            "language": item.get("language", "gu"),
            "occasionIds": json.dumps(item.get("occasionIds", []), ensure_ascii=False),
            "script": item.get("script", "gu"),
            "slug": item["slug"],
            "stanzas": json.dumps(stanzas_clean, ensure_ascii=False),
            "status": item["status"],
            "title": json.dumps(item["title"], ensure_ascii=False),
            "version": 1
        }
        clean_rows.append(csv_row)

    # Write clean works.csv
    with open(works_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(clean_rows)

    print(f"works.csv successfully reset! Now contains ONLY {len(clean_rows)} verified Aartis.")

    # Clean existing pack exports so old OCR deity packs are deleted
    pack_dir = ROOT / "data" / "exports" / "packs"
    if pack_dir.exists():
        for file in pack_dir.glob("*.json"):
            file.unlink()
        print("Old pack JSON files cleared.")

    # Rebuild packs
    res = build_packs(store)
    pack_files = list(pack_dir.glob("*.json"))
    print(f"Offline packs freshly generated: {len(pack_files)} packs written:")
    for pf in pack_files:
        if pf.name != "index.json":
            with open(pf, "r", encoding="utf-8") as f:
                data = json.load(f)
                works = data.get("works", [])
                print(f"  - {pf.name}: {len(works)} work(s)")


if __name__ == "__main__":
    clean_reset_and_ingest()

