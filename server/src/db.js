const path = require('path');
// Load environment variables from api/.env or root .env
require('dotenv').config({ path: path.resolve(__dirname, '../.env') });
require('dotenv').config({ path: path.resolve(__dirname, '../../.env') });
require('dotenv').config();

const mongoose = require('mongoose');

// Serverless-optimized connection caching across Vercel Lambda container invocations
let cached = global.mongoose;
if (!cached) {
  cached = global.mongoose = { conn: null, promise: null };
}

async function connect() {
  if (cached.conn && mongoose.connection.readyState === 1) {
    return cached.conn;
  }

  const uri = process.env.MONGODB_URI || 'mongodb+srv://sunnysorare_db_user:xcmSCUvCb58ppa7G@cluster0.nbyix9t.mongodb.net/bhaktivani?retryWrites=true&w=majority';
  const dbName = process.env.MONGODB_DB || 'bhaktivani';
  if (!uri) {
    throw new Error('MONGODB_URI is not set');
  }

  if (!cached.promise) {
    const opts = {
      dbName,
      bufferCommands: false,
      connectTimeoutMS: 5000,
      serverSelectionTimeoutMS: 5000,
      maxPoolSize: 2,       // Strict serverless limit: max 2 connections per lambda container
      minPoolSize: 0,       // Never keep idle sockets open when container freezes
      maxIdleTimeMS: 10000, // Close idle connections after 10 seconds
      socketTimeoutMS: 20000,
    };

    cached.promise = mongoose.connect(uri, opts).then((m) => {
      return m.connection.db;
    });
  }

  try {
    cached.conn = await cached.promise;
    return cached.conn;
  } catch (error) {
    cached.promise = null;
    console.error('Error connecting to MongoDB:', error.message);
    throw error;
  }
}

function getDb() {
  if (!mongoose.connection.db) {
    throw new Error('Database not connected. Call connect() first.');
  }
  return mongoose.connection.db;
}

/**
 * Returns the active collection name, respecting the DB_VERSION (defaulting to v2).
 * Allows graceful fallback and reversible deployment.
 */
function getCollectionName(baseName) {
  const version = process.env.DB_VERSION || 'v2';
  if (version === 'v2') {
    const v2Collections = ['works', 'forms', 'deities', 'occasions'];
    if (v2Collections.includes(baseName)) {
      return `${baseName}_v2`;
    }
  }
  return baseName;
}

async function close() {
  await mongoose.disconnect();
}

async function ping() {
  const timeoutPromise = new Promise((_, reject) =>
    setTimeout(() => reject(new Error('Database ping timeout')), 2500)
  );
  const pingPromise = (async () => {
    const database = await connect();
    await database.command({ ping: 1 });
    return true;
  })();
  return Promise.race([pingPromise, timeoutPromise]);
}

module.exports = { connect, getDb, getCollectionName, close, ping };
