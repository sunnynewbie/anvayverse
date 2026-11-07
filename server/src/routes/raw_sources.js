const mongoose = require('mongoose');
const { getDb } = require('../db');

function parseIdQuery(idStr) {
  try {
    return { _id: new mongoose.Types.ObjectId(idStr) };
  } catch (e) {
    return { _id: idStr };
  }
}

// GET /api/raw_sources
async function listRawSources(req, res) {
  try {
    const db = getDb();
    const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 100);
    const filter = {};

    if (req.query.deityId) {
      filter.deityIds = req.query.deityId;
    }
    if (req.query.formId) {
      filter.formIds = req.query.formId;
    }
    if (req.query.licence) {
      filter.licence = req.query.licence;
    }
    if (req.query.search && req.query.search.trim()) {
      const term = req.query.search.trim();
      const regex = new RegExp(term, 'i');
      filter.$or = [
        { title: regex },
        { title_gujlish: regex },
        { author: regex },
      ];
    }

    const [sources, total] = await Promise.all([
      db.collection('raw_sources')
        .find(filter)
        .sort({ retrievedAt: -1 })
        .skip((page - 1) * limit)
        .limit(limit)
        .toArray(),
      db.collection('raw_sources').countDocuments(filter),
    ]);

    res.json({
      sources,
      page,
      limit,
      total,
      totalPages: Math.ceil(total / limit),
    });
  } catch (err) {
    console.error('Error in listRawSources:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// GET /api/raw_sources/:id
async function getRawSource(req, res) {
  try {
    const db = getDb();
    const query = parseIdQuery(req.params.id);
    const source = await db.collection('raw_sources').findOne(query);
    if (!source) {
      return res.status(404).json({ error: `Raw source not found with id: ${req.params.id}` });
    }
    res.json(source);
  } catch (err) {
    console.error('Error in getRawSource:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// POST /api/raw_sources
async function createRawSource(req, res) {
  try {
    const db = getDb();
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    if (!body.title) {
      return res.status(400).json({ error: 'Field "title" is required' });
    }

    const newDoc = {
      url: body.url || null,
      title: body.title,
      title_gujlish: body.title_gujlish || null,
      content: body.content || '',
      relation: body.relation || 'none',
      deityIds: Array.isArray(body.deityIds) ? body.deityIds : [],
      formIds: Array.isArray(body.formIds) ? body.formIds : [],
      licence: body.licence || 'public_domain',
      language: body.language || 'gu',
      occasionIds: Array.isArray(body.occasionIds) ? body.occasionIds : [],
      author: body.author || 'Traditional',
      authorDeathYear: body.authorDeathYear || null,
      hash: body.hash || null,
      sourceBatch: body.sourceBatch || null,
      retrievedAt: body.retrievedAt || new Date().toISOString(),
      revisionId: body.revisionId || null,
      sourceName: body.sourceName || 'Manual Entry',
    };

    const result = await db.collection('raw_sources').insertOne(newDoc);
    newDoc._id = result.insertedId;

    res.status(201).json(newDoc);
  } catch (err) {
    console.error('Error in createRawSource:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// PUT /api/raw_sources/:id
async function updateRawSource(req, res) {
  try {
    const db = getDb();
    const query = parseIdQuery(req.params.id);
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    const existing = await db.collection('raw_sources').findOne(query);
    if (!existing) {
      return res.status(404).json({ error: `Raw source not found with id: ${req.params.id}` });
    }

    const updates = {};
    const updatable = [
      'url', 'title', 'title_gujlish', 'content', 'relation',
      'deityIds', 'formIds', 'licence', 'language', 'occasionIds',
      'author', 'authorDeathYear', 'hash', 'sourceBatch', 'sourceName'
    ];
    for (const key of updatable) {
      if (body[key] !== undefined) {
        updates[key] = body[key];
      }
    }

    await db.collection('raw_sources').updateOne(query, { $set: updates });
    const updated = await db.collection('raw_sources').findOne(query);

    res.json(updated);
  } catch (err) {
    console.error('Error in updateRawSource:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// DELETE /api/raw_sources/:id
async function deleteRawSource(req, res) {
  try {
    const db = getDb();
    const query = parseIdQuery(req.params.id);

    const existing = await db.collection('raw_sources').findOne(query);
    if (!existing) {
      return res.status(404).json({ error: `Raw source not found with id: ${req.params.id}` });
    }

    await db.collection('raw_sources').deleteOne(query);
    res.json({ message: `Raw source "${req.params.id}" deleted successfully`, id: req.params.id });
  } catch (err) {
    console.error('Error in deleteRawSource:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

module.exports = {
  listRawSources,
  getRawSource,
  createRawSource,
  updateRawSource,
  deleteRawSource,
};

