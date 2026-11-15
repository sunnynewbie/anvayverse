import os
from pathlib import Path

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

test_stories = ["the-crane-and-the-crab", "the-brahmans-dream", "the-musical-donkey", "the-cobra-and-the-crows"]
for slug in test_stories:
    segs = list(db.katha_segments.find({"storyId": f"story-panchatantra-{slug}"}))
    print(f"=== {slug} ({len(segs)} segments in DB) ===")
    for s in segs:
        for b in s.get("localizedBlocks", {}).get("en", []):
            if b.get("type") == "illustration":
                print(f"  [{b.get('assetId')}] -> {b.get('images', {}).get('fullWebp')}")

client.close()
