const mongoose = require('mongoose');
const { getDb } = require('../db');

async function deitiesForRawSource(req, res) {
  try {
    const db = getDb();
    const rawId = req.params.id;
    let query;
    try {
      query = { _id: new mongoose.Types.ObjectId(rawId) };
    } catch (e) {
      query = { _id: rawId };
    }
    const raw = await db.collection('raw_sources').findOne(query);
    if (!raw) {
      return res.status(404).json({ error: 'Raw source not found' });
    }
    const deityIds = raw.deityIds || [];
    if (deityIds.length === 0) {
      return res.json({ deityIds: [], deities: [] });
    }
    const deities = await db.collection('deities')
      .find({ id: { $in: deityIds } })
      .sort({ id: 1 })
      .toArray();
    res.json({ deityIds, deities });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

async function formsForRawSource(req, res) {
  try {
    const db = getDb();
    const rawId = req.params.id;
    let query;
    try {
      query = { _id: new mongoose.Types.ObjectId(rawId) };
    } catch (e) {
      query = { _id: rawId };
    }
    const raw = await db.collection('raw_sources').findOne(query);
    if (!raw) {
      return res.status(404).json({ error: 'Raw source not found' });
    }
    const formIds = raw.formIds || [];
    if (formIds.length === 0) {
      return res.json({ formIds: [], forms: [] });
    }
    const forms = await db.collection('forms')
      .find({ id: { $in: formIds } })
      .sort({ id: 1 })
      .toArray();
    res.json({ formIds, forms });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

async function rawSourcesForDeity(req, res) {
  try {
    const db = getDb();
    const deityId = req.params.id;
    const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 100);

    const filter = { deityIds: deityId };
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
      deityId,
      page,
      limit,
      total,
      totalPages: Math.ceil(total / limit),
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

async function rawSourcesForForm(req, res) {
  try {
    const db = getDb();
    const formId = req.params.id;
    const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 100);

    const filter = { formIds: formId };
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
      formId,
      page,
      limit,
      total,
      totalPages: Math.ceil(total / limit),
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

module.exports = { deitiesForRawSource, formsForRawSource, rawSourcesForDeity, rawSourcesForForm };
