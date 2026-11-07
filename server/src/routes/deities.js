const { getDb, getCollectionName } = require('../db');
const { buildLocalizedLabel } = require('../services/transliterator');

function formatDeity(d) {
  if (!d) return null;
  const englishVal = d.en || (d.name && d.name.en) || d.gujlish || '';
  const localized = buildLocalizedLabel(englishVal);

  const gu = d.gu || (d.name && d.name.gu) || localized.gu;
  const gujlish = d.gujlish || (d.name && d.name.gujlish) || localized.gujlish;
  const hi = d.hi || (d.name && d.name.hi) || localized.hi;
  const sa = d.sa || (d.name && d.name.sa) || localized.sa;
  const mr = d.mr || (d.name && d.name.mr) || localized.mr;
  const bn = d.bn || (d.name && d.name.bn) || localized.bn;
  const ta = d.ta || (d.name && d.name.ta) || localized.ta;
  const te = d.te || (d.name && d.name.te) || localized.te;
  const en = d.en || (d.name && d.name.en) || localized.en;

  return {
    _id: d._id,
    id: d.id,
    parentId: d.parentId || null,
    gu,
    gujlish,
    hi,
    sa,
    mr,
    bn,
    ta,
    te,
    en,
    name: { gu, gujlish, hi, sa, mr, bn, ta, te, en },
    imageUrl: d.imageUrl || null,
    avatarUrl: d.avatarUrl || null,
    mediaAssetId: d.mediaAssetId || null,
  };
}

// GET /api/deities
async function listDeities(req, res) {
  try {
    const db = getDb();
    const filter = {};
    if (req.query.parentId !== undefined) {
      filter.parentId = req.query.parentId === 'null' || req.query.parentId === '' ? null : req.query.parentId;
    }

    const deities = await db.collection(getCollectionName('deities')).find(filter).sort({ id: 1 }).toArray();
    res.json(deities.map(formatDeity));
  } catch (err) {
    console.error('Error in listDeities:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// GET /api/deities/:id
async function getDeity(req, res) {
  try {
    const db = getDb();
    const deity = await db.collection(getCollectionName('deities')).findOne({ id: req.params.id });
    if (!deity) {
      return res.status(404).json({ error: `Deity not found with id: ${req.params.id}` });
    }
    res.json(formatDeity(deity));
  } catch (err) {
    console.error('Error in getDeity:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// POST /api/deities
async function createDeity(req, res) {
  try {
    const db = getDb();
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    const id = body.id && String(body.id).trim();
    const gu = body.gu || (body.name && body.name.gu);
    const gujlish = body.gujlish || (body.name && body.name.gujlish);
    const parentId = body.parentId !== undefined ? (body.parentId || null) : null;

    if (!id) {
      return res.status(400).json({ error: 'Field "id" is required (e.g. "D21")' });
    }
    if (!gu || !gujlish) {
      return res.status(400).json({ error: 'Fields "gu" and "gujlish" (or "name: { gu, gujlish }") are required' });
    }

    const existing = await db.collection(getCollectionName('deities')).findOne({ id });
    if (existing) {
      return res.status(409).json({ error: `Deity with id "${id}" already exists` });
    }

    const langs = ['gu', 'gujlish', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en'];
    const newDeity = {
      id,
      parentId,
      en: String(body.en || body.gujlish || gujlish).trim(),
      gu: String(gu).trim(),
      gujlish: String(gujlish).trim(),
    };
    langs.forEach(l => {
      const val = body[l] || (body.name && body.name[l]);
      if (val) newDeity[l] = String(val).trim();
    });

    await db.collection(getCollectionName('deities')).insertOne(newDeity);
    res.status(201).json(formatDeity(newDeity));
  } catch (err) {
    console.error('Error in createDeity:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// PUT /api/deities/:id
async function updateDeity(req, res) {
  try {
    const db = getDb();
    const targetId = req.params.id;
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    const existing = await db.collection(getCollectionName('deities')).findOne({ id: targetId });
    if (!existing) {
      return res.status(404).json({ error: `Deity not found with id: ${targetId}` });
    }

    const updates = {};
    const langs = ['gu', 'gujlish', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en'];
    langs.forEach(l => {
      const val = body[l] || (body.name && body.name[l]);
      if (val !== undefined) {
        updates[l] = String(val).trim();
      }
    });

    if (body.parentId !== undefined) {
      updates.parentId = body.parentId || null;
    }

    await db.collection(getCollectionName('deities')).updateOne({ id: targetId }, { $set: updates });
    const updated = await db.collection(getCollectionName('deities')).findOne({ id: targetId });

    res.json(formatDeity(updated));
  } catch (err) {
    console.error('Error in updateDeity:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// DELETE /api/deities/:id
async function deleteDeity(req, res) {
  try {
    const db = getDb();
    const targetId = req.params.id;

    const existing = await db.collection(getCollectionName('deities')).findOne({ id: targetId });
    if (!existing) {
      return res.status(404).json({ error: `Deity not found with id: ${targetId}` });
    }

    await db.collection(getCollectionName('deities')).deleteOne({ id: targetId });
    res.json({ message: `Deity "${targetId}" deleted successfully`, id: targetId });
  } catch (err) {
    console.error('Error in deleteDeity:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

module.exports = {
  listDeities,
  getDeity,
  createDeity,
  updateDeity,
  deleteDeity,
};

