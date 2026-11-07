const { getDb, getCollectionName } = require('../db');
const { buildLocalizedLabel, transliterate } = require('../services/transliterator');

function formatWork(work, targetLang) {
  if (!work) return null;

  // 1. Resolve title
  let titleMap;
  if (work.title && typeof work.title === 'object') {
    titleMap = work.title;
  } else {
    const englishTitle = work.title_en || work.title || '';
    titleMap = buildLocalizedLabel(englishTitle);
  }

  // 2. Resolve stanzas
  let stanzas = [];
  if (Array.isArray(work.stanzas)) {
    stanzas = work.stanzas.map((st, idx) => {
      // Stanza label
      let labelMap;
      if (st.label && typeof st.label === 'object') {
        labelMap = st.label;
      } else {
        const englishLabel = st.label_en || (st.isRefrain ? 'Refrain' : `Stanza ${idx + 1}`);
        labelMap = buildLocalizedLabel(englishLabel);
      }

      // Canonical text fields
      const textEn = st.text_en || st.iast || '';
      const textGu = st.text || '';
      const textDeva = st.textDeva || '';

      // If specific targetLang requested in query
      let dynamicText = textGu || textDeva || textEn;
      if (targetLang) {
        const lang = targetLang.toLowerCase();
        if (lang === 'en' || lang === 'gujlish') {
          dynamicText = textEn || textGu || textDeva;
        } else if (lang === 'gu') {
          dynamicText = textGu || (textDeva ? transliterate(textDeva, 'gu') : transliterate(textEn, 'gu'));
        } else if (lang === 'hi' || lang === 'sa' || lang === 'mr') {
          dynamicText = textDeva || (textGu ? transliterate(textGu, 'hi') : transliterate(textEn, 'hi'));
        } else {
          // bn, te, ta
          const sourceText = textGu || textDeva || textEn;
          dynamicText = transliterate(sourceText, lang);
        }
      }

      return {
        order: st.order !== undefined ? st.order : idx + 1,
        label: labelMap,
        text: dynamicText,
        textDeva: textDeva || (textGu ? transliterate(textGu, 'hi') : transliterate(textEn, 'hi')),
        script: targetLang || st.script || (textDeva ? 'deva' : 'gu'),
        transliteratedBy: st.transliteratedBy || 'Bhakti Vani Verified Transliteration Engine',
        iast: textEn,
        text_en: textEn,
        meaning: st.meaning || null,
        isRefrain: Boolean(st.isRefrain),
      };
    });
  }

  return {
    ...work,
    title: titleMap,
    title_en: work.title_en || (titleMap && titleMap.en),
    stanzas,
  };
}

function buildFilter(query) {
  const filter = {};
  if (query.deityId) filter.deityId = query.deityId;
  if (query.formId) filter.formId = query.formId;
  if (query.language) filter.language = query.language;
  if (query.script) filter.script = query.script;

  if (query.occasionIds) {
    const ids = Array.isArray(query.occasionIds)
      ? query.occasionIds
      : query.occasionIds.split(',').map(s => s.trim()).filter(Boolean);
    if (ids.length) filter.occasionIds = { $in: ids };
  }

  // Handle status filter
  if (query.status && query.status !== 'all') {
    filter.status = query.status;
  } else if (!query.status) {
    // Default to published works
    filter.status = { $in: ['public_domain', 'permission_granted', 'own_content', 'licensed'] };
  }

  // Text search on title (gu/gujlish/hi/sa/mr/bn/ta/te/en/title_en), slug, or authorName
  if (query.search && query.search.trim()) {
    const term = query.search.trim();
    const regex = new RegExp(term, 'i');
    filter.$or = [
      { slug: regex },
      { title_en: regex },
      { 'title.gu': regex },
      { 'title.gujlish': regex },
      { 'title.hi': regex },
      { 'title.sa': regex },
      { 'title.mr': regex },
      { 'title.bn': regex },
      { 'title.ta': regex },
      { 'title.te': regex },
      { 'title.en': regex },
      { authorName: regex },
    ];
  }

  return filter;
}

// GET /api/works
async function listWorks(req, res) {
  try {
    const db = getDb();
    const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 100);
    const filter = buildFilter(req.query);
    const targetLang = req.query?.locale || req.query?.language || null;

    // Data minimization: omit stanzas in bulk list queries for efficiency & security.
    const projectOptions = req.query.includeStanzas === 'true' ? {} : { projection: { stanzas: 0 } };

    const collName = getCollectionName('works');
    const [works, total] = await Promise.all([
      db.collection(collName)
        .find(filter, projectOptions)
        .sort({ slug: 1 })
        .skip((page - 1) * limit)
        .limit(limit)
        .toArray(),
      db.collection(collName).countDocuments(filter),
    ]);

    const formattedWorks = works.map(w => formatWork(w, targetLang));

    res.json({
      works: formattedWorks,
      page,
      limit,
      total,
      totalPages: Math.ceil(total / limit),
    });
  } catch (err) {
    console.error('Error in listWorks:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// GET /api/works/:slug
async function getWork(req, res) {
  try {
    const db = getDb();
    const targetLang = req.query?.locale || req.query?.language || null;
    const work = await db.collection(getCollectionName('works')).findOne({ slug: req.params.slug });
    if (!work) {
      return res.status(404).json({ error: `Work not found with slug: ${req.params.slug}` });
    }
    res.json(formatWork(work, targetLang));
  } catch (err) {
    console.error('Error in getWork:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// POST /api/works
async function createWork(req, res) {
  try {
    const db = getDb();
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    const { slug, title, deityId, formId } = body;

    // Required fields validation
    if (!slug || typeof slug !== 'string' || !slug.trim()) {
      return res.status(400).json({ error: 'Field "slug" is required and must be a non-empty string' });
    }
    if (!title || typeof title !== 'object' || !title.gu || !title.gujlish) {
      return res.status(400).json({ error: 'Field "title" must be an object containing "gu" and "gujlish" strings' });
    }
    if (!deityId || typeof deityId !== 'string') {
      return res.status(400).json({ error: 'Field "deityId" is required (e.g. "D01")' });
    }
    if (!formId || typeof formId !== 'string') {
      return res.status(400).json({ error: 'Field "formId" is required (e.g. "aarti", "chalisa")' });
    }

    // Check slug conflict
    const cleanSlug = slug.trim().toLowerCase();
    const existing = await db.collection(getCollectionName('works')).findOne({ slug: cleanSlug });
    if (existing) {
      return res.status(409).json({ error: `Work with slug "${cleanSlug}" already exists` });
    }

    // Sanitize stanzas
    const langs = ['gu', 'gujlish', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en'];
    let stanzas = Array.isArray(body.stanzas) ? body.stanzas : [];
    stanzas = stanzas.map((st, idx) => {
      const rawLabel = st.label || {};
      const label = {};
      langs.forEach(l => {
        if (rawLabel[l]) label[l] = String(rawLabel[l]).trim();
      });
      if (!label.gu) label.gu = `કડી ${idx + 1}`;
      if (!label.gujlish) label.gujlish = `Kadi ${idx + 1}`;

      const textEn = st.text_en || st.iast || st.text || '';
      return {
        order: typeof st.order === 'number' ? st.order : idx + 1,
        label,
        label_en: label.en || label.gujlish || `Kadi ${idx + 1}`,
        text: st.text || '',
        textDeva: st.textDeva || null,
        script: st.script || 'gu',
        transliteratedBy: st.transliteratedBy || null,
        iast: st.iast || textEn,
        text_en: textEn,
        meaning: st.meaning || null,
        isRefrain: Boolean(st.isRefrain),
      };
    });

    const now = new Date();
    const newTitle = {};
    langs.forEach(l => {
      if (title[l]) newTitle[l] = String(title[l]).trim();
    });
    if (!newTitle.gu) newTitle.gu = String(title.gu || '').trim();
    if (!newTitle.gujlish) newTitle.gujlish = String(title.gujlish || '').trim();

    const titleEn = newTitle.en || newTitle.gujlish;

    const newWork = {
      _id: cleanSlug,
      slug: cleanSlug,
      title: newTitle,
      title_en: titleEn,
      deityId: deityId.trim(),
      deity: body.deity || null,
      formId: formId.trim(),
      form: body.form || null,
      occasionIds: Array.isArray(body.occasionIds) ? body.occasionIds : [],
      authorId: body.authorId || null,
      authorName: body.authorName || 'Traditional',
      language: body.language || 'gu',
      script: body.script || 'gu',
      durationMin: typeof body.durationMin === 'number' ? body.durationMin : (body.durationMin ? parseInt(body.durationMin, 10) : null),
      status: body.status || 'public_domain',
      sourceUrl: body.sourceUrl || null,
      licence: body.licence || 'public_domain',
      version: typeof body.version === 'number' ? body.version : 1,
      stanzas,
      createdAt: now.toISOString(),
      updatedAt: now.toISOString(),
    };

    await db.collection(getCollectionName('works')).insertOne(newWork);
    res.status(201).json(formatWork(newWork));
  } catch (err) {
    console.error('Error in createWork:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// PUT or PATCH /api/works/:slug
async function updateWork(req, res) {
  try {
    const db = getDb();
    const targetSlug = req.params.slug.trim().toLowerCase();
    const body = req.body;

    if (!body || typeof body !== 'object') {
      return res.status(400).json({ error: 'Request body must be a JSON object' });
    }

    const collName = getCollectionName('works');
    const existing = await db.collection(collName).findOne({ slug: targetSlug });
    if (!existing) {
      return res.status(404).json({ error: `Work not found with slug: ${targetSlug}` });
    }

    const updates = {};
    const langs = ['gu', 'gujlish', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en'];

    if (body.title && typeof body.title === 'object') {
      langs.forEach(l => {
        if (body.title[l] !== undefined) {
          updates[`title.${l}`] = String(body.title[l]).trim();
        }
      });
      if (body.title.en) {
        updates.title_en = String(body.title.en).trim();
      }
    } else if (body.title_en) {
      updates.title_en = String(body.title_en).trim();
    }

    const updatableFields = [
      'deityId', 'deity', 'formId', 'form', 'occasionIds',
      'authorId', 'authorName', 'language', 'script', 'durationMin',
      'status', 'sourceUrl', 'licence'
    ];
    for (const field of updatableFields) {
      if (body[field] !== undefined) {
        updates[field] = body[field];
      }
    }

    if (Array.isArray(body.stanzas)) {
      updates.stanzas = body.stanzas.map((st, idx) => {
        const rawLabel = st.label || {};
        const label = {};
        langs.forEach(l => {
          if (rawLabel[l]) label[l] = String(rawLabel[l]).trim();
        });
        if (!label.gu) label.gu = `કડી ${idx + 1}`;
        if (!label.gujlish) label.gujlish = `Kadi ${idx + 1}`;

        const textEn = st.text_en || st.iast || st.text || '';
        return {
          order: typeof st.order === 'number' ? st.order : idx + 1,
          label,
          label_en: label.en || label.gujlish || `Kadi ${idx + 1}`,
          text: st.text || '',
          textDeva: st.textDeva || null,
          script: st.script || 'gu',
          transliteratedBy: st.transliteratedBy || null,
          iast: st.iast || textEn,
          text_en: textEn,
          meaning: st.meaning || null,
          isRefrain: Boolean(st.isRefrain),
        };
      });
    }

    if (typeof body.version === 'number') {
      updates.version = body.version;
    } else if (body.incrementVersion) {
      updates.version = (existing.version || 1) + 1;
    }

    updates.updatedAt = new Date().toISOString();

    await db.collection(collName).updateOne({ slug: targetSlug }, { $set: updates });
    const updated = await db.collection(collName).findOne({ slug: targetSlug });

    res.json(formatWork(updated));
  } catch (err) {
    console.error('Error in updateWork:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

// DELETE /api/works/:slug
async function deleteWork(req, res) {
  try {
    const db = getDb();
    const targetSlug = req.params.slug.trim().toLowerCase();
    const collName = getCollectionName('works');

    const existing = await db.collection(collName).findOne({ slug: targetSlug });
    if (!existing) {
      return res.status(404).json({ error: `Work not found with slug: ${targetSlug}` });
    }

    await db.collection(collName).deleteOne({ slug: targetSlug });

    if (req.query.cascade === 'true') {
      await db.collection('rightsRegister').deleteOne({ workSlug: targetSlug });
    }

    res.json({
      message: `Work "${targetSlug}" deleted successfully`,
      slug: targetSlug,
    });
  } catch (err) {
    console.error('Error in deleteWork:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
}

module.exports = {
  listWorks,
  getWork,
  createWork,
  updateWork,
  deleteWork,
};
