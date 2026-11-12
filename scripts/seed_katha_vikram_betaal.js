#!/usr/bin/env node
/**
 * seed_katha_vikram_betaal.js
 * ---------------------------------------------------------------------------
 * Seeds the "Vikram & Betaal (Kathasaritsagara)" KATHA universe and its 26
 * story shells (VB-00 .. VB-25) from scripts/data/katha/katha-vikram-betaal-universe.csv
 *
 * Scope (story catalogue only):
 *   - katha_universes : 1 document  (u-vikram-betaal)
 *   - katha_stories   : 26 documents (status 'draft', totalSegments 0)
 *   - katha_segments  : NOT touched. Segment content is authored later.
 *
 * DRY RUN BY DEFAULT. Connects to MongoDB read-only, compares against current
 * state, prints the plan (insert / update / unchanged) and writes the planned
 * documents to scripts/data/katha/out/. Nothing is written to the database
 * unless --apply is passed.
 *
 * Usage (from repo root):
 *   node scripts/seed_katha_vikram_betaal.js            # dry run
 *   node scripts/seed_katha_vikram_betaal.js --apply    # write (upsert)
 *   node scripts/seed_katha_vikram_betaal.js --offline  # validate CSV only, no DB
 *
 * Env: MONGODB_URI, MONGODB_DB (loaded from .env by server/src/db.js)
 * ---------------------------------------------------------------------------
 */
const fs = require('fs');
const path = require('path');
const { createRequire } = require('module');

const serverRequire = createRequire(path.join(__dirname, '../server/package.json'));
const { parse } = serverRequire('csv-parse/sync');

const APPLY = process.argv.includes('--apply');
const OFFLINE = process.argv.includes('--offline');

const CSV_PATH = path.join(__dirname, 'data/katha/katha-vikram-betaal-universe.csv');
const OUT_DIR = path.join(__dirname, 'data/katha/out');
const IMPORT_BATCH = 'katha-vikram-betaal-universe.csv';

const UNIVERSE_ID = 'u-vikram-betaal';
const UNIVERSE_SLUG = 'vikram-betaal';
const CANONICAL_PREFIX = 'vikram-betaal.vetala-panchavimshati';
const ID_PREFIX = 'story-vikram-betaal-';

const REQUIRED_COLUMNS = [
  'universe', 'story_sequence', 'story_id',
  'major_story_title_en', 'major_story_title_hi', 'major_story_title_gu',
  'core_premise', 'betaal_riddle_question', 'vikram_verdict_summary',
  'suggested_color_palette', 'primary_source_work', 'tradition_version',
  'public_domain_reference', 'license_status', 'source_url',
];
// Intentionally ignored: recommended_segments (no segment planning at catalogue stage)

// ---------------------------------------------------------------------------
// Universe document
// ---------------------------------------------------------------------------
function buildUniverse(storiesCount, existing) {
  return {
    _id: UNIVERSE_ID,
    slug: UNIVERSE_SLUG,
    titleEn: 'Vikram & Betaal (Kathasaritsagara)',
    titleHi: 'विक्रम और बेताल (कथासरित्सागर)',
    titleGu: 'વિક્રમ અને બેતાલ (કથાસરિત્સાગર)',
    shortDescriptionEn: "King Vikramaditya, the Betaal, and twenty-five riddles of justice, duty and wisdom from Somadeva's Kathasaritsagara.",
    shortDescriptionHi: 'राजा विक्रमादित्य, बेताल और न्याय, धर्म व बुद्धि की पच्चीस पहेलियाँ — सोमदेव के कथासरित्सागर से।',
    shortDescriptionGu: 'રાજા વિક્રમાદિત્ય, બેતાલ અને ન્યાય, ધર્મ તથા બુદ્ધિની પચીસ પહેલીઓ — સોમદેવના કથાસરિત્સાગરમાંથી.',
    longDescriptionEn: "Drawn from the Vetala Panchavimshati (Book 12 of Somadeva's 11th-century Kathasaritsagara), these tales follow King Vikramaditya as he carries the Betaal from a cremation-ground banyan tree. Each night the Betaal tells a story ending in a moral riddle; if the king knows the answer he must speak, and the Betaal flies back to the tree.",
    longDescriptionHi: null,
    longDescriptionGu: null,
    coverAssetUrl: existing?.coverAssetUrl || '',
    displayOrder: existing?.displayOrder ?? 5,
    status: existing?.status || 'draft',
    storiesCount,
    primarySourceWork: 'Kathasaritsagara (Book 12: Shashankavati / Vetala Panchavimshati)',
    traditionVersion: 'Somadeva (11th Century CE, Kashmiri Sanskrit Recension)',
    importBatch: IMPORT_BATCH,
  };
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------
function slugify(s) {
  return s
    .normalize('NFKD').replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/&/g, ' and ')
    .replace(/['’]/g, '')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

function parsePalette(raw, warn) {
  const out = [];
  for (const part of raw.split(/,(?![^(]*\))/)) {
    const m = part.trim().match(/^(.+?)\s*\((#[0-9A-Fa-f]{6})\)$/);
    if (!m) { warn(`palette entry not parseable: "${part.trim()}"`); continue; }
    out.push({ name: m[1].trim(), hex: m[2].toUpperCase() });
  }
  return out;
}

function repositoryFromUrl(url) {
  try {
    const host = new URL(url).hostname;
    if (host.includes('wikisource')) return 'Wikisource';
    if (host.includes('gutenberg')) return 'Project Gutenberg';
    return host;
  } catch { return 'TO_VERIFY'; }
}

function storyType(seq, total) {
  if (seq === 0) return 'frame_prologue';
  if (seq === total - 1) return 'frame_finale';
  return 'riddle_tale';
}

// ---------------------------------------------------------------------------
// Story document (catalogue shell; no segments)
// ---------------------------------------------------------------------------
function buildStory(row, total, warn, existing) {
  const seq = Number(row.story_sequence);
  const slug = slugify(row.major_story_title_en.replace(/^(Prologue|Finale):\s*/i, ''));
  const type = storyType(seq, total);

  return {
    _id: `${ID_PREFIX}${slug}`,
    universeId: UNIVERSE_ID,
    slug,
    canonicalStoryKey: `${CANONICAL_PREFIX}.${slug}`,
    sourceStoryCode: row.story_id,            // VB-00 .. VB-25 (stable external code)
    storySequence: seq,
    storyType: type,

    titleEn: row.major_story_title_en,
    titleHi: row.major_story_title_hi,
    titleGu: row.major_story_title_gu,

    introductionEn: row.core_premise,
    introductionHi: existing?.introductionHi || '',
    introductionGu: existing?.introductionGu || '',

    // Riddle / verdict. For frame stories these hold setup / resolution text.
    betaalRiddleEn: row.betaal_riddle_question,
    betaalRiddleHi: existing?.betaalRiddleHi || '',
    betaalRiddleGu: existing?.betaalRiddleGu || '',
    vikramVerdictEn: row.vikram_verdict_summary,
    vikramVerdictHi: existing?.vikramVerdictHi || '',
    vikramVerdictGu: existing?.vikramVerdictGu || '',

    retellingNoteEn: existing?.retellingNoteEn || '',
    retellingNoteHi: existing?.retellingNoteHi || '',
    retellingNoteGu: existing?.retellingNoteGu || '',

    colorPalette: parsePalette(row.suggested_color_palette, warn),
    coverAssetUrl: existing?.coverAssetUrl || '',
    images: existing?.images || null,

    displayOrder: seq + 1,                    // 1-based, matches existing stories
    totalSegments: 0,                         // no segments yet
    status: existing?.status || 'draft',      // hidden from default /stories (published only)
    contentVersion: existing?.contentVersion || 1,
    hasAudioNarration: false,
    audioLanguages: [],

    sources: [{
      source: {
        work_title: row.primary_source_work,
        tradition_or_version: row.tradition_version,
        edition: row.public_domain_reference,
        translator: 'TO_VERIFY',
        publisher_or_repository: repositoryFromUrl(row.source_url),
        publication_year: null,
        licence_name: row.license_status,
        licence_url: null,
        public_domain_status: row.license_status,
        source_url: row.source_url,
        accessed_at: null,
        notes: '',
      },
      passage_reference: row.primary_source_work,
      relevance_note: '',
    }],
    fidelityNotes: existing?.fidelityNotes || {},
    importBatch: IMPORT_BATCH,
  };
}

// ---------------------------------------------------------------------------
// Validation
// ---------------------------------------------------------------------------
function validate(rows, stories) {
  const errors = [];
  const cols = Object.keys(rows[0] || {});
  for (const c of REQUIRED_COLUMNS) if (!cols.includes(c)) errors.push(`missing column: ${c}`);

  rows.forEach((r, i) => {
    for (const c of REQUIRED_COLUMNS) if (!String(r[c] || '').trim()) errors.push(`row ${i + 2}: empty ${c}`);
    if (r.universe !== 'Vikram & Betaal') errors.push(`row ${i + 2}: unexpected universe "${r.universe}"`);
    if (Number(r.story_sequence) !== i) errors.push(`row ${i + 2}: story_sequence ${r.story_sequence} not contiguous (expected ${i})`);
    if (r.story_id !== `VB-${String(i).padStart(2, '0')}`) errors.push(`row ${i + 2}: story_id ${r.story_id} does not match sequence`);
  });

  for (const key of ['_id', 'slug', 'canonicalStoryKey', 'sourceStoryCode']) {
    const seen = new Map();
    for (const s of stories) {
      if (seen.has(s[key])) errors.push(`duplicate ${key}: ${s[key]}`);
      seen.set(s[key], true);
    }
  }
  return errors;
}

// ---------------------------------------------------------------------------
// Diff
// ---------------------------------------------------------------------------
const VOLATILE = new Set(['createdAt', 'updatedAt']);
function diffFields(oldDoc, newDoc) {
  const changed = [];
  for (const k of Object.keys(newDoc)) {
    if (VOLATILE.has(k)) continue;
    if (JSON.stringify(oldDoc[k] ?? null) !== JSON.stringify(newDoc[k] ?? null)) changed.push(k);
  }
  return changed;
}

// ---------------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------------
async function main() {
  console.log(`\nKATHA seed: Vikram & Betaal  |  mode: ${APPLY ? 'APPLY (writes enabled)' : OFFLINE ? 'OFFLINE validation' : 'DRY RUN (read-only)'}\n`);

  const rows = parse(fs.readFileSync(CSV_PATH, 'utf8'), { columns: true, skip_empty_lines: true, trim: true, bom: true });
  const warnings = [];

  let db = null;
  let existingUniverse = null;
  const existingStoriesById = new Map();
  const conflicts = [];

  // Build once without DB state to know target keys
  let stories = rows.map(r => buildStory(r, rows.length, m => warnings.push(`${r.story_id}: ${m}`), null));

  // Data-quality hints (non-blocking)
  rows.forEach(r => {
    const en = r.major_story_title_en.toLowerCase();
    if (en.includes('madanamala') && !r.major_story_title_gu.includes('મદનમાલા')) {
      warnings.push(`${r.story_id}: EN title says "Madanamala" but GU title names "મદનસુંદરી"; HI title has no name. Verify before publishing.`);
    }
  });

  const errors = validate(rows, stories);
  if (errors.length) {
    console.error('VALIDATION FAILED:\n  - ' + errors.join('\n  - '));
    process.exit(1);
  }
  console.log(`CSV OK: ${rows.length} rows, ${REQUIRED_COLUMNS.length} required columns, ids/slugs/keys unique.`);

  if (!OFFLINE) {
    const { connect, close } = require('../server/src/db');
    db = await connect();
    try {
      existingUniverse = await db.collection('katha_universes').findOne({ $or: [{ _id: UNIVERSE_ID }, { slug: UNIVERSE_SLUG }] });
      if (existingUniverse && existingUniverse._id !== UNIVERSE_ID) {
        conflicts.push(`universe slug '${UNIVERSE_SLUG}' already used by _id '${existingUniverse._id}'`);
      }

      const found = await db.collection('katha_stories').find({
        $or: [
          { _id: { $in: stories.map(s => s._id) } },
          { slug: { $in: stories.map(s => s.slug) } },
          { canonicalStoryKey: { $in: stories.map(s => s.canonicalStoryKey) } },
        ],
      }).toArray();
      for (const f of found) {
        if (f.universeId !== UNIVERSE_ID) {
          conflicts.push(`story '${f._id}' (universe ${f.universeId}) collides on _id/slug/canonicalStoryKey`);
        } else {
          existingStoriesById.set(f._id, f);
        }
      }

      const stray = await db.collection('katha_stories').find({ universeId: UNIVERSE_ID, _id: { $nin: stories.map(s => s._id) } }, { projection: { _id: 1 } }).toArray();
      stray.forEach(s => warnings.push(`existing story '${s._id}' in ${UNIVERSE_ID} is not in CSV (left untouched)`));

      const segCount = await db.collection('katha_segments').countDocuments({ storyId: { $in: stories.map(s => s._id) } });
      if (segCount) warnings.push(`${segCount} katha_segments already reference these stories (left untouched)`);
    } catch (e) {
      await close();
      throw e;
    }

    // Rebuild with existing state so editorial fields (translations, covers, status) are preserved
    stories = rows.map(r => buildStory(r, rows.length, () => {}, existingStoriesById.get(`${ID_PREFIX}${slugify(r.major_story_title_en.replace(/^(Prologue|Finale):\s*/i, ''))}`)));
  }

  const universe = buildUniverse(stories.length, existingUniverse);

  // Plan
  const plan = { universe: null, stories: [] };
  if (!existingUniverse) plan.universe = { op: 'insert', _id: universe._id };
  else {
    const ch = diffFields(existingUniverse, universe);
    plan.universe = { op: ch.length ? 'update' : 'unchanged', _id: universe._id, changed: ch };
  }
  for (const s of stories) {
    const ex = existingStoriesById.get(s._id);
    if (!ex) plan.stories.push({ op: 'insert', _id: s._id, code: s.sourceStoryCode });
    else {
      const ch = diffFields(ex, s);
      plan.stories.push({ op: ch.length ? 'update' : 'unchanged', _id: s._id, code: s.sourceStoryCode, changed: ch });
    }
  }

  // Report
  console.log('\n--- katha_universes ---');
  console.log(`  ${plan.universe.op.toUpperCase().padEnd(9)} ${universe._id}  "${universe.titleEn}"  status=${universe.status} displayOrder=${universe.displayOrder} storiesCount=${universe.storiesCount}`);
  console.log('\n--- katha_stories ---');
  for (const p of plan.stories) {
    const s = stories.find(x => x._id === p._id);
    console.log(`  ${p.op.toUpperCase().padEnd(9)} ${p.code}  #${String(s.displayOrder).padStart(2)}  ${s.storyType.padEnd(14)} ${p._id}${p.changed?.length ? '  [' + p.changed.join(', ') + ']' : ''}`);
  }
  const count = op => plan.stories.filter(p => p.op === op).length;
  console.log(`\n  stories: insert=${count('insert')} update=${count('update')} unchanged=${count('unchanged')}`);
  console.log('  katha_segments: no changes (out of scope)');

  if (conflicts.length) console.log('\nCONFLICTS (blocking):\n  - ' + conflicts.join('\n  - '));
  if (warnings.length) console.log('\nWARNINGS:\n  - ' + warnings.join('\n  - '));

  fs.mkdirSync(OUT_DIR, { recursive: true });
  fs.writeFileSync(path.join(OUT_DIR, 'vikram-betaal.universe.json'), JSON.stringify(universe, null, 2));
  fs.writeFileSync(path.join(OUT_DIR, 'vikram-betaal.stories.json'), JSON.stringify(stories, null, 2));
  fs.writeFileSync(path.join(OUT_DIR, 'vikram-betaal.plan.json'), JSON.stringify({ mode: APPLY ? 'apply' : OFFLINE ? 'offline' : 'dry-run', plan, conflicts, warnings }, null, 2));
  console.log(`\nPlanned documents written to ${path.relative(process.cwd(), OUT_DIR)}`);

  if (conflicts.length) {
    console.error('\nAborting: resolve conflicts first.');
    process.exitCode = 1;
  } else if (APPLY && db) {
    const now = new Date();
    const uOps = [{
      updateOne: {
        filter: { _id: universe._id },
        update: { $set: { ...universe, updatedAt: now }, $setOnInsert: { createdAt: now } },
        upsert: true,
      },
    }];
    const sOps = stories
      .filter(s => plan.stories.find(p => p._id === s._id).op !== 'unchanged')
      .map(s => ({
        updateOne: {
          filter: { _id: s._id },
          update: { $set: { ...s, updatedAt: now }, $setOnInsert: { createdAt: now } },
          upsert: true,
        },
      }));
    const ur = plan.universe.op !== 'unchanged' ? await db.collection('katha_universes').bulkWrite(uOps) : null;
    const sr = sOps.length ? await db.collection('katha_stories').bulkWrite(sOps, { ordered: true }) : null;
    console.log(`\nAPPLIED. universe: upserted=${ur?.upsertedCount || 0} modified=${ur?.modifiedCount || 0} | stories: upserted=${sr?.upsertedCount || 0} modified=${sr?.modifiedCount || 0}`);
  } else if (!OFFLINE) {
    console.log('\nDRY RUN complete. No database writes performed. Re-run with --apply to write.');
  }

  if (db) await require('../server/src/db').close();
}

main().catch(err => {
  console.error('FAILED:', err.message);
  process.exit(1);
});
