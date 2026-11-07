from pymongo import MongoClient

uri = "mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net/bhaktivani?retryWrites=true&w=majority"
client = MongoClient(uri)

try:
    # Check connection
    result = client.admin.command('ping')
    print("MongoDB Atlas CONNECTED OK")
    print("Ping result:", result)
    
    # List databases
    dbs = client.list_database_names()
    print("Databases:", dbs)
    
    # Access our database
    db = client.bhaktivani
    
    # List collections
    cols = db.list_collection_names()
    print("Collections:", cols)
    
    # Check works count
    if 'works' in cols:
        count = db.works.count_documents({})
        print("Works count:", count)
    else:
        print("works collection does not exist yet")
    
    # Check other collections
    for col in cols:
        if col != 'works':
            c = db[col].count_documents({})
            print(f"{col} count: {c}")
    
    client.close()
    print("Done!")
    
except Exception as e:
    print("Error:", e)
    import traceback
    traceback.print_exc()