from pymongo import MongoClient

uri = "mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net"
client = MongoClient(uri, serverSelectionTimeoutMS=5000)

try:
    result = client.admin.command('ping')
    print("Ping:", result)
except Exception as e:
    print("Error:", e)