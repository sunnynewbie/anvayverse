# -*- coding: utf-8 -*-
"""
Push clean, verified Aartis and taxonomy to MongoDB Atlas.
Drops old records in MongoDB and syncs data/csv/works.csv cleanly.
"""

from __future__ import annotations

import csv
import json
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from dotenv import load_dotenv
load_dotenv()

import certifi
from pymongo import MongoClient

def push_to_mongo():
    uri = os.environ.get("MONGODB_URI", "")
    db_name = os.environ.get("MONGODB_DB", "bhaktivani")
    
    if not uri:
        print("ERROR: MONGODB_URI is not set in .env")
        return False
        
    print(f"Connecting to MongoDB Atlas (db={db_name})...")
    client = MongoClient(uri, tlsCAFile=certifi.where(), serverSelectionTimeoutMS=10000)
    
    try:
        ping = client.admin.command("ping")
        print("Connection successful! Ping:", ping)
    except Exception as e:
        print(f"Connection failed: {e}")
        return False

    db = client[db_name]
    
    # 1. Drop existing works in MongoDB to ensure old OCR records are wiped clean
    print("Dropping legacy 'works' collection in MongoDB...")
    db.works.drop()
    print("Collection 'works' dropped.")

    # 2. Read clean works.csv
    works_path = ROOT / "data" / "csv" / "works.csv"
    with open(works_path, "r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        docs = []
        for r in reader:
            doc = dict(r)
            # Decode JSON fields
            for k in ("title", "deity", "form", "occasionIds", "stanzas"):
                if doc.get(k):
                    try:
                        doc[k] = json.loads(doc[k])
                    except Exception:
                        pass
            if doc.get("version"):
                try:
                    doc["version"] = int(doc["version"])
                except Exception:
                    pass
            docs.append(doc)

    if docs:
        res = db.works.insert_many(docs)
        print(f"Successfully inserted {len(res.inserted_ids)} clean Aartis into MongoDB 'works' collection!")

    # 3. Upsert taxonomy (deities, forms, occasions)
    for tax in ("deities", "forms", "occasions"):
        tax_path = ROOT / "data" / "csv" / f"{tax}.csv"
        if tax_path.exists():
            with open(tax_path, "r", encoding="utf-8") as f:
                tax_rows = list(csv.DictReader(f))
                if tax_rows:
                    db[tax].drop()
                    db[tax].insert_many(tax_rows)
                    print(f"Synced {len(tax_rows)} entries into '{tax}'.")

    # 4. Summary count
    print("\nMongoDB Atlas Current Status:")
    for col in db.list_collection_names():
        count = db[col].count_documents({})
        print(f" - Collection '{col}': {count} documents")

    client.close()
    return True

if __name__ == "__main__":
    push_to_mongo()

