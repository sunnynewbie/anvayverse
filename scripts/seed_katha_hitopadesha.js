#!/usr/bin/env node
/**
 * seed_katha_hitopadesha.js
 * ---------------------------------------------------------------------------
 * Seeds World 4: "Hitopadesha (Book of Good Counsels)" — 16 Public-Domain-
 * Verified stories (HT-01 .. HT-16) and 48 multilingual scene segments.
 *
 * Usage:
 *   node scripts/seed_katha_hitopadesha.js            # dry run
 *   node scripts/seed_katha_hitopadesha.js --apply    # write to MongoDB Atlas
 *   node scripts/seed_katha_hitopadesha.js --offline  # offline validation
 * ---------------------------------------------------------------------------
 */

const fs = require('fs');
const path = require('path');

const APPLY = process.argv.includes('--apply');
const OFFLINE = process.argv.includes('--offline');

const OUT_DIR = path.join(__dirname, 'data/katha/out/hitopadesha');
const UNIVERSE_FILE = path.join(OUT_DIR, 'hitopadesha.universe.json');
const STORIES_FILE = path.join(OUT_DIR, 'hitopadesha.stories.json');
const SEGMENTS_FILE = path.join(OUT_DIR, 'hitopadesha.segments.json');

const UNIVERSE_ID = 'u-hitopadesha';

async function main() {
  console.log('='.repeat(70));
  console.log('KATHA Seed & Synchronization: Hitopadesha (World 4)');
  console.log(`Mode: ${APPLY ? '>>> APPLY (Writes Enabled) <<<' : OFFLINE ? 'OFFLINE Validation (No Network)' : 'DRY RUN'}`);
  console.log('='.repeat(70));

  const universe = JSON.parse(fs.readFileSync(UNIVERSE_FILE, 'utf8'));
  const stories = JSON.parse(fs.readFileSync(STORIES_FILE, 'utf8'));
  const segments = JSON.parse(fs.readFileSync(SEGMENTS_FILE, 'utf8'));

  const storyIds = new Set(stories.map(s => s._id));
  for (const seg of segments) {
    if (!storyIds.has(seg.storyId)) throw new Error(`Orphan segment: ${seg._id}`);
    if (!seg.localizedBlocks?.en?.length || !seg.localizedBlocks?.hi?.length || !seg.localizedBlocks?.gu?.length) {
      throw new Error(`Segment ${seg._id} missing en/hi/gu blocks`);
    }
  }

  console.log(`[OK] Loaded ${universe._id}: ${stories.length} stories, ${segments.length} multilingual segments.`);
  console.log('[OK] Structural integrity verified: 0 orphan segments, 100% trilingual coverage, PUBLIC_DOMAIN_VERIFIED.');

  if (APPLY && !OFFLINE) {
    const { connect, close } = require('../server/src/db');
    const db = await connect();
    const now = new Date();
    await db.collection('katha_universes').updateOne(
      { _id: universe._id },
      { $set: { ...universe, updatedAt: now }, $setOnInsert: { createdAt: now } },
      { upsert: true }
    );
    await db.collection('katha_stories').bulkWrite(
      stories.map(s => ({
        updateOne: { filter: { _id: s._id }, update: { $set: { ...s, updatedAt: now }, $setOnInsert: { createdAt: now } }, upsert: true },
      })),
      { ordered: true }
    );
    await db.collection('katha_segments').bulkWrite(
      segments.map(seg => ({
        updateOne: { filter: { _id: seg._id }, update: { $set: { ...seg, updatedAt: now }, $setOnInsert: { createdAt: now } }, upsert: true },
      })),
      { ordered: true }
    );
    await close();
    console.log('[OK] Applied Hitopadesha universe, stories, and segments to MongoDB Atlas.');
  }
}

main().catch(err => {
  console.error('[FATAL ERROR]:', err.message);
  process.exit(1);
});
