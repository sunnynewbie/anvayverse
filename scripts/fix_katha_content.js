#!/usr/bin/env node
/**
 * Repairs two kinds of broken KATHA content, using only what is already stored:
 *
 *   1. Story and universe covers whose file is not on the site (404) take the
 *      first scene's picture.
 *   2. Gujarati and Hindi Betaal riddles and verdicts that still hold the English
 *      text take the translation from the story's closing quote.
 *
 * Usage:
 *   node scripts/fix_katha_content.js           # preview from the public API, no database
 *   node scripts/fix_katha_content.js --apply   # back up the old values, then write
 *
 * Safe to run again. Re-seeding from older datasets undoes it, so run it after.
 */

const fs = require('fs');
const path = require('path');

const APPLY = process.argv.includes('--apply');
const SITE = 'https://bhajanscapper.vercel.app';

// The labels the closing quote of a riddle tale is written with.
const LANGUAGES = [
  { suffix: 'Gu', code: 'gu', script: /[઀-૿]/, riddle: 'બેતાલની પહેલી', verdict: 'રાજા વિક્રમાદિત્યનો ન્યાય' },
  { suffix: 'Hi', code: 'hi', script: /[ऀ-ॿ]/, riddle: 'बेताल की पहेली', verdict: 'राजा विक्रमादित्य का न्याय' },
];

const byOrder = (a, b) => (a.displayOrder || 0) - (b.displayOrder || 0);

function riddleFields(story, segments) {
  const last = [...segments].sort(byOrder).pop();
  const fields = {};
  for (const lang of LANGUAGES) {
    const quote = (last?.localizedBlocks?.[lang.code] || []).filter((b) => b.type === 'quote').pop();
    const match = quote?.text?.match(
      new RegExp(`^\\s*${lang.riddle}:\\s*([\\s\\S]+?)\\s+—\\s+${lang.verdict}:\\s*([\\s\\S]+?)\\s*$`),
    );
    if (!match) continue;
    [['betaalRiddle', match[1]], ['vikramVerdict', match[2]]].forEach(([name, text]) => {
      const key = name + lang.suffix;
      if (story[key] && !lang.script.test(story[key]) && lang.script.test(text)) fields[key] = text;
    });
  }
  return fields;
}

function firstPicture(segments) {
  for (const segment of [...segments].sort(byOrder)) {
    const block = (segment.localizedBlocks?.en || []).find((b) => b.type === 'illustration');
    const url = block?.images?.fullWebp || block?.assetUrl;
    if (url) return { url, images: block.images || null };
  }
  return null;
}

const checked = new Map();

/** A few hundred requests in a row meet the odd dropped connection. */
async function request(url, options, attempt = 1) {
  try {
    return await fetch(url, options);
  } catch (error) {
    if (attempt === 4) throw new Error(`${url}: ${error.cause?.code || error.message}`);
    await new Promise((resolve) => setTimeout(resolve, 1000 * attempt));
    return request(url, options, attempt + 1);
  }
}

/** True only for a definite 404, so an outage never rewrites a good cover. */
async function isMissing(url) {
  if (!url) return true;
  if (!checked.has(url)) {
    const response = await request(new URL(url, SITE), { method: 'HEAD' });
    if (!response.ok && response.status !== 404) {
      throw new Error(`Cannot check ${url}: HTTP ${response.status}`);
    }
    checked.set(url, response.status === 404);
  }
  return checked.get(url);
}

async function plan(universes, stories, segmentsOf) {
  const changes = [];
  const pictures = new Map(); // universe id -> a picture that exists
  for (const story of [...stories].sort(byOrder)) {
    const segments = await segmentsOf(story);
    const set = riddleFields(story, segments);
    const picture = firstPicture(segments);
    const usable = picture && !(await isMissing(picture.url));
    if (usable && !pictures.has(story.universeId)) pictures.set(story.universeId, picture);
    if (await isMissing(story.coverAssetUrl)) {
      if (usable) {
        set.coverAssetUrl = picture.url;
        set.images = picture.images;
      } else {
        console.warn(`[WARN] ${story._id}: no cover and no scene picture`);
      }
    }
    if (Object.keys(set).length) changes.push({ collection: 'katha_stories', doc: story, set });
  }
  for (const universe of universes) {
    const picture = pictures.get(universe._id);
    if (picture && (await isMissing(universe.coverAssetUrl))) {
      changes.push({ collection: 'katha_universes', doc: universe, set: { coverAssetUrl: picture.url } });
    }
  }
  return changes;
}

async function getList(route, key) {
  const response = await request(SITE + route);
  if (!response.ok) throw new Error(`${route}: HTTP ${response.status}`);
  const data = await response.json();
  return Array.isArray(data) ? data : data[key];
}

function report(changes) {
  const count = (test) => changes.filter(test).length;
  console.log(`Story covers to replace:    ${count((c) => c.collection === 'katha_stories' && c.set.coverAssetUrl)}`);
  console.log(`Universe covers to replace: ${count((c) => c.collection === 'katha_universes')}`);
  console.log(`Riddle tales to translate:  ${count((c) => Object.keys(c.set).some((k) => k.startsWith('betaal')))}`);
}

async function main() {
  if (!APPLY) {
    const changes = await plan(
      await getList('/api/katha/universes', 'universes'),
      await getList('/api/katha/stories?limit=500', 'stories'),
      (story) => getList(`/api/katha/stories/${encodeURIComponent(story._id)}/segments`, 'segments'),
    );
    report(changes);
    console.log('Preview only. Nothing was written. Add --apply to write.');
    return;
  }

  const { connect } = require('../server/src/db');
  const db = await connect();
  const changes = await plan(
    await db.collection('katha_universes').find({}).toArray(),
    await db.collection('katha_stories').find({}).toArray(),
    (story) => db.collection('katha_segments').find({ storyId: story._id }).toArray(),
  );
  report(changes);
  if (!changes.length) return process.exit(0);

  const backup = path.join(__dirname, `data/katha/content-fix-backup-${Date.now()}.json`);
  fs.mkdirSync(path.dirname(backup), { recursive: true });
  const before = changes.map(({ collection, doc, set }) => ({
    collection,
    _id: doc._id,
    old: Object.fromEntries(Object.keys(set).map((k) => [k, doc[k] ?? null])),
  }));
  fs.writeFileSync(backup, JSON.stringify(before, null, 2));
  console.log(`Old values saved to ${backup}`);

  for (const { collection, doc, set } of changes) {
    await db.collection(collection).updateOne({ _id: doc._id }, { $set: { ...set, updatedAt: new Date() } });
  }
  console.log(`Updated ${changes.length} documents.`);
  process.exit(0);
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
