// Route tests for /api/katha against an in-memory database. Never connects to MongoDB.
const assert = require('assert');
const express = require('express');
const dbModule = require('./src/db');

// Just enough of the MongoDB query language for these routes.
function matches(doc, filter) {
  return Object.entries(filter).every(([key, want]) => {
    if (key === '$or') return want.some(f => matches(doc, f));
    const values = key.split('.').reduce(
      (found, part) => found.flatMap(v => (Array.isArray(v) ? v.map(x => x?.[part]) : [v?.[part]])),
      [doc],
    ).flat();
    if (want instanceof RegExp) return values.some(v => typeof v === 'string' && want.test(v));
    if (want && typeof want === 'object') {
      if (want.$in) return values.some(v => want.$in.includes(v ?? null));
      if ('$ne' in want) return values.every(v => v !== want.$ne);
    }
    return values.includes(want);
  });
}

function collection(items) {
  const cursor = list => ({
    sort: spec => cursor([...list].sort((a, b) => {
      for (const key of Object.keys(spec)) {
        if (a[key] !== b[key]) return a[key] > b[key] ? 1 : -1;
      }
      return 0;
    })),
    skip: n => cursor(list.slice(n)),
    limit: n => cursor(list.slice(0, n)),
    toArray: async () => list,
  });
  return {
    items,
    find: (filter = {}) => cursor(items.filter(d => matches(d, filter))),
    findOne: async filter => items.find(d => matches(d, filter)) || null,
    countDocuments: async (filter = {}) => items.filter(d => matches(d, filter)).length,
    updateOne: async (filter, update, options = {}) => {
      if (!items.some(d => matches(d, filter)) && options.upsert) {
        items.push({ ...filter, ...update.$setOnInsert });
      }
    },
  };
}

const story = (id, order, status = 'published') => ({
  _id: id, slug: id, universeId: 'u1', displayOrder: order, status, titleEn: `Jackal ${id}`,
});
const scene = (id, storyId, extra = {}) => ({
  _id: id, storyId, displayOrder: 1, status: 'published',
  localizedBlocks: {
    en: [{ type: 'quote', text: 'The jackal howled.' }],
    gu: [{ type: 'paragraph', text: 'શિયાળ' }, { type: 'quote', text: 'શિયાળ રડ્યું.' }],
  },
  ...extra,
});

const data = {
  katha_universes: collection([]),
  katha_stories: collection([story('a', 1), story('hidden', 2, 'draft'), story('b', 3)]),
  katha_segments: collection([
    scene('a1', 'a'),
    scene('a-draft', 'a', { status: 'draft' }),
    scene('b1', 'b', { narration: { gu: { fullAudioUrl: '/x.mp3' } } }),
    scene('h1', 'hidden'),
  ]),
  katha_reports: collection([]),
};
dbModule.getDb = () => ({ collection: name => data[name] });

async function main() {
  const app = express();
  app.use(express.json());
  app.use('/api/katha', require('./src/routes/katha'));
  const server = app.listen(0);
  const base = `http://127.0.0.1:${server.address().port}/api/katha`;
  const get = async path => {
    const res = await fetch(base + path);
    return { status: res.status, body: await res.json() };
  };

  try {
    const list = (await get('/stories')).body;
    assert.deepStrictEqual(list.map(s => s.id), ['a', 'b']);
    assert.strictEqual(list[0].nextStoryId, 'b', 'next story skips drafts');
    assert.strictEqual(list[1].nextStoryId, null);
    assert.deepStrictEqual(list[0].availableLanguages, ['gu', 'en']);
    assert.strictEqual(list[0].readingMinutes, 1);
    assert.strictEqual(list[0].hasNarration, false);
    assert.strictEqual(list[1].hasNarration, true);
    assert.strictEqual((await get('/stories/a')).body.nextStoryId, 'b');

    const scenes = (await get('/segments?storyId=a&lang=hi')).body;
    assert.deepStrictEqual(scenes.map(s => s.id), ['a1'], 'draft scenes are hidden');
    assert.strictEqual(scenes[0].lang, 'hi');
    assert.strictEqual(scenes[0].servedLang, 'gu', 'reports the fallback language');
    assert.deepStrictEqual((await get('/segments?storyId=hidden')).body, []);
    assert.strictEqual((await get('/segments/a-draft')).status, 404);
    assert.strictEqual((await get('/segments/a1?lang=en')).body.servedLang, 'en');

    const found = (await get('/search?q=jackal')).body;
    assert.deepStrictEqual(found.stories.map(s => s.id).sort(), ['a', 'b']);
    assert.deepStrictEqual(found.quotes.map(q => q.segmentId).sort(), ['a1', 'b1']);
    assert.ok(found.quotes.every(q => q.sceneNumber >= 1 && typeof q.isLesson === 'boolean'));
    assert.deepStrictEqual(Object.keys(found.sceneMatches).sort(), ['a', 'b']);

    const inGujarati = (await get('/search?q=howled&lang=gu')).body.quotes;
    assert.deepStrictEqual(inGujarati.map(q => [q.lang, q.text]), [['gu', 'શિયાળ રડ્યું.'], ['gu', 'શિયાળ રડ્યું.']],
      'an English word finds the line in the story language');
    const inHindi = (await get('/search?q=howled&lang=hi')).body.quotes;
    assert.ok(inHindi.every(q => q.lang === 'en'), 'keeps the matched line when there is no translation');
    console.log('  ✓ Katha stories, scenes and search passed');

    const post = body => fetch(`${base}/reports`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    }).then(r => r.status);
    const report = {
      id: 'rep-1', category: 'translationIssue', description: ' typo ',
      languageCode: 'gu', storyId: 'a', createdAt: '2026-12-08T10:00:00.000Z',
    };
    assert.strictEqual(await post(report), 201);
    assert.strictEqual(await post(report), 201, 'a retry is accepted');
    assert.strictEqual(data.katha_reports.items.length, 1, '...and stored once');
    assert.strictEqual(data.katha_reports.items[0].description, 'typo');
    assert.strictEqual(await post({ ...report, id: 'rep-2', category: 'nope' }), 400);
    assert.strictEqual(await post({ ...report, id: { $ne: null } }), 400);
    assert.strictEqual(await post({ ...report, id: 'rep-3', storyId: ['a'] }), 400);
    assert.strictEqual(await post({ ...report, id: 'rep-4', description: 'x'.repeat(2001) }), 400);
    for (let i = 0; i < 3; i++) await post(report);
    assert.strictEqual(await post(report), 201);
    assert.strictEqual(await post(report), 429, 'rate limited after 10 a minute');
    console.log('  ✓ Katha reports passed');
  } finally {
    server.close();
  }
}

main().catch(err => {
  console.error('Katha tests failed:', err);
  process.exit(1);
});
