const { getDb } = require('../db');

// GET /api/contentVersions
async function listVersions(req, res) {
  try {
    const db = getDb();
    const versions = await db.collection('contentVersions')
      .find()
      .sort({ version: -1 })
      .toArray();
    res.json({ versions });
  } catch (err) {
    console.error('Error in listVersions:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// GET /api/contentVersions/latest
async function getLatestVersion(req, res) {
  try {
    const db = getDb();
    const latest = await db.collection('contentVersions')
      .find()
      .sort({ version: -1 })
      .limit(1)
      .toArray();

    if (!latest || latest.length === 0) {
      return res.status(404).json({ error: 'No content versions found' });
    }
    res.json(latest[0]);
  } catch (err) {
    console.error('Error in getLatestVersion:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// POST /api/contentVersions
async function createVersion(req, res) {
  try {
    const db = getDb();
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    let version = body.version;
    if (typeof version !== 'number') {
      // Auto-compute next version
      const latest = await db.collection('contentVersions')
        .find()
        .sort({ version: -1 })
        .limit(1)
        .toArray();
      version = (latest && latest[0] && typeof latest[0].version === 'number') ? latest[0].version + 1 : 1;
    }

    const newVersion = {
      version,
      releasedAt: body.releasedAt || new Date().toISOString(),
      notes: body.notes || body.changeList || `Release version ${version}`,
      changeList: body.changeList || body.notes || '',
    };

    await db.collection('contentVersions').insertOne(newVersion);
    res.status(201).json(newVersion);
  } catch (err) {
    console.error('Error in createVersion:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

module.exports = {
  listVersions,
  getLatestVersion,
  createVersion,
};
