import pprint
from pymongo import MongoClient

URI = "mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net/bhaktivani?retryWrites=true&w=majority"
DB_NAME = "bhaktivani"

client = MongoClient(URI)
db = client[DB_NAME]

src_coll = db["works"]
dst_coll_name = "works_v2"

print(f"Connecting to MongoDB database: {DB_NAME}...")
total_src = src_coll.count_documents({})
print(f"Source collection 'works' document count: {total_src}")

src_docs = list(src_coll.find({}))

db[dst_coll_name].drop()
dst_coll = db[dst_coll_name]

# In works:
# - title: dict with 9 languages -> keep 'en' (fallback to 'gujlish' or str if needed)
# - stanzas: list of dicts:
#     - label: dict with 9 languages -> keep 'en' (fallback to 'gujlish' or str)
#     - text: canonical Roman/English script text from 'iast' (or 'text')
#     - meaning: meaning text
#     - order, isRefrain, script, transliteratedBy
v2_docs = []
for doc in src_docs:
    # 1. Canonical Title
    raw_title = doc.get("title")
    if isinstance(raw_title, dict):
        title_en = raw_title.get("en") or raw_title.get("gujlish") or next(iter(raw_title.values()), "")
    else:
        title_en = str(raw_title or "")

    # 2. Canonical Stanzas
    v2_stanzas = []
    for stanza in doc.get("stanzas", []):
        raw_label = stanza.get("label")
        if isinstance(raw_label, dict):
            label_en = raw_label.get("en") or raw_label.get("gujlish") or next(iter(raw_label.values()), "")
        else:
            label_en = str(raw_label or "")

        # Canonical Roman/English phonetic representation used for on-demand transliteration
        text_en = stanza.get("iast") or stanza.get("text") or ""

        v2_stanza = {
            "order": stanza.get("order"),
            "isRefrain": stanza.get("isRefrain", False),
            "label_en": label_en,
            "text_en": text_en,
            "meaning": stanza.get("meaning"),
            "transliteratedBy": stanza.get("transliteratedBy")
        }
        v2_stanzas.append(v2_stanza)

    v2_doc = {
        "_id": doc["_id"],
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
    dst_coll.insert_many(v2_docs)

total_dst = dst_coll.count_documents({})
print(f"Target collection '{dst_coll_name}' created successfully with {total_dst} documents.")

print("\nSample V1 work document (top-level preview):")
sample_v1 = src_docs[0] if src_docs else None
if sample_v1:
    pprint.pprint({
        "_id": sample_v1.get("_id"),
        "title": sample_v1.get("title"),
        "stanzas_count": len(sample_v1.get("stanzas", [])),
        "first_stanza": sample_v1.get("stanzas", [{}])[0] if sample_v1.get("stanzas") else None
    })

print("\nSample V2 work document (canonical preview):")
sample_v2 = dst_coll.find_one()
if sample_v2:
    pprint.pprint({
        "_id": sample_v2.get("_id"),
        "slug": sample_v2.get("slug"),
        "title_en": sample_v2.get("title_en"),
        "stanzas_count": len(sample_v2.get("stanzas", [])),
        "first_stanza": sample_v2.get("stanzas", [{}])[0] if sample_v2.get("stanzas") else None,
        "v1_id": sample_v2.get("v1_id")
    })
