require('dotenv').config({ path: require('path').resolve(__dirname, '../.env') });
const { MongoClient } = require('mongodb');
const fs = require('fs');
const path = require('path');
const csv = require('csv-parse/sync');

const uri = process.env.MONGODB_URI + '&tlsAllowInvalidCertificates=true';
const dbName = process.env.MONGODB_DB || 'bhaktivani';
// Resolve CSV dir relative to project root (parent of api/)
const projectRoot = path.resolve(__dirname, '..');
const csvDir = process.env.CSV_DIR ? path.resolve(projectRoot, process.env.CSV_DIR) : path.join(projectRoot, 'data', 'csv');

const COLLECTIONS = [
  'deities',
  'occasions',
  'forms',
  'authors',
  'source_registry',
  'raw_sources',
  'candidate_works',
  'works',
  'rightsRegister',
  'contentVersions',
];

// Columns that contain JSON strings and should be parsed back to objects
const JSON_COLUMNS = {
  works: ['title', 'deity', 'form', 'stanzas', 'occasionIds'],
  candidate_works: ['title', 'deity', 'form', 'stanzas', 'occasionIds', 'reasons', 'scores', 'gate', 'gateReasons'],
  rightsRegister: [],
  contentVersions: [],
  deities: [],
  occasions: [],
  forms: [],
  source_registry: [],
  raw_sources: [],
};

// Columns that are boolean strings in CSV
const BOOL_COLUMNS = {
  works: ['isRefrain'],
  candidate_works: ['isRefrain', 'needsLabelReview'],
  rightsRegister: [],
  contentVersions: [],
  deities: [],
  occasions: [],
  forms: [],
  source_registry: ['allowed', 'robotsChecked', 'robotsAllowed', 'needsHumanReview'],
  raw_sources: [],
};

// Convert JSON Schema to Mongo $jsonSchema compatible form
function toMongoSchema(schema) {
  const result = {};
  for (const [k, v] of Object.entries(schema)) {
    if (k === '$schema' || k === 'title' || k === 'description') continue;
    if (k === 'type') {
      // MongoDB uses bsonType; handle union arrays by taking first compatible type
      if (Array.isArray(v)) {
        // e.g. ["integer", "null"] -> just "int"; MongoDB will reject non-int at insert
        const first = v[0];
        if (first === 'string') result.bsonType = 'string';
        else if (first === 'integer') result.bsonType = 'int';
        else if (first === 'number') result.bsonType = 'double';
        else if (first === 'bool' || first === 'boolean') result.bsonType = 'bool';
        else if (first === 'array') result.bsonType = 'array';
        else if (first === 'object') result.bsonType = 'object';
        else result.bsonType = first;
      } else if (v === 'string') result.bsonType = 'string';
      else if (v === 'integer') result.bsonType = 'int';
      else if (v === 'number') result.bsonType = 'double';
      else if (v === 'boolean' || v === 'bool') result.bsonType = 'bool';
      else if (v === 'array') result.bsonType = 'array';
      else if (v === 'object') result.bsonType = 'object';
      else result.bsonType = v;
    } else if (k === 'items' && typeof v === 'object') {
      result.items = toMongoSchema(v);
    } else if (k === 'properties' && typeof v === 'object') {
      result.properties = {};
      for (const [pk, pv] of Object.entries(v)) {
        result.properties[pk] = toMongoSchema(pv);
      }
    } else if (Array.isArray(v)) {
      result[k] = v.map(item => (typeof item === 'object' ? toMongoSchema(item) : item));
    } else if (typeof v === 'object') {
      result[k] = toMongoSchema(v);
    } else {
      result[k] = v;
    }
  }
  return result;
}

function parseJson(val) {
  if (val === undefined || val === null || val === '') return val;
  if (typeof val !== 'string') return val;
  const trimmed = val.trim();
  if ((trimmed.startsWith('{') || trimmed.startsWith('[')) && (trimmed.endsWith('}') || trimmed.endsWith(']'))) {
    try {
      return JSON.parse(trimmed);
    } catch (e) {
      return val;
    }
  }
  return val;
}

function parseBool(val) {
  if (val === undefined || val === null) return val;
  if (typeof val === 'boolean') return val;
  if (typeof val === 'string') {
    const v = val.trim().toLowerCase();
    if (v === 'true') return true;
    if (v === 'false') return false;
  }
  return val;
}

function cleanRow(row, collectionName) {
  const cleaned = {};
  for (const [key, value] of Object.entries(row)) {
    if (value === undefined || value === '') continue;
    let v = value;
    if (JSON_COLUMNS[collectionName] && JSON_COLUMNS[collectionName].includes(key)) {
      v = parseJson(v);
    }
    if (BOOL_COLUMNS[collectionName] && BOOL_COLUMNS[collectionName].includes(key)) {
      v = parseBool(v);
    }
    cleaned[key] = v;
  }
  return cleaned;
}

async function main() {
  const client = new MongoClient(uri);
  await client.connect();
  const db = client.db(dbName);

  // Apply validators from schemas/ first
  const schemasDir = path.resolve(projectRoot, 'schemas');
  const schemaFiles = fs.readdirSync(schemasDir).filter(f => f.endsWith('.json'));
  for (const file of schemaFiles) {
    const collectionName = file.replace('.json', '');
    const schema = JSON.parse(fs.readFileSync(path.join(schemasDir, file), 'utf-8'));
    const mongoSchema = toMongoSchema(schema);
    try {
      await db.createCollection(collectionName, { validator: { $jsonSchema: mongoSchema } });
      console.log(`Created collection ${collectionName} with validator`);
    } catch (e) {
      if (e.codeName === 'NamespaceExists') {
        await db.command({ collMod: collectionName, validator: { $jsonSchema: mongoSchema } });
        console.log(`Updated validator for ${collectionName}`);
      } else {
        console.error(`Error with ${collectionName}:`, e.message);
      }
    }
  }

  // Migrate each CSV
  for (const collectionName of COLLECTIONS) {
    const csvPath = path.join(csvDir, `${collectionName}.csv`);
    if (!fs.existsSync(csvPath)) {
      console.log(`Skipping ${collectionName}: ${csvPath} not found`);
      continue;
    }
    const csvContent = fs.readFileSync(csvPath, { encoding: 'utf-8' });
    const rows = csv.parse(csvContent, { columns: true, skip_empty_lines: true, trim: true });
    const cleanedRows = rows.map(r => cleanRow(r, collectionName));

    const collection = db.collection(collectionName);
    let inserted = 0;
    for (const row of cleanedRows) {
      const filterKey = row.slug || row.id || row.workSlug || row.title;
      if (!filterKey) continue;
      await collection.updateOne(
        { slug: filterKey },
        { $set: row },
        { upsert: true }
      );
      inserted++;
    }
    console.log(`Migrated ${inserted} rows to ${collectionName}`);
  }

  await client.close();
  console.log('Migration complete');
}

main().catch(err => {
  console.error('Migration failed:', err);
  process.exit(1);
});
