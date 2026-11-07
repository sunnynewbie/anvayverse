import os
import pprint
from pymongo import MongoClient

URI = "mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net/bhaktivani?retryWrites=true&w=majority"
DB_NAME = "bhaktivani"

client = MongoClient(URI)
db = client[DB_NAME]

src_coll = db["forms"]
dst_coll_name = "forms_v2"

print(f"Connecting to MongoDB database: {DB_NAME}...")
total_src = src_coll.count_documents({})
print(f"Source collection 'forms' document count: {total_src}")

# Fetch all documents from forms
src_docs = list(src_coll.find({}))

# Check if target forms_v2 exists, if so drop or clean for pilot
db[dst_coll_name].drop()
dst_coll = db[dst_coll_name]

# Transform: English canonical document + v1 reference
# In 'forms', fields are: '_id', 'id', 'en', 'gu', 'hi', 'bn', 'mr', 'sa', 'ta', 'te', 'gujlish'
# Canonical V2 keeps: '_id', 'id', 'en', 'v1_id' (or original metadata)
v2_docs = []
for doc in src_docs:
    v2_doc = {
        "_id": doc["_id"],
        "id": doc.get("id", doc["_id"]),
        "en": doc.get("en"),
        "v1_id": doc["_id"]
    }
    # preserve any other non-language metadata fields if present
    for k, v in doc.items():
        if k not in ["_id", "id", "en", "gu", "hi", "bn", "mr", "sa", "ta", "te", "gujlish"]:
            v2_doc[k] = v
    v2_docs.append(v2_doc)

if v2_docs:
    dst_coll.insert_many(v2_docs)

total_dst = dst_coll.count_documents({})
print(f"Target collection '{dst_coll_name}' created successfully with {total_dst} documents.")
print("\nSample V1 document:")
pprint.pprint(src_docs[0] if src_docs else None)
print("\nSample V2 document (English-only canonical):")
pprint.pprint(dst_coll.find_one())
