const { MongoClient } = require('mongodb');
const uri = 'mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net/bhaktivani?retryWrites=true&w=majority';
async function main() {
  const client = new MongoClient(uri);
  await client.connect();
  console.log('Connected OK');
  const db = client.db('bhaktivani');
  const count = await db.collection('works').countDocuments();
  console.log('Works count:', count);
  await client.close();
  process.exit(0);
}
main().catch(e => { console.error('Error:', e.message); process.exit(1); });