from pymongo import MongoClient
from collections import Counter

URI = "mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net/bhaktivani?retryWrites=true&w=majority"
client = MongoClient(URI, serverSelectionTimeoutMS=8000)
db = client["bhaktivani"]

works = list(db["works"].find({}, {"deityId": 1, "formId": 1, "slug": 1}))
deity_counts = Counter(w["deityId"] for w in works)
form_counts = Counter(w["formId"] for w in works)

print("=== Works per Deity ===")
for deity, count in sorted(deity_counts.items(), key=lambda x: x[1]):
    print(f"  {deity}: {count} works")

print("\n=== Works per Form ===")
for form, count in sorted(form_counts.items(), key=lambda x: x[1]):
    print(f"  {form}: {count} works")

print("\n=== All Deities in DB ===")
for d in db["deities"].find({}, {"_id": 1, "name": 1}):
    name = d.get("name", {})
    en_name = name.get("en") if isinstance(name, dict) else str(name)
    did = d["_id"]
    wcount = deity_counts.get(did, 0)
    print(f"  {did}: {en_name} [{wcount} works]")

print("\n=== All Forms ===")
for f in db["forms"].find({}, {"_id": 1, "name": 1}):
    name = f.get("name", {})
    en = name.get("en") if isinstance(name, dict) else str(name)
    fid = f["_id"]
    fc = form_counts.get(fid, 0)
    print(f"  {fid}: {en} [{fc} works]")

print("\n=== All Occasions ===")
for o in db["occasions"].find({}, {"_id": 1, "name": 1}):
    name = o.get("name", {})
    en = name.get("en") if isinstance(name, dict) else str(name)
    print(f"  {o['_id']}: {en}")

print("\n=== Existing slugs ===")
for w in sorted(works, key=lambda x: x.get("deityId", "")):
    print(f"  {w.get('deityId','?'):20s}  {w.get('formId','?'):12s}  {w.get('slug','?')}")
