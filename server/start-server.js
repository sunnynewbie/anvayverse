require('./src/db');

async function start() {
  try {
    await connect();
    const db = getDb();
    
    // Quick test
    const count = await db.collection('works').countDocuments();
    console.log('Works count:', count);
    
    const PORT = process.env.PORT || 3000;
    const server = app.listen(PORT, () => {
      console.log(`Server running on http://localhost:${PORT}`);
    });
    
    // Test health endpoint
    server.close();
  } catch (err) {
    console.error('Startup error:', err.message);
    process.exit(1);
  }
}

const app = require('./src/server');
start();