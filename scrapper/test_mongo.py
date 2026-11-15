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

uri = os.getenv("MONGODB_URI", "")
db_name = os.getenv("MONGODB_DB", "bhaktivani")
print(f"Connecting to MongoDB Atlas (DB: {db_name})...")
client = MongoClient(uri, serverSelectionTimeoutMS=8000)

try:
    result = client.admin.command('ping')
    print("[SUCCESS] MongoDB Atlas ping OK:", result)
    
    db = client[db_name]
    cols = db.list_collection_names()
    print("Collections:", cols)
    for c in cols:
        print(f"  {c}: {db[c].count_documents({})} documents")
    client.close()
except Exception as e:
    print("[ERROR]", e)
