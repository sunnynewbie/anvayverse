# -*- coding: utf-8 -*-
"""
Completely drops old scraped records across MongoDB collections and locally,
and redeploys ONLY the clean, verified scraped Aarti data + taxonomy to MongoDB Atlas.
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

from dotenv import load_dotenv
load_dotenv()

import certifi
from pymongo import MongoClient

# Slugs of the 12 verified Aartis
VERIFIED_SLUGS = {
    "jai-ganesh-deva",
    "sukhkarta-dukhharta",
    "om-jai-shiv-omkara",
    "om-jai-jagdish-hare",
    "aarti-kije-ramchandra-ji-ki",
    "aarti-kunj-bihari-ki",
    "aarti-kije-hanuman-lala-ki",
    "jai-adhya-shakti",
    "om-jai-lakshmi-mata",
    "jai-saraswati-mata",
    "om-jai-surya-bhagwan",
    "jai-jai-shri-shanidev"
}


def backup_if_not_exists(file_path: Path, backup_path: Path):
    if not backup_path.exists() and file_path.exists():
        shutil.copy(file_path, backup_path)
        print(f"Backed up {file_path.name} -> {backup_path.name}")


def clean_local_csvs():
    csv_dir = ROOT / "data" / "csv"

    # 1. Backup old files
    backup_if_not_exists(csv_dir / "rightsRegister.csv", csv_dir / "rightsRegister_legacy_backup.csv")
    backup_if_not_exists(csv_dir / "raw_sources.csv", csv_dir / "raw_sources_legacy_backup.csv")
    backup_if_not_exists(csv_dir / "candidate_works.csv", csv_dir / "candidate_works_legacy_backup.csv")

    # 2. Filter rightsRegister.csv to only verified slugs
    rights_path = csv_dir / "rightsRegister.csv"
    with open(rights_path, "r", encoding="utf-8") as f:
        rights_reader = csv.DictReader(f)
        rights_fields = rights_reader.fieldnames or []
        rights_rows = [r for r in rights_reader if r.get("workSlug") in VERIFIED_SLUGS]

    # Deduplicate rights rows by workSlug
    unique_rights = {}
    for r in rights_rows:
        unique_rights[r["workSlug"]] = r
    clean_rights = list(unique_rights.values())

    with open(rights_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=rights_fields)
        writer.writeheader()
        writer.writerows(clean_rights)
    print(f"rightsRegister.csv cleaned: {len(clean_rights)} rows.")

    # 3. Filter raw_sources.csv to only the 12 verified Aartis
    raw_path = csv_dir / "raw_sources.csv"
    with open(raw_path, "r", encoding="utf-8") as f:
        raw_reader = csv.DictReader(f)
        raw_fields = raw_reader.fieldnames or []
        raw_rows = [
            r for r in raw_reader
            if r.get("contributors") == "Wikisource / Public Domain Archives" or r.get("traditional") == "true"
        ]

    # Keep exactly the last 12 verified raw sources
    clean_raw = raw_rows[-12:] if len(raw_rows) >= 12 else raw_rows
    with open(raw_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=raw_fields)
        writer.writeheader()
        writer.writerows(clean_raw)
    print(f"raw_sources.csv cleaned: {len(clean_raw)} rows.")

    # 4. Filter candidate_works.csv to only verified slugs
    cand_path = csv_dir / "candidate_works.csv"
    with open(cand_path, "r", encoding="utf-8") as f:
        cand_reader = csv.DictReader(f)
        cand_fields = cand_reader.fieldnames or []
        cand_rows = [r for r in cand_reader if r.get("slug") in VERIFIED_SLUGS]

    with open(cand_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=cand_fields)
        writer.writeheader()
        writer.writerows(cand_rows)
    print(f"candidate_works.csv cleaned: {len(cand_rows)} rows.")


def redeploy_mongo():
    clean_local_csvs()

    uri = os.environ.get("MONGODB_URI", "")
    db_name = os.environ.get("MONGODB_DB", "bhaktivani")
    
    print(f"\nConnecting to MongoDB Atlas ({db_name})...")
    client = MongoClient(uri, tlsCAFile=certifi.where(), serverSelectionTimeoutMS=10000)
    db = client[db_name]

    # Collections to completely drop and refresh with clean scraped data
    target_collections = [
        "works",
        "rightsRegister",
        "raw_sources",
        "candidate_works",
        "deities",
        "forms",
        "occasions"
    ]

    for col_name in target_collections:
        print(f"Dropping old collection '{col_name}' in MongoDB Atlas...")
        db[col_name].drop()

    # Load and insert clean data
    csv_dir = ROOT / "data" / "csv"

    # JSON-encoded fields that need to be parsed before insertion into Mongo
    json_fields = {
        "title", "deity", "form", "stanzas", "occasionIds", "label",
        "gate", "scores"
    }

    for col_name in target_collections:
        csv_file = csv_dir / f"{col_name}.csv"
        if not csv_file.exists():
            continue

        with open(csv_file, "r", encoding="utf-8") as f:
            reader = csv.DictReader(f)
            docs = []
            for r in reader:
                d = dict(r)
                for k in json_fields:
                    if d.get(k) and isinstance(d[k], str) and d[k][:1] in "[{":
                        try:
                            d[k] = json.loads(d[k])
                        except Exception:
                            pass
                if "version" in d and d["version"]:
                    try:
                        d["version"] = int(d["version"])
                    except Exception:
                        pass
                docs.append(d)

        if docs:
            res = db[col_name].insert_many(docs)
            print(f"Inserted {len(res.inserted_ids)} clean documents into MongoDB '{col_name}'.")

    # Update contentVersions in MongoDB
    db.contentVersions.drop()
    db.contentVersions.insert_one({
        "version": 1,
        "releasedAt": datetime.now(timezone.utc).isoformat(),
        "notes": "Clean initial release: 12 verified Hindu Deity Aartis (Gujarati + Romanized English sing-along)."
    })
    print("Updated contentVersions in MongoDB Atlas.")

    print("\n================ MongoDB Atlas Status ================")
    for c in sorted(db.list_collection_names()):
        print(f"  • {c:20s}: {db[c].count_documents({})} documents")
    print("======================================================\n")

    client.close()


if __name__ == "__main__":
    redeploy_mongo()

