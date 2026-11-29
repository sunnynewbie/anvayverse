const { MongoClient } = require('mongodb');
const uri = process.env.MONGODB_URI;
async function main() {
  const client = new MongoClient(uri);
  try {
    await client.connect();
    console.log('Connected to Atlas');
    await client.close();
    process.exit(0);
  } catch(e) {
    console.error('Failed:', e.message);
    process.exit(1);
  }
}
main();
