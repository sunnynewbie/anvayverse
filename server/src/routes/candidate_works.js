const { getDb } = require('../db');

// GET /api/candidate_works
async function listCandidateWorks(req, res) {
  try {
    const db = getDb();
    const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 100);
    const filter = {};

    if (req.query.gate) filter.gate = req.query.gate;
    if (req.query.deityId) filter.deityId = req.query.deityId;
    if (req.query.formId) filter.formId = req.query.formId;
    if (req.query.status) filter.status = req.query.status;

    const [candidateWorks, total] = await Promise.all([
      db.collection('candidate_works')
        .find(filter)
        .sort({ slug: 1 })
        .skip((page - 1) * limit)
        .limit(limit)
        .toArray(),
      db.collection('candidate_works').countDocuments(filter),
    ]);

    res.json({
      candidateWorks,
      page,
      limit,
      total,
      totalPages: Math.ceil(total / limit),
    });
  } catch (err) {
    console.error('Error in listCandidateWorks:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// GET /api/candidate_works/:slug
async function getCandidateWork(req, res) {
  try {
    const db = getDb();
    const targetSlug = req.params.slug.trim().toLowerCase();
    const doc = await db.collection('candidate_works').findOne({ slug: targetSlug });
    if (!doc) {
      return res.status(404).json({ error: `Candidate work not found with slug: ${targetSlug}` });
    }
    res.json(doc);
  } catch (err) {
    console.error('Error in getCandidateWork:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// POST /api/candidate_works
async function createCandidateWork(req, res) {
  try {
    const db = getDb();
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    const slug = body.slug && String(body.slug).trim().toLowerCase();
    if (!slug) {
      return res.status(400).json({ error: 'Field "slug" is required' });
    }

    const existing = await db.collection('candidate_works').findOne({ slug });
    if (existing) {
      return res.status(409).json({ error: `Candidate work with slug "${slug}" already exists` });
    }

    const newDoc = {
      _id: slug,
      slug,
      title: body.title || { gu: '', gujlish: '' },
      deityId: body.deityId || null,
      deity: body.deity || null,
      formId: body.formId || null,
      form: body.form || null,
      occasionIds: Array.isArray(body.occasionIds) ? body.occasionIds : [],
      authorId: body.authorId || null,
      authorName: body.authorName || null,
      language: body.language || 'gu',
      status: body.status || 'pending',
      version: typeof body.version === 'number' ? body.version : 1,
      gate: body.gate || 'pending',
      reasons: body.reasons || [],
      scores: body.scores || {},
      needsLabelReview: Boolean(body.needsLabelReview),
      stanzas: Array.isArray(body.stanzas) ? body.stanzas : [],
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    };

    await db.collection('candidate_works').insertOne(newDoc);
    res.status(201).json(newDoc);
  } catch (err) {
    console.error('Error in createCandidateWork:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// PUT /api/candidate_works/:slug
async function updateCandidateWork(req, res) {
  try {
    const db = getDb();
    const targetSlug = req.params.slug.trim().toLowerCase();
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    const existing = await db.collection('candidate_works').findOne({ slug: targetSlug });
    if (!existing) {
      return res.status(404).json({ error: `Candidate work not found with slug: ${targetSlug}` });
    }

    const updates = {};
    const updatable = [
      'title', 'deityId', 'deity', 'formId', 'form', 'occasionIds',
      'authorId', 'authorName', 'language', 'status', 'gate',
      'reasons', 'scores', 'needsLabelReview', 'stanzas'
    ];
    for (const key of updatable) {
      if (body[key] !== undefined) {
        updates[key] = body[key];
      }
    }
    updates.updatedAt = new Date().toISOString();

    await db.collection('candidate_works').updateOne({ slug: targetSlug }, { $set: updates });
    const updated = await db.collection('candidate_works').findOne({ slug: targetSlug });

    res.json(updated);
  } catch (err) {
    console.error('Error in updateCandidateWork:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// DELETE /api/candidate_works/:slug
async function deleteCandidateWork(req, res) {
  try {
    const db = getDb();
    const targetSlug = req.params.slug.trim().toLowerCase();

    const existing = await db.collection('candidate_works').findOne({ slug: targetSlug });
    if (!existing) {
      return res.status(404).json({ error: `Candidate work not found with slug: ${targetSlug}` });
    }

    await db.collection('candidate_works').deleteOne({ slug: targetSlug });
    res.json({ message: `Candidate work "${targetSlug}" deleted successfully`, slug: targetSlug });
  } catch (err) {
    console.error('Error in deleteCandidateWork:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

module.exports = {
  listCandidateWorks,
  getCandidateWork,
  createCandidateWork,
  updateCandidateWork,
  deleteCandidateWork,
};

