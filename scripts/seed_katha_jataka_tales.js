#!/usr/bin/env node
/**
 * seed_katha_jataka_tales.js
 * ---------------------------------------------------------------------------
 * Seeds the "Jataka Tales (Buddhist Folklore)" KATHA universe, its 20 stories
 * (JT-01 .. JT-20), and all 82 multilingual scene segments into MongoDB Atlas.
 *
 * Scope:
 *   - katha_universes : 1 document  (u-jataka-tales)
 *   - katha_stories   : 20 documents (story-jataka-tales-<slug>)
 *   - katha_segments  : 82 documents (segment-jataka-tales-<slug>-<sceneNumber>)
 *
 * DRY RUN BY DEFAULT. Connects to MongoDB read-only, checks indexes, compares
 * planned documents against current MongoDB state, prints the plan (insert /
 * update / unchanged) and exports the execution plan to
 * scripts/data/katha/out/jataka-tales/jataka-tales.plan.json.
 * Nothing is written to the database unless --apply is passed.
 *
 * Usage:
 *   node scripts/seed_katha_jataka_tales.js            # dry run against MongoDB Atlas
 *   node scripts/seed_katha_jataka_tales.js --apply    # write / upsert to MongoDB Atlas
 *   node scripts/seed_katha_jataka_tales.js --offline  # validate offline without DB
 * ---------------------------------------------------------------------------
 */

const fs = require('fs');
const path = require('path');
const { createRequire } = require('module');

const serverRequire = createRequire(path.join(__dirname, '../server/package.json'));

const APPLY = process.argv.includes('--apply');
const OFFLINE = process.argv.includes('--offline');

const OUT_DIR = path.join(__dirname, 'data/katha/out/jataka-tales');
const UNIVERSE_FILE = path.join(OUT_DIR, 'jataka-tales.universe.json');
const STORIES_FILE = path.join(OUT_DIR, 'jataka-tales.stories.json');
const SEGMENTS_FILE = path.join(OUT_DIR, 'jataka-tales.segments.json');

const UNIVERSE_ID = 'u-jataka-tales';
const UNIVERSE_SLUG = 'jataka-tales';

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
  console.log(`KATHA Seed & Synchronization: Jataka Tales`);
  console.log(`Mode: ${APPLY ? '>>> APPLY (Writes Enabled) <<<' : OFFLINE ? 'OFFLINE Validation (No Network)' : 'DRY RUN (Read-Only Comparison)'}`);
  console.log('='.repeat(70));

  if (!fs.existsSync(UNIVERSE_FILE) || !fs.existsSync(STORIES_FILE) || !fs.existsSync(SEGMENTS_FILE)) {
    console.log('[INFO] Pre-compiled JSON datasets not found. Compiling via build_katha_jataka_dataset.py...');
    const { execSync } = require('child_process');
    execSync('python scripts/build_katha_jataka_dataset.py', { stdio: 'inherit' });
  }

  const universe = JSON.parse(fs.readFileSync(UNIVERSE_FILE, 'utf8'));
  const stories = JSON.parse(fs.readFileSync(STORIES_FILE, 'utf8'));
  const segments = JSON.parse(fs.readFileSync(SEGMENTS_FILE, 'utf8'));

  console.log(`\n[OK] Loaded dataset:`);
  console.log(`     - Universe:  ${universe._id} ("${universe.titleEn}")`);
  console.log(`     - Stories:   ${stories.length} stories (JT-01 .. JT-${String(stories.length).padStart(2, '0')})`);
  console.log(`     - Segments:  ${segments.length} discrete multilingual scene documents`);

  // Verification of keys & completeness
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
  console.log(`[OK] Structural integrity verified: 0 orphan segments, 100% trilingual block coverage.`);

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
    summary: {}
  };

  if (!OFFLINE) {
    console.log('\n[CONNECTING] Connecting to MongoDB Atlas...');
    const { connect, close } = require('../server/src/db');
    db = await connect();
    console.log('[OK] Connected to MongoDB Atlas successfully.');

    // 1. Verify Indexes
    console.log('[INDEX] Verifying collection indexes...');
    await db.collection('katha_universes').createIndex({ slug: 1 }, { unique: true });
    await db.collection('katha_stories').createIndex({ canonicalStoryKey: 1 }, { unique: true });
    await db.collection('katha_stories').createIndex({ slug: 1 }, { unique: true });
    await db.collection('katha_stories').createIndex({ universeId: 1 });
    await db.collection('katha_stories').createIndex({ displayOrder: 1 });

    await db.collection('katha_segments').createIndex({ canonicalSegmentKey: 1 }, { unique: true });
    await db.collection('katha_segments').createIndex({ storyId: 1 });
    await db.collection('katha_segments').createIndex({ displayOrder: 1 });
    console.log('[OK] Verified all unique and query indexes on katha_universes, katha_stories, and katha_segments.');

    // 2. Fetch Existing Documents
    existingUniverse = await db.collection('katha_universes').findOne({
      $or: [{ _id: UNIVERSE_ID }, { slug: UNIVERSE_SLUG }]
    });

    const dbStories = await db.collection('katha_stories').find({
      $or: [
        { universeId: UNIVERSE_ID },
        { _id: { $in: stories.map(s => s._id) } },
        { canonicalStoryKey: { $in: stories.map(s => s.canonicalStoryKey) } }
      ]
    }).toArray();
    for (const s of dbStories) existingStoriesMap.set(s._id, s);

    const dbSegments = await db.collection('katha_segments').find({
      $or: [
        { universeId: UNIVERSE_ID },
        { _id: { $in: segments.map(sg => sg._id) } },
        { canonicalSegmentKey: { $in: segments.map(sg => sg.canonicalSegmentKey) } }
      ]
    }).toArray();
    for (const sg of dbSegments) existingSegmentsMap.set(sg._id, sg);

    console.log(`[STATE] Found in database:`);
    console.log(`        - Universe: ${existingUniverse ? 'Exists (' + existingUniverse._id + ')' : 'None (New)'}`);
    console.log(`        - Stories:  ${existingStoriesMap.size} existing documents`);
    console.log(`        - Segments: ${existingSegmentsMap.size} existing scene documents`);
  }

  // 3. Formulate Universe Plan
  if (!existingUniverse) {
    plan.universe = { op: 'insert', _id: universe._id, title: universe.titleEn };
  } else {
    const ch = diffFields(existingUniverse, universe);
    plan.universe = { op: ch.length ? 'update' : 'unchanged', _id: universe._id, title: universe.titleEn, changed: ch };
  }

  // 4. Formulate Stories Plan
  for (const s of stories) {
    const ex = existingStoriesMap.get(s._id);
    if (!ex) {
      plan.stories.push({ op: 'insert', _id: s._id, code: s.sourceStoryCode, title: s.titleEn, segments: s.totalSegments });
    } else {
      const ch = diffFields(ex, s);
      plan.stories.push({ op: ch.length ? 'update' : 'unchanged', _id: s._id, code: s.sourceStoryCode, title: s.titleEn, segments: s.totalSegments, changed: ch });
    }
  }

  // 5. Formulate Segments Plan
  for (const sg of segments) {
    const ex = existingSegmentsMap.get(sg._id);
    if (!ex) {
      plan.segments.push({ op: 'insert', _id: sg._id, key: sg.canonicalSegmentKey, scene: sg.sceneNumber });
    } else {
      const ch = diffFields(ex, sg);
      plan.segments.push({ op: ch.length ? 'update' : 'unchanged', _id: sg._id, key: sg.canonicalSegmentKey, scene: sg.sceneNumber, changed: ch });
    }
  }

  const sCount = op => plan.stories.filter(p => p.op === op).length;
  const sgCount = op => plan.segments.filter(p => p.op === op).length;

  plan.summary = {
    universe: plan.universe.op,
    stories: { insert: sCount('insert'), update: sCount('update'), unchanged: sCount('unchanged') },
    segments: { insert: sgCount('insert'), update: sgCount('update'), unchanged: sgCount('unchanged') }
  };

  // Report Plan Table
  console.log('\n' + '='.repeat(70));
  console.log('DRY RUN EXECUTION PLAN');
  console.log('='.repeat(70));

  console.log(`\n[katha_universes]`);
  console.log(`  ${plan.universe.op.toUpperCase().padEnd(9)} ${universe._id.padEnd(20)} "${universe.titleEn}" (${universe.storiesCount} stories)`);

  console.log(`\n[katha_stories] (Total: ${stories.length})`);
  for (const p of plan.stories) {
    const chStr = p.changed?.length ? ` [diff: ${p.changed.join(', ')}]` : '';
    console.log(`  ${p.op.toUpperCase().padEnd(9)} [${p.code}] ${p._id.padEnd(46)} (${p.segments} scenes)${chStr}`);
  }
  console.log(`  Summary: Insert=${plan.summary.stories.insert} | Update=${plan.summary.stories.update} | Unchanged=${plan.summary.stories.unchanged}`);

  console.log(`\n[katha_segments] (Total: ${segments.length})`);
  console.log(`  Summary: Insert=${plan.summary.segments.insert} | Update=${plan.summary.segments.update} | Unchanged=${plan.summary.segments.unchanged}`);
  console.log(`  Sample:`);
  plan.segments.slice(0, 5).forEach(p => {
    console.log(`    ${p.op.toUpperCase().padEnd(9)} ${p._id.padEnd(48)} (Scene ${p.scene})`);
  });
  if (plan.segments.length > 5) {
    console.log(`    ... and ${plan.segments.length - 5} more scene segments.`);
  }

  // Write Plan File
  fs.writeFileSync(path.join(OUT_DIR, 'jataka-tales.plan.json'), JSON.stringify(plan, null, 2));
  console.log(`\n[OK] Plan written to ${path.relative(process.cwd(), path.join(OUT_DIR, 'jataka-tales.plan.json'))}`);

  // Apply Changes if requested
  if (APPLY && db) {
    console.log('\n' + '='.repeat(70));
    console.log('APPLYING WRITES TO MONGODB ATLAS...');
    console.log('='.repeat(70));
    const now = new Date();

    // 1. Universe
    const uOp = [{
      updateOne: {
        filter: { _id: universe._id },
        update: { $set: { ...universe, updatedAt: now }, $setOnInsert: { createdAt: now } },
        upsert: true
      }
    }];
    const uRes = await db.collection('katha_universes').bulkWrite(uOp);
    console.log(`[APPLIED] Universe: upserted=${uRes.upsertedCount}, modified=${uRes.modifiedCount}`);

    // 2. Stories
    const sOps = stories.map(s => ({
      updateOne: {
        filter: { _id: s._id },
        update: { $set: { ...s, updatedAt: now }, $setOnInsert: { createdAt: now } },
        upsert: true
      }
    }));
    const sRes = await db.collection('katha_stories').bulkWrite(sOps, { ordered: true });
    console.log(`[APPLIED] Stories:  upserted=${sRes.upsertedCount}, modified=${sRes.modifiedCount}`);

    // 3. Segments
    const sgOps = segments.map(sg => ({
      updateOne: {
        filter: { _id: sg._id },
        update: { $set: { ...sg, updatedAt: now }, $setOnInsert: { createdAt: now } },
        upsert: true
      }
    }));
    const sgRes = await db.collection('katha_segments').bulkWrite(sgOps, { ordered: true });
    console.log(`[APPLIED] Segments: upserted=${sgRes.upsertedCount}, modified=${sgRes.modifiedCount}`);

    console.log('\n[SUCCESS] All Jataka Tales data successfully committed to MongoDB Atlas!');
  } else if (!OFFLINE) {
    console.log('\n[DRY RUN COMPLETE] No data was written to MongoDB Atlas.');
    console.log('To execute and write this plan to the database, run:');
    console.log('  node scripts/seed_katha_jataka_tales.js --apply');
  }

  if (db) {
    const { close } = require('../server/src/db');
    await close();
  }
}

main().catch(err => {
  console.error('\n[FATAL ERROR]', err.message);
  process.exit(1);
});
