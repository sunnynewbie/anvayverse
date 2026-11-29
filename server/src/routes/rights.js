const { getDb } = require('../db');

// GET /api/rightsRegister
async function listRights(req, res) {
  try {
    const db = getDb();
    const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 100);
    const filter = {};

    if (req.query.licence) {
      filter.licence = req.query.licence;
    }

    const [rights, total] = await Promise.all([
      db.collection('rightsRegister')
        .find(filter)
        .sort({ workSlug: 1 })
        .skip((page - 1) * limit)
        .limit(limit)
        .toArray(),
      db.collection('rightsRegister').countDocuments(filter),
    ]);

    res.json({
      rights,
      page,
      limit,
      total,
      totalPages: Math.ceil(total / limit),
    });
  } catch (err) {
    console.error('Error in listRights:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// GET /api/rightsRegister/:slug
async function getRights(req, res) {
  try {
    const db = getDb();
    const rights = await db.collection('rightsRegister').findOne({ workSlug: req.params.slug });
    if (!rights) {
      return res.status(404).json({ error: `Rights record not found for work slug: ${req.params.slug}` });
    }
    res.json(rights);
  } catch (err) {
    console.error('Error in getRights:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// POST /api/rightsRegister
async function createRights(req, res) {
  try {
    const db = getDb();
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    const workSlug = (body.workSlug || body.slug || '').trim().toLowerCase();
    if (!workSlug) {
      return res.status(400).json({ error: 'Field "workSlug" is required' });
    }

    const existing = await db.collection('rightsRegister').findOne({ workSlug });
    if (existing) {
      return res.status(409).json({ error: `Rights record for work slug "${workSlug}" already exists` });
    }

    const newRecord = {
      workSlug,
      authorName: body.authorName || 'Traditional',
      authorDeathYear: body.authorDeathYear || null,
      deathDateRaw: body.deathDateRaw || null,
      deathYearNote: body.deathYearNote || null,
      licence: body.licence || 'public_domain',
      proofLink: body.proofLink || null,
      sourceUrl: body.sourceUrl || null,
      checkedBy: body.checkedBy || 'api-editor',
      checkedOn: body.checkedOn || new Date().toISOString(),
      revisionId: body.revisionId || '1',
    };

    await db.collection('rightsRegister').insertOne(newRecord);
    res.status(201).json(newRecord);
  } catch (err) {
    console.error('Error in createRights:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// PUT /api/rightsRegister/:slug
async function updateRights(req, res) {
  try {
    const db = getDb();
    const targetSlug = req.params.slug.trim().toLowerCase();
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    const existing = await db.collection('rightsRegister').findOne({ workSlug: targetSlug });
    if (!existing) {
      return res.status(404).json({ error: `Rights record not found for slug: ${targetSlug}` });
    }

    const updates = {};
    const updatable = [
      'authorName', 'authorDeathYear', 'deathDateRaw', 'deathYearNote',
      'licence', 'proofLink', 'sourceUrl', 'checkedBy', 'checkedOn', 'revisionId'
    ];
    for (const key of updatable) {
      if (body[key] !== undefined) {
        updates[key] = body[key];
      }
    }

    await db.collection('rightsRegister').updateOne({ workSlug: targetSlug }, { $set: updates });
    const updated = await db.collection('rightsRegister').findOne({ workSlug: targetSlug });

    res.json(updated);
  } catch (err) {
    console.error('Error in updateRights:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// DELETE /api/rightsRegister/:slug
async function deleteRights(req, res) {
  try {
    const db = getDb();
    const targetSlug = req.params.slug.trim().toLowerCase();

    const existing = await db.collection('rightsRegister').findOne({ workSlug: targetSlug });
    if (!existing) {
      return res.status(404).json({ error: `Rights record not found for slug: ${targetSlug}` });
    }

    await db.collection('rightsRegister').deleteOne({ workSlug: targetSlug });
    res.json({ message: `Rights record for "${targetSlug}" deleted successfully`, workSlug: targetSlug });
  } catch (err) {
    console.error('Error in deleteRights:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

module.exports = {
  listRights,
  getRights,
  createRights,
  updateRights,
  deleteRights,
};
