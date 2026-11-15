import os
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

stories = list(db.katha_stories.find({"universeId": "u-ancient-wisdom"}))
print(f"Panchatantra stories in DB: {len(stories)}")
for s in sorted(stories, key=lambda x: x.get("displayOrder", 99)):
    slug = s.get("slug")
    segs = list(db.katha_segments.find({"storyId": s["_id"]}))
    illus_count = 0
    for seg in segs:
        for b in seg.get("localizedBlocks", {}).get("en", []):
            if b.get("type") == "illustration":
                illus_count += 1
    print(f"  [{s.get('displayOrder', '?')}] {slug}: {s.get('titleEn')} ({len(segs)} segments, {illus_count} illustrations)")
    print(f"       cover: {s.get('coverAssetUrl')}")

client.close()
