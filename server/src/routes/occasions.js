const { getDb, getCollectionName } = require('../db');
const { buildLocalizedLabel } = require('../services/transliterator');

function formatOccasion(o) {
  if (!o) return null;
  const englishVal = o.en || (o.name && o.name.en) || o.gujlish || '';
  const localized = buildLocalizedLabel(englishVal);

  const gu = o.gu || (o.name && o.name.gu) || localized.gu;
  const gujlish = o.gujlish || (o.name && o.name.gujlish) || localized.gujlish;
  const hi = o.hi || (o.name && o.name.hi) || localized.hi;
  const sa = o.sa || (o.name && o.name.sa) || localized.sa;
  const mr = o.mr || (o.name && o.name.mr) || localized.mr;
  const bn = o.bn || (o.name && o.name.bn) || localized.bn;
  const ta = o.ta || (o.name && o.name.ta) || localized.ta;
  const te = o.te || (o.name && o.name.te) || localized.te;
  const en = o.en || (o.name && o.name.en) || localized.en;

  return {
    _id: o._id,
    id: o.id,
    group: o.group || null,
    group_gu: o.group_gu || (o.group ? buildLocalizedLabel(o.group).gu : null),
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
  };
}

// GET /api/occasions
async function listOccasions(req, res) {
  try {
    const db = getDb();
    const filter = {};
    if (req.query.group) {
      filter.group = req.query.group;
    }

    const occasions = await db.collection(getCollectionName('occasions')).find(filter).sort({ id: 1 }).toArray();
    res.json(occasions.map(formatOccasion));
  } catch (err) {
    console.error('Error in listOccasions:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// GET /api/occasions/:id
async function getOccasion(req, res) {
  try {
    const db = getDb();
    const occasion = await db.collection(getCollectionName('occasions')).findOne({ id: req.params.id });
    if (!occasion) {
      return res.status(404).json({ error: `Occasion not found with id: ${req.params.id}` });
    }
    res.json(formatOccasion(occasion));
  } catch (err) {
    console.error('Error in getOccasion:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// POST /api/occasions
async function createOccasion(req, res) {
  try {
    const db = getDb();
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    const id = body.id && String(body.id).trim().toLowerCase();
    const gu = body.gu || (body.name && body.name.gu);
    const gujlish = body.gujlish || (body.name && body.name.gujlish);

    if (!id) {
      return res.status(400).json({ error: 'Field "id" is required (e.g. "tahevar-holi")' });
    }
    if (!gu || !gujlish) {
      return res.status(400).json({ error: 'Fields "gu" and "gujlish" (or "name: { gu, gujlish }") are required' });
    }

    const existing = await db.collection(getCollectionName('occasions')).findOne({ id });
    if (existing) {
      return res.status(409).json({ error: `Occasion with id "${id}" already exists` });
    }

    const langs = ['gu', 'gujlish', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en'];
    const newOccasion = {
      id,
      group: body.group || null,
      group_gu: body.group_gu || null,
      en: String(body.en || body.gujlish || gujlish).trim(),
      gu: String(gu).trim(),
      gujlish: String(gujlish).trim(),
    };
    langs.forEach(l => {
      const val = body[l] || (body.name && body.name[l]);
      if (val) newOccasion[l] = String(val).trim();
    });

    await db.collection(getCollectionName('occasions')).insertOne(newOccasion);
    res.status(201).json(formatOccasion(newOccasion));
  } catch (err) {
    console.error('Error in createOccasion:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// PUT /api/occasions/:id
async function updateOccasion(req, res) {
  try {
    const db = getDb();
    const targetId = req.params.id;
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    const existing = await db.collection(getCollectionName('occasions')).findOne({ id: targetId });
    if (!existing) {
      return res.status(404).json({ error: `Occasion not found with id: ${targetId}` });
    }

    const updates = {};
    if (body.group !== undefined) updates.group = body.group;
    if (body.group_gu !== undefined) updates.group_gu = body.group_gu;

    const langs = ['gu', 'gujlish', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en'];
    langs.forEach(l => {
      const val = body[l] || (body.name && body.name[l]);
      if (val !== undefined) {
        updates[l] = String(val).trim();
      }
    });

    await db.collection(getCollectionName('occasions')).updateOne({ id: targetId }, { $set: updates });
    const updated = await db.collection(getCollectionName('occasions')).findOne({ id: targetId });

    res.json(formatOccasion(updated));
  } catch (err) {
    console.error('Error in updateOccasion:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// DELETE /api/occasions/:id
async function deleteOccasion(req, res) {
  try {
    const db = getDb();
    const targetId = req.params.id;

    const existing = await db.collection(getCollectionName('occasions')).findOne({ id: targetId });
    if (!existing) {
      return res.status(404).json({ error: `Occasion not found with id: ${targetId}` });
    }

    await db.collection(getCollectionName('occasions')).deleteOne({ id: targetId });
    res.json({ message: `Occasion "${targetId}" deleted successfully`, id: targetId });
  } catch (err) {
    console.error('Error in deleteOccasion:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

module.exports = {
  listOccasions,
  getOccasion,
  createOccasion,
  updateOccasion,
  deleteOccasion,
};
