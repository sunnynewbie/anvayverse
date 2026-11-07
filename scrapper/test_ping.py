from pymongo import MongoClient

uri = os.getenv("MONGODB_URI", "")
client = MongoClient(uri, serverSelectionTimeoutMS=5000)

try:
    result = client.admin.command('ping')
    print("Ping:", result)
except Exception as e:
    print("Error:", e)
