const { getDb, getCollectionName } = require('../db');
const { buildLocalizedLabel } = require('../services/transliterator');

function formatForm(f) {
  if (!f) return null;
  // If v2 schema with English canonical 'en'
  const englishVal = f.en || (f.name && f.name.en) || f.gujlish || '';
  const localized = buildLocalizedLabel(englishVal);

  const gu = f.gu || (f.name && f.name.gu) || localized.gu;
  const gujlish = f.gujlish || (f.name && f.name.gujlish) || localized.gujlish;
  const hi = f.hi || (f.name && f.name.hi) || localized.hi;
  const sa = f.sa || (f.name && f.name.sa) || localized.sa;
  const mr = f.mr || (f.name && f.name.mr) || localized.mr;
  const bn = f.bn || (f.name && f.name.bn) || localized.bn;
  const ta = f.ta || (f.name && f.name.ta) || localized.ta;
  const te = f.te || (f.name && f.name.te) || localized.te;
  const en = f.en || (f.name && f.name.en) || localized.en;

  return {
    _id: f._id,
    id: f.id,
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

// GET /api/forms
async function listForms(req, res) {
  try {
    const db = getDb();
    const forms = await db.collection(getCollectionName('forms')).find().sort({ id: 1 }).toArray();
    res.json(forms.map(formatForm));
  } catch (err) {
    console.error('Error in listForms:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// GET /api/forms/:id
async function getForm(req, res) {
  try {
    const db = getDb();
    const form = await db.collection(getCollectionName('forms')).findOne({ id: req.params.id });
    if (!form) {
      return res.status(404).json({ error: `Form not found with id: ${req.params.id}` });
    }
    res.json(formatForm(form));
  } catch (err) {
    console.error('Error in getForm:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// POST /api/forms
async function createForm(req, res) {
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
      return res.status(400).json({ error: 'Field "id" is required (e.g. "shloka")' });
    }
    if (!gu || !gujlish) {
      return res.status(400).json({ error: 'Fields "gu" and "gujlish" (or "name: { gu, gujlish }") are required' });
    }

    const existing = await db.collection(getCollectionName('forms')).findOne({ id });
    if (existing) {
      return res.status(409).json({ error: `Form with id "${id}" already exists` });
    }

    const langs = ['gu', 'gujlish', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en'];
    const newForm = {
      id,
      en: String(body.en || body.gujlish || gujlish).trim(),
      gu: String(gu).trim(),
      gujlish: String(gujlish).trim(),
    };
    langs.forEach(l => {
      const val = body[l] || (body.name && body.name[l]);
      if (val) newForm[l] = String(val).trim();
    });

    await db.collection(getCollectionName('forms')).insertOne(newForm);
    res.status(201).json(formatForm(newForm));
  } catch (err) {
    console.error('Error in createForm:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// PUT /api/forms/:id
async function updateForm(req, res) {
  try {
    const db = getDb();
    const targetId = req.params.id;
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    const existing = await db.collection(getCollectionName('forms')).findOne({ id: targetId });
    if (!existing) {
      return res.status(404).json({ error: `Form not found with id: ${targetId}` });
    }

    const updates = {};
    const langs = ['gu', 'gujlish', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en'];
    langs.forEach(l => {
      const val = body[l] || (body.name && body.name[l]);
      if (val !== undefined) {
        updates[l] = String(val).trim();
      }
    });

    await db.collection(getCollectionName('forms')).updateOne({ id: targetId }, { $set: updates });
    const updated = await db.collection(getCollectionName('forms')).findOne({ id: targetId });

    res.json(formatForm(updated));
  } catch (err) {
    console.error('Error in updateForm:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// DELETE /api/forms/:id
async function deleteForm(req, res) {
  try {
    const db = getDb();
    const targetId = req.params.id;

    const existing = await db.collection(getCollectionName('forms')).findOne({ id: targetId });
    if (!existing) {
      return res.status(404).json({ error: `Form not found with id: ${targetId}` });
    }

    await db.collection(getCollectionName('forms')).deleteOne({ id: targetId });
    res.json({ message: `Form "${targetId}" deleted successfully`, id: targetId });
  } catch (err) {
    console.error('Error in deleteForm:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

module.exports = {
  listForms,
  getForm,
  createForm,
  updateForm,
  deleteForm,
};

