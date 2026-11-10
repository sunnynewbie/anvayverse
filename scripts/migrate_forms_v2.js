// migrate_forms_v2.js – pilot migration for the `forms` collection
// ------------------------------------------------------------
// This script:
//   1. Connects to MongoDB (uses env vars MONGO_URI, DB_NAME).
//   2. Inspects the first document in `forms` to discover fields that end with a language suffix.
//   3. Creates a new collection `forms_v2` that stores only the English versions of those fields
//      plus a reference to the original `_id` (field `v1_id`).
//   4. Streams all documents from `forms` → `forms_v2`.
// ------------------------------------------------------------
const { MongoClient } = require('mongodb');

// Language suffixes we support – add more if needed
const LANG_SUFFIXES = ["_en","_gu","_hi","_sa","_mr","_bn","_ta","_te"];

const uri = process.env.MONGO_URI; // e.g. "mongodb://<USER>:<PASSWORD>@host:27017/yourdb"
const dbName = process.env.DB_NAME; // e.g. "yourdb"

if (!uri || !dbName) {
  console.error('❗  Please set MONGO_URI and DB_NAME environment variables.');
  process.exit(1);
}

(async () => {
  const client = new MongoClient(uri, { useUnifiedTopology: true });
  await client.connect();
  const db = client.db(dbName);

  const srcColl = db.collection('forms');
  const dstCollName = 'forms_v2';

  console.log('🔎  Determining multilingual fields in `forms`...');
  const sample = await srcColl.findOne();
  if (!sample) {
    console.warn('⚠️  `forms` collection is empty – nothing to migrate.');
    await client.close();
    return;
  }

  // Discover base field names that have ANY language suffix
  const multilingualBases = {};
  for (const key of Object.keys(sample)) {
    const match = LANG_SUFFIXES.find(s => key.endsWith(s));
    if (match) {
      const base = key.slice(0, -match.length);
      multilingualBases[base] = multilingualBases[base] || [];
      multilingualBases[base].push(key);
    }
  }

  if (Object.keys(multilingualBases).length === 0) {
    console.log('✅  No multilingual fields detected – nothing to migrate.');
    await client.close();
    return;
  }

  console.log('🗂  Multilingual bases found:', Object.keys(multilingualBases).join(', '));

  // Drop target collection if it exists (be careful in prod!)
  await db.collection(dstCollName).drop().catch(() => {});

  // Optional: create collection with a simple validator (only English fields required)
  const validator = {
    $jsonSchema: {
      bsonType: 'object',
      required: ['v1_id'],
      properties: {
        v1_id: { bsonType: 'objectId' },
      },
    },
  };
  // add each English field as required string
  for (const base of Object.keys(multilingualBases)) {
    const engField = `${base}_en`;
    validator.$jsonSchema.required.push(engField);
    validator.$jsonSchema.properties[engField] = { bsonType: 'string' };
  }

  await db.createCollection(dstCollName, { validator });
  const dstColl = db.collection(dstCollName);

  console.log(`🚀  Starting migration from 'forms' → '${dstCollName}'`);
  const cursor = srcColl.find().batchSize(500);
  let bulk = dstColl.initializeUnorderedBulkOp();
  let count = 0;

  while (await cursor.hasNext()) {
    const doc = await cursor.next();
    const newDoc = { v1_id: doc._id };
    for (const base of Object.keys(multilingualBases)) {
      const engKey = `${base}_en`;
      newDoc[engKey] = doc[engKey] ?? null;
    }
    bulk.insert(newDoc);
    count++;
    if (count % 1000 === 0) {
      await bulk.execute();
      bulk = dstColl.initializeUnorderedBulkOp();
      console.log(`   📦  ${count} docs migrated…`);
    }
  }
  // flush remaining ops
  if (count % 1000 !== 0) await bulk.execute();

  console.log(`✅  Migration complete – ${count} documents now in '${dstCollName}'.`);
  await client.close();
})();
