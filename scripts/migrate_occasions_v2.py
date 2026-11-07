import pprint
from pymongo import MongoClient

URI = "mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net/bhaktivani?retryWrites=true&w=majority"
DB_NAME = "bhaktivani"

client = MongoClient(URI)
db = client[DB_NAME]

src_coll = db["occasions"]
dst_coll_name = "occasions_v2"

print(f"Connecting to MongoDB database: {DB_NAME}...")
total_src = src_coll.count_documents({})
print(f"Source collection 'occasions' document count: {total_src}")

src_docs = list(src_coll.find({}))

db[dst_coll_name].drop()
dst_coll = db[dst_coll_name]

# In occasions, we have:
# - name translations: 'en', 'gu', 'hi', 'bn', 'mr', 'sa', 'ta', 'te', 'gujlish'
# - group translations: 'group' (which is English), 'group_gu'
# - metadata: '_id', 'id', 'group'
v2_docs = []
for doc in src_docs:
    v2_doc = {
        "_id": doc["_id"],
        "id": doc.get("id"),
        "en": doc.get("en"),
        "group": doc.get("group"),  # English canonical group name
        "v1_id": doc["_id"]
    }
    # preserve any other non-language metadata fields if present
    for k, v in doc.items():
        if k not in ["_id", "id", "en", "gu", "hi", "bn", "mr", "sa", "ta", "te", "gujlish", "group_gu", "group"]:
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
