# -*- coding: utf-8 -*-
"""
Standalone MongoDB Atlas Synchronizer for Bhakti Vani
Syncs all 99 works from application/data/csv/works.csv to:
1. bhaktivani.works (V1 multilingual)
2. bhaktivani.works_v2 (V2 canonical IAST)
Uses direct replica set connection with fallback DNS resolver.
"""

import os
import sys
import csv
import json
from pathlib import Path

csv.field_size_limit(2**31 - 1)

APP_ROOT = Path("c:/Users/sunny/bhajan_scapper/application")
WORKS_CSV = APP_ROOT / "data" / "csv" / "works.csv"

# Configure public DNS resolver to bypass local SRV issues if needed
try:
    import dns.resolver
    dns.resolver.default_resolver = dns.resolver.Resolver(configure=False)
    dns.resolver.default_resolver.nameservers = ['8.8.8.8', '1.1.1.1']
except Exception as e:
    pass

from pymongo import MongoClient, ReplaceOne

# Direct non-SRV replica set URI
DIRECT_URI = "mongodb://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0-shard-00-00.nbyix9t.mongodb.net:27017,cluster0-shard-00-01.nbyix9t.mongodb.net:27017,cluster0-shard-00-02.nbyix9t.mongodb.net:27017/bhaktivani?ssl=true&replicaSet=atlas-13c5p1-shard-0&authSource=admin&retryWrites=true&w=majority"
SRV_URI = "mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net/bhaktivani?retryWrites=true&w=majority"

def sync_works():
    print(f"Loading works from {WORKS_CSV}...")
    with open(WORKS_CSV, "r", encoding="utf-8") as f:
        works = list(csv.DictReader(f))
    print(f"Loaded {len(works)} works.")

    client = None
    for uri in [DIRECT_URI, SRV_URI]:
        try:
            print(f"Attempting connection to Atlas...")
            c = MongoClient(uri, serverSelectionTimeoutMS=5000)
            c.bhaktivani.command("ping")
            print("Atlas CONNECTED OK!")
            client = c
            break
        except Exception as err:
            print(f"Connection failed: {err}")

    if not client:
        print("[ERROR] Could not connect to Atlas. Check network access.")
        return False

    db = client["bhaktivani"]

    # 1. Upsert V1 works
    print(f"Upserting {len(works)} documents into 'works' collection...")
    requests = []
    for w in works:
        slug = w["slug"]
        doc = {
            "_id": w["_id"],
            "slug": w["slug"],
            "title": json.loads(w["title"]),
            "deityId": w["deityId"],
            "deity": json.loads(w["deity"]),
            "formId": w["formId"],
            "form": json.loads(w["form"]),
            "language": w["language"],
            "script": w["script"],
            "status": w["status"],
            "version": int(w.get("version", 1)),
            "authorId": w.get("authorId") or None,
            "authorName": w.get("authorName") or None,
            "durationMin": int(w["durationMin"]) if w.get("durationMin") else None,
            "occasionIds": json.loads(w["occasionIds"]),
            "stanzas": json.loads(w["stanzas"])
        }
        requests.append(ReplaceOne({"slug": slug}, doc, upsert=True))

    res = db.works.bulk_write(requests, ordered=False)
    print(f"Works synced: {res.upserted_count} upserted, {res.modified_count} modified.")
    print(f"Total documents in 'works': {db.works.count_documents({})}")

    # 2. Migrate to works_v2
    print("Migrating to 'works_v2' canonical collection...")
    v2_docs = []
    for doc in db.works.find({}):
        raw_title = doc.get("title", {})
        title_en = raw_title.get("en") or raw_title.get("gujlish") or ""

        v2_stanzas = []
        for stanza in doc.get("stanzas", []):
            raw_label = stanza.get("label", {})
            label_en = raw_label.get("en") or raw_label.get("gujlish") or "Shloka"
            text_en = stanza.get("iast") or stanza.get("text") or ""

            v2_stanzas.append({
                "order": stanza.get("order"),
                "isRefrain": stanza.get("isRefrain", False),
                "label_en": label_en,
                "text_en": text_en,
                "meaning": stanza.get("meaning"),
                "transliteratedBy": stanza.get("transliteratedBy")
            })

        v2_doc = {
            "_id": doc["slug"],
            "slug": doc.get("slug"),
            "title_en": title_en,
            "authorId": doc.get("authorId"),
            "authorName": doc.get("authorName"),
            "deity": doc.get("deity"),
            "deityId": doc.get("deityId"),
            "form": doc.get("form"),
            "formId": doc.get("formId"),
            "occasionIds": doc.get("occasionIds", []),
            "durationMin": doc.get("durationMin"),
            "status": doc.get("status"),
            "version": doc.get("version"),
            "stanzas": v2_stanzas,
            "v1_id": doc["_id"]
        }
        v2_docs.append(v2_doc)

    if v2_docs:
        db.works_v2.drop()
        db.works_v2.insert_many(v2_docs)
        print(f"Total documents in 'works_v2': {db.works_v2.count_documents({})}")

    print("MongoDB Atlas synchronization complete successfully.")
    return True

if __name__ == "__main__":
    sync_works()
