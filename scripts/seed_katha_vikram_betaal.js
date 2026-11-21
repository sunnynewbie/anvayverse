#!/usr/bin/env node
/**
 * seed_katha_vikram_betaal.js
 * ---------------------------------------------------------------------------
 * Seeds the "Vikram & Betaal (Kathasaritsagara)" KATHA universe, its 26 stories
 * (VB-00 .. VB-25), and all 114 multilingual scene segments into MongoDB Atlas.
 *
 * Scope:
 *   - katha_universes : 1 document  (u-vikram-betaal)
 *   - katha_stories   : 26 documents (story-vikram-betaal-<slug>)
 *   - katha_segments  : 114 documents (segment-vikram-betaal-<slug>-<sceneNumber>)
 *
 * Usage:
 *   node scripts/seed_katha_vikram_betaal.js            # dry run against MongoDB Atlas
 *   node scripts/seed_katha_vikram_betaal.js --apply    # write / upsert to MongoDB Atlas
 *   node scripts/seed_katha_vikram_betaal.js --offline  # validate offline without DB
 * ---------------------------------------------------------------------------
 */

const fs = require('fs');
const path = require('path');

const APPLY = process.argv.includes('--apply');
const OFFLINE = process.argv.includes('--offline');

const OUT_DIR = path.join(__dirname, 'data/katha/out');
const UNIVERSE_FILE = path.join(OUT_DIR, 'vikram-betaal.universe.json');
const STORIES_FILE = path.join(OUT_DIR, 'vikram-betaal.stories.json');
const SEGMENTS_FILE = path.join(OUT_DIR, 'vikram-betaal.segments.json');

const UNIVERSE_ID = 'u-vikram-betaal';

const VOLATILE = new Set(['createdAt', 'updatedAt', '_id']);

function diffFields(oldDoc, newDoc) {
  if (!oldDoc) return Object.keys(newDoc);
  const changed = [];
  for (const k of Object.keys(newDoc)) {
    if (VOLATILE.has(k)) continue;
    if (JSON.stringify(oldDoc[k] ?? null) !== JSON.stringify(newDoc[k] ?? null)) {
      changed.push(k);
    }
  }
  return changed;
}

async function main() {
  console.log('='.repeat(70));
  console.log('KATHA Seed & Synchronization: Vikram & Betaal');
  console.log(`Mode: ${APPLY ? '>>> APPLY (Writes Enabled) <<<' : OFFLINE ? 'OFFLINE Validation (No Network)' : 'DRY RUN (Read-Only Comparison)'}`);
  console.log('='.repeat(70));

  if (!fs.existsSync(UNIVERSE_FILE) || !fs.existsSync(STORIES_FILE) || !fs.existsSync(SEGMENTS_FILE)) {
    console.log('[INFO] Pre-compiled JSON datasets not found. Compiling via build_and_generate_vikram_betaal.py...');
    const { execSync } = require('child_process');
    execSync('python scripts/build_and_generate_vikram_betaal.py', { stdio: 'inherit' });
  }

  const universe = JSON.parse(fs.readFileSync(UNIVERSE_FILE, 'utf8'));
  const stories = JSON.parse(fs.readFileSync(STORIES_FILE, 'utf8'));
  const segments = JSON.parse(fs.readFileSync(SEGMENTS_FILE, 'utf8'));

  console.log('\n[OK] Loaded dataset:');
  console.log(`     - Universe:  ${universe._id} ("${universe.titleEn}")`);
  console.log(`     - Stories:   ${stories.length} stories (VB-00 .. VB-${String(stories.length - 1).padStart(2, '0')})`);
  console.log(`     - Segments:  ${segments.length} discrete multilingual scene documents`);

  const storyIds = new Set(stories.map(s => s._id));
  const storyKeys = new Set(stories.map(s => s.canonicalStoryKey));
  const segmentKeys = new Set(segments.map(s => s.canonicalSegmentKey));

  if (storyIds.size !== stories.length) throw new Error('Duplicate story IDs detected!');
  if (storyKeys.size !== stories.length) throw new Error('Duplicate canonicalStoryKeys detected!');
  if (segmentKeys.size !== segments.length) throw new Error('Duplicate canonicalSegmentKeys detected!');

  for (const seg of segments) {
    if (!storyIds.has(seg.storyId)) {
      throw new Error(`Orphan segment ${seg._id}: storyId ${seg.storyId} does not exist in stories!`);
    }
    if (!seg.localizedBlocks?.en?.length || !seg.localizedBlocks?.hi?.length || !seg.localizedBlocks?.gu?.length) {
      throw new Error(`Segment ${seg._id} missing complete en/hi/gu localized blocks!`);
    }
  }
  console.log('[OK] Structural integrity verified: 0 orphan segments, 100% trilingual block coverage.');

  let db = null;
  let existingUniverse = null;
  const existingStoriesMap = new Map();
  const existingSegmentsMap = new Map();

  const plan = {
    mode: APPLY ? 'apply' : OFFLINE ? 'offline' : 'dry-run',
    timestamp: new Date().toISOString(),
    universe: null,
    stories: [],
    segments: [],
    summary: {},
  };

  if (!OFFLINE) {
    const { connect } = require('../server/src/db');
    db = await connect();

    await db.collection('katha_universes').createIndex({ slug: 1 }, { unique: true });
    await db.collection('katha_stories').createIndex({ canonicalStoryKey: 1 }, { unique: true });
    await db.collection('katha_stories').createIndex({ universeId: 1, displayOrder: 1 });
    await db.collection('katha_segments').createIndex({ canonicalSegmentKey: 1 }, { unique: true });
    await db.collection('katha_segments').createIndex({ storyId: 1, displayOrder: 1 });

    existingUniverse = await db.collection('katha_universes').findOne({ _id: UNIVERSE_ID });
    const foundStories = await db.collection('katha_stories').find({ universeId: UNIVERSE_ID }).toArray();
    for (const s of foundStories) existingStoriesMap.set(s._id, s);

    const foundSegments = await db.collection('katha_segments').find({
      $or: [{ universeId: UNIVERSE_ID }, { storyId: { $in: Array.from(storyIds) } }],
    }).toArray();
    for (const seg of foundSegments) existingSegmentsMap.set(seg._id, seg);
  }

  if (!existingUniverse) {
    plan.universe = { op: 'insert', _id: universe._id, titleEn: universe.titleEn };
  } else {
    const ch = diffFields(existingUniverse, universe);
    plan.universe = { op: ch.length ? 'update' : 'unchanged', _id: universe._id, changedFields: ch };
  }

  for (const s of stories) {
    const ex = existingStoriesMap.get(s._id);
    if (!ex) {
      plan.stories.push({ op: 'insert', _id: s._id, code: s.sourceStoryCode, titleEn: s.titleEn, scenes: s.totalSegments });
    } else {
      const ch = diffFields(ex, s);
      plan.stories.push({ op: ch.length ? 'update' : 'unchanged', _id: s._id, code: s.sourceStoryCode, changedFields: ch });
    }
  }

  for (const seg of segments) {
    const ex = existingSegmentsMap.get(seg._id);
    if (!ex) {
      plan.segments.push({ op: 'insert', _id: seg._id, storyId: seg.storyId, scene: seg.sceneNumber });
    } else {
      const ch = diffFields(ex, seg);
      plan.segments.push({ op: ch.length ? 'update' : 'unchanged', _id: seg._id, storyId: seg.storyId, scene: seg.sceneNumber, changedFields: ch });
    }
  }

  const countOps = (arr, op) => arr.filter(x => x.op === op).length;
  plan.summary = {
    universe: plan.universe.op,
    stories: {
      total: stories.length,
      insert: countOps(plan.stories, 'insert'),
      update: countOps(plan.stories, 'update'),
      unchanged: countOps(plan.stories, 'unchanged'),
    },
    segments: {
      total: segments.length,
      insert: countOps(plan.segments, 'insert'),
      update: countOps(plan.segments, 'update'),
      unchanged: countOps(plan.segments, 'unchanged'),
    },
  };

  console.log(`\n[katha_universes]  ${plan.universe.op.toUpperCase()}  ${universe._id} ("${universe.titleEn}", ${universe.storiesCount} stories)`);
  console.log(`[katha_stories]    Total=${stories.length} | Insert=${plan.summary.stories.insert} | Update=${plan.summary.stories.update} | Unchanged=${plan.summary.stories.unchanged}`);
  console.log(`[katha_segments]   Total=${segments.length} | Insert=${plan.summary.segments.insert} | Update=${plan.summary.segments.update} | Unchanged=${plan.summary.segments.unchanged}`);

  const planPath = path.join(OUT_DIR, 'vikram-betaal.plan.json');
  fs.writeFileSync(planPath, JSON.stringify(plan, null, 2), 'utf8');
  console.log(`\n[OK] Plan written to ${path.relative(process.cwd(), planPath)}`);

  if (APPLY && db) {
    const now = new Date();
    await db.collection('katha_universes').updateOne(
      { _id: universe._id },
      { $set: { ...universe, updatedAt: now }, $setOnInsert: { createdAt: now } },
      { upsert: true }
    );
    const storyOps = stories.map(s => ({
      updateOne: {
        filter: { _id: s._id },
        update: { $set: { ...s, updatedAt: now }, $setOnInsert: { createdAt: now } },
        upsert: true,
      },
    }));
    await db.collection('katha_stories').bulkWrite(storyOps, { ordered: true });
    const segOps = segments.map(seg => ({
      updateOne: {
        filter: { _id: seg._id },
        update: { $set: { ...seg, updatedAt: now }, $setOnInsert: { createdAt: now } },
        upsert: true,
      },
    }));
    await db.collection('katha_segments').bulkWrite(segOps, { ordered: true });
    console.log('\n[OK] Applied Vikram & Betaal universe, stories, and segments to MongoDB Atlas.');
  }

  if (db) {
    const { close } = require('../server/src/db');
    await close();
  }
}

main().catch(err => {
  console.error('\n[FATAL ERROR]:', err.message);
  process.exit(1);
});
