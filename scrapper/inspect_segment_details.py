import os, json
from pathlib import Path

# Load .env
env_p = Path(r"C:\Users\sunny\bhajan_scapper\.env")
if env_p.exists():
    for line in env_p.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            k, v = line.split("=", 1)
            os.environ.setdefault(k.strip(), v.strip().strip("'\""))

try:
    import dns.resolver
    dns.resolver.default_resolver = dns.resolver.Resolver(configure=False)
    dns.resolver.default_resolver.nameservers = ['8.8.8.8', '1.1.1.1']
except Exception:
    pass

from pymongo import MongoClient

client = MongoClient(os.getenv("MONGODB_URI"), serverSelectionTimeoutMS=8000)
db = client[os.getenv("MONGODB_DB", "bhaktivani")]

seg = db.katha_segments.find_one({"storyId": "story-panchatantra-the-monkey-and-the-wedge"})
print("Segment _id:", seg["_id"])
for b in seg.get("localizedBlocks", {}).get("en", []):
    if b.get("type") == "illustration":
        print(json.dumps(b, indent=2))

client.close()
