const express = require('express');
const { rateLimit, ipKeyGenerator } = require('express-rate-limit');
const { getDb } = require('../db');

const router = express.Router();

// Apply Edge CDN caching headers on all GET endpoints in this router
// Allows Edge CDN / Vercel Edge nodes to cache responses with fast revalidation
const CACHE_HEADER = 'public, max-age=300, s-maxage=86400, stale-while-revalidate=604800';

router.use((req, res, next) => {
  if (req.method === 'GET') {
    res.setHeader('Cache-Control', CACHE_HEADER);
    res.setHeader('Vary', 'Accept, Accept-Encoding');
  }
  next();
});

// Documents written before statuses existed have none; they count as published.
const PUBLISHED_SEGMENT = { $in: ['published', null] };
const LANGUAGES = ['gu', 'hi', 'en'];
const WORDS_PER_MINUTE = 130; // read-aloud pace

/** What a story's scenes say about it: languages, length and narration. */
function storyFacts(segments) {
  const blocksOf = (seg, lang) => (seg.localizedBlocks || {})[lang] || [];
  const availableLanguages = LANGUAGES.filter(
    lang => segments.length > 0 && segments.every(seg => blocksOf(seg, lang).length > 0),
  );

  const countLang = availableLanguages.includes('en') ? 'en' : availableLanguages[0];
  const words = countLang
    ? segments
      .flatMap(seg => blocksOf(seg, countLang))
      .reduce((n, b) => n + (b.text ? b.text.trim().split(/\s+/).length : 0), 0)
    : 0;

  const hasNarration = segments.some(seg =>
    Object.keys(seg.narration || {}).length > 0
    || Object.values(seg.localizedBlocks || {}).some(blocks => blocks.some(b => b.audioUrl)));

  return {
    availableLanguages,
    readingMinutes: words ? Math.max(1, Math.round(words / WORDS_PER_MINUTE)) : null,
    hasNarration,
  };
}

/** Formats stories and adds the fields derived from scenes and neighbours. */
async function formatStories(db, stories, lang) {
  if (!stories.length) return [];

  const [segments, siblings] = await Promise.all([
    db.collection('katha_segments')
      .find(
        { storyId: { $in: stories.map(s => s._id) }, status: PUBLISHED_SEGMENT },
        { projection: { storyId: 1, localizedBlocks: 1, narration: 1 } },
      )
      .toArray(),
    db.collection('katha_stories')
      .find(
        { universeId: { $in: [...new Set(stories.map(s => s.universeId))] }, status: 'published' },
        { projection: { _id: 1, universeId: 1, displayOrder: 1 } },
      )
      .sort({ displayOrder: 1, _id: 1 })
      .toArray(),
  ]);

  return stories.map(story => {
    const inUniverse = siblings.filter(s => s.universeId === story.universeId);
    const at = inUniverse.findIndex(s => s._id === story._id);
    return {
      ...formatStory(story, lang),
      ...storyFacts(segments.filter(seg => seg.storyId === story._id)),
      nextStoryId: at >= 0 && inUniverse[at + 1] ? inUniverse[at + 1]._id : null,
    };
  });
}

/** The language whose blocks are returned when [lang] is asked for. */
function resolveBlocks(localized, lang) {
  const servedLang = [lang, 'gu', 'en', ...Object.keys(localized)]
    .find(l => localized[l] && localized[l].length) || lang;
  return { servedLang, blocks: localized[servedLang] || [] };
}

/**
 * Normalizes a universe document for client responses.
 */
function formatUniverse(u) {
  if (!u) return null;
  return {
    _id: u._id,
    id: u._id || u.id,
    slug: u.slug,
    titleEn: u.titleEn || '',
    titleGu: u.titleGu || '',
    titleHi: u.titleHi || '',
    shortDescriptionEn: u.shortDescriptionEn || '',
    shortDescriptionGu: u.shortDescriptionGu || '',
    shortDescriptionHi: u.shortDescriptionHi || '',
    longDescriptionEn: u.longDescriptionEn || null,
    longDescriptionGu: u.longDescriptionGu || null,
    longDescriptionHi: u.longDescriptionHi || null,
    coverAssetUrl: u.coverAssetUrl || '',
    displayOrder: typeof u.displayOrder === 'number' ? u.displayOrder : 0,
    status: u.status || 'published',
    storiesCount: typeof u.storiesCount === 'number' ? u.storiesCount : 0,
  };
}

/**
 * Normalizes a story document, optionally resolving title/intro/retellingNote by language.
 */
function formatStory(s, lang) {
  if (!s) return null;
  const base = {
    _id: s._id,
    id: s._id || s.id,
    universeId: s.universeId,
    slug: s.slug,
    canonicalStoryKey: s.canonicalStoryKey || null,
    titleEn: s.titleEn || '',
    titleGu: s.titleGu || '',
    titleHi: s.titleHi || '',
    introductionEn: s.introductionEn || '',
    introductionGu: s.introductionGu || '',
    introductionHi: s.introductionHi || '',
    retellingNoteEn: s.retellingNoteEn || '',
    retellingNoteGu: s.retellingNoteGu || '',
    retellingNoteHi: s.retellingNoteHi || '',
    coverAssetUrl: s.coverAssetUrl || '',
    images: s.images || null,
    displayOrder: typeof s.displayOrder === 'number' ? s.displayOrder : 0,
    totalSegments: typeof s.totalSegments === 'number' ? s.totalSegments : 1,
    status: s.status || 'published',
    contentVersion: typeof s.contentVersion === 'number' ? s.contentVersion : 1,
    sources: s.sources || [],
    fidelityNotes: s.fidelityNotes || {},
    // Optional catalogue fields (e.g. Vikram & Betaal riddle tales)
    sourceStoryCode: s.sourceStoryCode || null,
    storySequence: typeof s.storySequence === 'number' ? s.storySequence : null,
    storyType: s.storyType || null,
    betaalRiddleEn: s.betaalRiddleEn || null,
    betaalRiddleGu: s.betaalRiddleGu || null,
    betaalRiddleHi: s.betaalRiddleHi || null,
    vikramVerdictEn: s.vikramVerdictEn || null,
    vikramVerdictGu: s.vikramVerdictGu || null,
    vikramVerdictHi: s.vikramVerdictHi || null,
    betaalOptions: s.betaalOptions || null,
    colorPalette: s.colorPalette || [],
  };

  if (lang) {
    const l = lang.toLowerCase();
    if (l === 'gu') {
      base.title = s.titleGu || s.titleEn;
      base.introduction = s.introductionGu || s.introductionEn;
      base.retellingNote = s.retellingNoteGu || s.retellingNoteEn;
      base.betaalRiddle = s.betaalRiddleGu || s.betaalRiddleEn || null;
      base.vikramVerdict = s.vikramVerdictGu || s.vikramVerdictEn || null;
    } else if (l === 'hi') {
      base.title = s.titleHi || s.titleEn;
      base.introduction = s.introductionHi || s.introductionEn;
      base.retellingNote = s.retellingNoteHi || s.retellingNoteEn;
      base.betaalRiddle = s.betaalRiddleHi || s.betaalRiddleEn || null;
      base.vikramVerdict = s.vikramVerdictHi || s.vikramVerdictEn || null;
    } else {
      base.title = s.titleEn;
      base.introduction = s.introductionEn;
      base.retellingNote = s.retellingNoteEn;
      base.betaalRiddle = s.betaalRiddleEn || null;
      base.vikramVerdict = s.vikramVerdictEn || null;
    }
    base.lang = l;
  }

  return base;
}

/**
 * Formats full segment document (including localized content blocks and narration).
 */
function formatSegment(seg, lang) {
  if (!seg) return null;
  const doc = {
    _id: seg._id,
    id: seg._id || seg.id,
    storyId: seg.storyId,
    canonicalSegmentKey: seg.canonicalSegmentKey,
    displayOrder: typeof seg.displayOrder === 'number' ? seg.displayOrder : 1,
    titleEn: seg.titleEn || null,
    titleGu: seg.titleGu || null,
    titleHi: seg.titleHi || null,
    status: seg.status || 'published',
    sources: seg.sources || [],
    illustrationBriefs: seg.illustrationBriefs || [],
    narration: seg.narration || {},
    localizedBlocks: seg.localizedBlocks || {},
  };

  if (lang) {
    const l = lang.toLowerCase();
    doc.lang = l;
    doc.title = l === 'gu' ? (seg.titleGu || seg.titleEn) : (l === 'hi' ? (seg.titleHi || seg.titleEn) : seg.titleEn);
    const { servedLang, blocks } = resolveBlocks(seg.localizedBlocks || {}, l);
    doc.servedLang = servedLang;
    doc.blocks = blocks;
    delete doc.localizedBlocks; // Prune multi-language tree to optimize payload by ~68%
  }

  return doc;
}

/**
 * Formats segment metadata (excluding heavy localized content blocks) for list views.
 */
function formatSegmentMeta(seg, lang) {
  if (!seg) return null;
  const meta = {
    _id: seg._id,
    id: seg._id || seg.id,
    storyId: seg.storyId,
    canonicalSegmentKey: seg.canonicalSegmentKey,
    displayOrder: typeof seg.displayOrder === 'number' ? seg.displayOrder : 1,
    titleEn: seg.titleEn || null,
    titleGu: seg.titleGu || null,
    titleHi: seg.titleHi || null,
    status: seg.status || 'published',
    sources: seg.sources || [],
    illustrationBriefs: seg.illustrationBriefs || [],
  };

  if (lang) {
    const l = lang.toLowerCase();
    meta.title = l === 'gu' ? (seg.titleGu || seg.titleEn) : (l === 'hi' ? (seg.titleHi || seg.titleEn) : seg.titleEn);
    meta.lang = l;
  }

  return meta;
}

// ============================================================================
// 1. GET /api/katha/universes
// Lists all universes from 'katha_universes' sorted by displayOrder.
// Supports pagination via query params: page, limit.
// ============================================================================
router.get('/universes', async (req, res) => {
  try {
    const db = getDb();
    const filter = {};
    if (req.query.status && req.query.status !== 'all') {
      filter.status = req.query.status;
    } else if (!req.query.status) {
      filter.status = { $ne: 'archived' };
    }

    const hasPagination = req.query.page !== undefined || req.query.limit !== undefined;
    const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 100);

    let query = db.collection('katha_universes')
      .find(filter)
      .sort({ displayOrder: 1 });

    if (hasPagination) {
      query = query.skip((page - 1) * limit).limit(limit);
    }

    const [universes, total] = await Promise.all([
      query.toArray(),
      db.collection('katha_universes').countDocuments(filter),
    ]);

    res.setHeader('Cache-Control', CACHE_HEADER);
    const formatted = universes.map(formatUniverse);

    if (hasPagination) {
      return res.json({
        universes: formatted,
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      });
    }

    return res.json(formatted);
  } catch (err) {
    console.error('Error fetching Katha universes:', err);
    return res.status(500).json({ error: 'Failed to fetch universes', details: err.message });
  }
});

// ============================================================================
// 2. GET /api/katha/universes/:id
// Returns single universe by id or slug.
// ============================================================================
router.get('/universes/:id', async (req, res) => {
  try {
    const db = getDb();
    const idOrSlug = req.params.id;

    const universe = await db.collection('katha_universes').findOne({
      $or: [{ _id: idOrSlug }, { id: idOrSlug }, { slug: idOrSlug }]
    });

    if (!universe) {
      return res.status(404).json({ error: `Universe '${idOrSlug}' not found` });
    }

    res.setHeader('Cache-Control', CACHE_HEADER);
    return res.json(formatUniverse(universe));
  } catch (err) {
    console.error(`Error fetching Katha universe '${req.params.id}':`, err);
    return res.status(500).json({ error: 'Failed to fetch universe', details: err.message });
  }
});

// ============================================================================
// 3. GET /api/katha/feed
// Returns featured stories and recent universes for mobile home/explore screen.
// (Placed before /stories/:idOrSlug to avoid route parameter collision)
// ============================================================================
router.get('/feed', async (req, res) => {
  try {
    const db = getDb();
    const lang = req.query.lang || null;

    const [universes, featuredStories] = await Promise.all([
      db.collection('katha_universes')
        .find({ status: { $ne: 'archived' } })
        .sort({ displayOrder: 1 })
        .toArray(),
      db.collection('katha_stories')
        .find({ status: 'published' })
        .sort({ displayOrder: 1 })
        .limit(10)
        .toArray(),
    ]);

    res.setHeader('Cache-Control', CACHE_HEADER);
    return res.json({
      featuredStories: await formatStories(db, featuredStories, lang),
      universes: universes.map(formatUniverse),
    });
  } catch (err) {
    console.error('Error fetching Katha feed:', err);
    return res.status(500).json({ error: 'Failed to fetch feed', details: err.message });
  }
});

// ============================================================================
// 4. GET /api/katha/search
// Full-text search across story titles and moral quotes with query param 'q'.
// ============================================================================
const LINE_TYPES = ['quote', 'moral', 'verse'];

router.get('/search', async (req, res) => {
  try {
    const db = getDb();
    const q = (req.query.q || '').trim();
    const lang = req.query.lang || null;

    if (!q) {
      return res.json({
        query: '',
        total: 0,
        stories: [],
        quotes: [],
      });
    }

    // Escape regex special characters to prevent regex injection
    const escaped = q.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    const regex = new RegExp(escaped, 'i');

    // 1. Search stories by titles and introductions across all 3 languages
    const storyFilter = {
      status: 'published',
      $or: [
        { titleEn: regex },
        { titleGu: regex },
        { titleHi: regex },
        { introductionEn: regex },
        { introductionGu: regex },
        { introductionHi: regex },
        { slug: regex }
      ]
    };

    const storiesByTitle = await db.collection('katha_stories')
      .find(storyFilter)
      .limit(20)
      .toArray();

    // 2. Search segments for moral quotes / verses matching 'q'
    const segmentFilter = {
      status: PUBLISHED_SEGMENT,
      $or: [
        { 'localizedBlocks.en.text': regex },
        { 'localizedBlocks.gu.text': regex },
        { 'localizedBlocks.hi.text': regex },
        { titleEn: regex },
        { titleGu: regex },
        { titleHi: regex },
      ]
    };

    const matchedSegments = await db.collection('katha_segments')
      .find(segmentFilter)
      .limit(30)
      .toArray();

    // Fetch any additional published stories whose segments matched
    const known = new Set(storiesByTitle.map(s => s._id));
    const missingStoryIds = [...new Set(matchedSegments.map(s => s.storyId))]
      .filter(id => id && !known.has(id));
    const additionalStories = missingStoryIds.length
      ? await db.collection('katha_stories')
        .find({ _id: { $in: missingStoryIds }, status: 'published' })
        .toArray()
      : [];
    const allStories = storiesByTitle.concat(additionalStories);
    const publishedIds = new Set(allStories.map(s => s._id));

    // The last scene of each matched story, whose closing quote is its lesson.
    const lastScene = {};
    if (publishedIds.size) {
      const scenes = await db.collection('katha_segments')
        .find(
          { storyId: { $in: [...publishedIds] }, status: PUBLISHED_SEGMENT },
          { projection: { storyId: 1, displayOrder: 1 } },
        )
        .toArray();
      for (const s of scenes) {
        lastScene[s.storyId] = Math.max(lastScene[s.storyId] || 0, s.displayOrder || 1);
      }
    }

    // Extract matching lines, only from stories that are published
    const quotes = [];
    const sceneMatches = {};
    for (const seg of matchedSegments) {
      if (!publishedIds.has(seg.storyId)) continue;
      const sceneNumber = seg.displayOrder || 1;
      sceneMatches[seg.storyId] = Math.min(sceneMatches[seg.storyId] || sceneNumber, sceneNumber);
      const linesIn = lKey => {
        const blocks = seg.localizedBlocks?.[lKey];
        return Array.isArray(blocks) ? blocks.filter(b => LINE_TYPES.includes(b.type) && b.text) : [];
      };
      const readerLines = linesIn(lang);
      const added = new Set();
      for (const lKey of ['gu', 'hi', 'en']) {
        const lines = linesIn(lKey);
        const closing = [...lines].reverse().find(b => b.type === 'quote');
        lines.forEach((b, i) => {
          if (!regex.test(b.text)) return;
          // Show the line in the reader's language even when the words matched
          // another one. Lines pair up by position, so only when the counts agree.
          const paired = readerLines.length === lines.length ? readerLines[i] : null;
          const shown = paired || b;
          const shownLang = paired ? lang : lKey;
          if (added.has(`${shownLang}:${shown.text}`)) return;
          added.add(`${shownLang}:${shown.text}`);
          quotes.push({
            storyId: seg.storyId,
            segmentId: seg._id,
            lang: shownLang,
            type: shown.type,
            text: shown.text,
            speaker: shown.speaker || null,
            sceneNumber,
            isLesson: b.type === 'moral' || (b === closing && sceneNumber === lastScene[seg.storyId]),
          });
        });
      }
    }

    res.setHeader('Cache-Control', CACHE_HEADER);
    return res.json({
      query: q,
      total: allStories.length,
      stories: await formatStories(db, allStories, lang),
      quotes,
      sceneMatches,
    });
  } catch (err) {
    console.error('Error executing Katha search:', err);
    return res.status(500).json({ error: 'Search failed', details: err.message });
  }
});

// ============================================================================
// 5. GET /api/katha/stories
// Query params: universeId, lang ('en', 'hi', 'gu'), status, page, limit.
// Supports pagination via query params: page, limit.
// ============================================================================
router.get('/stories', async (req, res) => {
  try {
    const db = getDb();
    const filter = {};

    if (req.query.universeId) {
      filter.universeId = req.query.universeId;
    }

    if (req.query.status && req.query.status !== 'all') {
      filter.status = req.query.status;
    } else if (!req.query.status) {
      filter.status = 'published';
    }

    const lang = req.query.lang || null;
    const hasPagination = req.query.page !== undefined || req.query.limit !== undefined;
    const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 100);

    let query = db.collection('katha_stories')
      .find(filter)
      .sort({ displayOrder: 1, _id: 1 });

    if (hasPagination) {
      query = query.skip((page - 1) * limit).limit(limit);
    }

    const [stories, total] = await Promise.all([
      query.toArray(),
      db.collection('katha_stories').countDocuments(filter),
    ]);

    res.setHeader('Cache-Control', CACHE_HEADER);
    const formatted = await formatStories(db, stories, lang);

    if (hasPagination) {
      return res.json({
        stories: formatted,
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      });
    }

    return res.json(formatted);
  } catch (err) {
    console.error('Error fetching Katha stories:', err);
    return res.status(500).json({ error: 'Failed to fetch stories', details: err.message });
  }
});

// ============================================================================
// 6. GET /api/katha/stories/:idOrSlug
// Detailed story info.
// ============================================================================
router.get('/stories/:idOrSlug', async (req, res) => {
  try {
    const db = getDb();
    const idOrSlug = req.params.idOrSlug;
    const lang = req.query.lang || null;

    const story = await db.collection('katha_stories').findOne({
      $or: [{ _id: idOrSlug }, { id: idOrSlug }, { slug: idOrSlug }]
    });

    if (!story) {
      return res.status(404).json({ error: `Story '${idOrSlug}' not found` });
    }

    res.setHeader('Cache-Control', CACHE_HEADER);
    const [formatted] = await formatStories(db, [story], lang);
    return res.json(formatted);
  } catch (err) {
    console.error(`Error fetching Katha story '${req.params.idOrSlug}':`, err);
    return res.status(500).json({ error: 'Failed to fetch story', details: err.message });
  }
});

// ============================================================================
// 7. GET /api/katha/stories/:storyId/segments
// List of segments for a story. Returns full content blocks by default for reader,
// or metadata only if ?metadataOnly=true.
// ============================================================================
async function handleStorySegmentsRequest(req, res, storyIdOrSlug) {
  try {
    const db = getDb();
    const lang = req.query.lang || null;
    const metadataOnly = req.query.metadataOnly === 'true';

    // Resolve target story ID in case slug was passed
    let targetStoryId = storyIdOrSlug;
    const story = await db.collection('katha_stories').findOne({
      $or: [{ _id: storyIdOrSlug }, { id: storyIdOrSlug }, { slug: storyIdOrSlug }]
    });
    if (story) {
      targetStoryId = story._id;
      if (story.status && story.status !== 'published') return res.json([]);
    }
    const filter = { storyId: targetStoryId, status: PUBLISHED_SEGMENT };

    if (metadataOnly) {
      // Project only metadata fields (omit large localizedBlocks array for fast index listing)
      const segments = await db.collection('katha_segments').find(
        filter,
        {
          projection: {
            _id: 1,
            id: 1,
            storyId: 1,
            canonicalSegmentKey: 1,
            displayOrder: 1,
            titleEn: 1,
            titleHi: 1,
            titleGu: 1,
            status: 1,
            sources: 1,
            illustrationBriefs: 1,
          }
        }
      ).sort({ displayOrder: 1 }).toArray();

      res.setHeader('Cache-Control', CACHE_HEADER);
      return res.json(segments.map(s => formatSegmentMeta(s, lang)));
    }

    // Default: fetch full segment documents with localizedBlocks and narration
    const segments = await db.collection('katha_segments')
      .find(filter)
      .sort({ displayOrder: 1 })
      .toArray();

    res.setHeader('Cache-Control', CACHE_HEADER);
    return res.json(segments.map(s => formatSegment(s, lang)));
  } catch (err) {
    console.error(`Error fetching segments for story '${storyIdOrSlug}':`, err);
    return res.status(500).json({ error: 'Failed to fetch story segments', details: err.message });
  }
}

router.get('/stories/:storyId/segments', async (req, res) => {
  return handleStorySegmentsRequest(req, res, req.params.storyId);
});

// Direct alias for Flutter client: GET /api/katha/segments?storyId=...
router.get('/segments', async (req, res) => {
  const storyId = req.query.storyId;
  if (!storyId) {
    return res.status(400).json({ error: 'Query parameter "storyId" is required' });
  }
  return handleStorySegmentsRequest(req, res, storyId);
});

// ============================================================================
// 8. GET /api/katha/segments/:segmentId
// Query param: lang (optional).
// If lang is provided, resolves and returns single-language 'blocks: [...]'.
// If omitted, returns 'localizedBlocks: { en, hi, gu }'.
// ============================================================================
router.get('/segments/:segmentId', async (req, res) => {
  try {
    const db = getDb();
    const segmentId = req.params.segmentId;
    const lang = req.query.lang ? req.query.lang.toLowerCase() : null;

    const seg = await db.collection('katha_segments').findOne({
      $or: [{ _id: segmentId }, { id: segmentId }, { canonicalSegmentKey: segmentId }]
    });

    if (!seg || (seg.status && seg.status !== 'published')) {
      return res.status(404).json({ error: `Segment '${segmentId}' not found` });
    }

    const localized = seg.localizedBlocks || {};

    const responseDoc = {
      _id: seg._id,
      id: seg._id || seg.id,
      storyId: seg.storyId,
      canonicalSegmentKey: seg.canonicalSegmentKey,
      displayOrder: typeof seg.displayOrder === 'number' ? seg.displayOrder : 1,
      titleEn: seg.titleEn || null,
      titleGu: seg.titleGu || null,
      titleHi: seg.titleHi || null,
      status: seg.status || 'published',
      sources: seg.sources || [],
      illustrationBriefs: seg.illustrationBriefs || [],
    };

    if (lang) {
      // Resolve single-language blocks with fallback (requested -> gu -> en -> first available)
      const { servedLang, blocks } = resolveBlocks(localized, lang);
      responseDoc.lang = lang;
      responseDoc.servedLang = servedLang;
      responseDoc.title = lang === 'gu'
        ? (seg.titleGu || seg.titleEn)
        : (lang === 'hi' ? (seg.titleHi || seg.titleEn) : seg.titleEn);
      responseDoc.blocks = blocks;
    } else {
      // Return full multilingual localized blocks map
      responseDoc.localizedBlocks = localized;
    }

    res.setHeader('Cache-Control', CACHE_HEADER);
    return res.json(responseDoc);
  } catch (err) {
    console.error(`Error fetching Katha segment '${req.params.segmentId}':`, err);
    return res.status(500).json({ error: 'Failed to fetch segment', details: err.message });
  }
});

// ============================================================================
// 9. POST /api/katha/reports
// Anonymous "something is wrong" reports from the app. The client supplies the
// id so that a retried upload from its offline queue is stored only once.
// ============================================================================
const REPORT_CATEGORIES = [
  'factualInaccuracy', 'translationIssue', 'inappropriateContent', 'illustrationIssue',
  'brokenSourceLink', 'incorrectEditionOrTranslator', 'missingAttribution', 'other',
];
const REPORT_ID = /^[A-Za-z0-9_.-]{1,120}$/;
const MAX_DESCRIPTION = 2000;

const reportLimiter = rateLimit({
  windowMs: 60 * 1000,
  limit: 10,
  standardHeaders: true,
  legacyHeaders: false,
  // Behind Vercel every request arrives from the proxy; it passes the caller in x-real-ip.
  keyGenerator: req => ipKeyGenerator((process.env.VERCEL && req.headers['x-real-ip']) || req.ip),
  message: { error: 'Too many reports, please try again later' },
});

/** The report to store, or an error message for a malformed one. */
function parseReport(body) {
  const { id, category, description = '', languageCode } = body || {};
  if (typeof id !== 'string' || !REPORT_ID.test(id)) return { error: 'Invalid "id"' };
  if (!REPORT_CATEGORIES.includes(category)) return { error: 'Invalid "category"' };
  if (typeof description !== 'string' || description.length > MAX_DESCRIPTION) {
    return { error: `"description" must be text of at most ${MAX_DESCRIPTION} characters` };
  }
  if (typeof languageCode !== 'string' || !/^[a-z]{2,3}$/.test(languageCode)) {
    return { error: 'Invalid "languageCode"' };
  }

  const report = { category, description: description.trim(), languageCode };
  for (const key of ['universeId', 'storyId', 'segmentId']) {
    const value = body[key];
    if (value === undefined || value === null) continue;
    if (typeof value !== 'string' || !REPORT_ID.test(value)) return { error: `Invalid "${key}"` };
    report[key] = value;
  }
  const createdAt = new Date(body.createdAt);
  report.createdAt = Number.isNaN(createdAt.getTime()) ? new Date() : createdAt;
  return { id, report };
}

router.post('/reports', reportLimiter, async (req, res) => {
  const { id, report, error } = parseReport(req.body);
  if (error) return res.status(400).json({ error });

  try {
    await getDb().collection('katha_reports').updateOne(
      { _id: id },
      { $setOnInsert: { ...report, receivedAt: new Date(), status: 'new' } },
      { upsert: true },
    );
    return res.status(201).json({ id });
  } catch (err) {
    console.error('Error saving Katha report:', err);
    return res.status(500).json({ error: 'Failed to save report' });
  }
});

module.exports = router;
