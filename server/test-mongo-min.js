const { MongoClient } = require('mongodb');
const uri = 'mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net';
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