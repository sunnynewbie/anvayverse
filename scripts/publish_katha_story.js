#!/usr/bin/env node
/**
 * Replaces the text of one story's scenes with reviewed drafts.
 *
 * The draft folder holds scene-1.json … scene-N.json and, for a riddle tale,
 * riddle.json and verdict.json ({ en, gu, hi }). Optional title.json and
 * introduction.json correct the story's own title and introduction. Pictures,
 * sources and IDs of the scenes stay; paragraphs and scene titles are
 * replaced, and a closing quote is dropped.
 *
 * Usage:
 *   node scripts/publish_katha_story.js <storyId> <draftDir>           # preview
 *   node scripts/publish_katha_story.js <storyId> <draftDir> --apply   # back up, then write
 */

const fs = require('fs');
const path = require('path');

const [storyId, draftDir] = process.argv.slice(2);
const APPLY = process.argv.includes('--apply');
const LANGUAGES = { en: 'En', gu: 'Gu', hi: 'Hi' };

const read = (file) => JSON.parse(fs.readFileSync(path.join(draftDir, file), 'utf8'));

function revise(story, segment, draft) {
  const set = { localizedBlocks: { ...segment.localizedBlocks } };
  for (const [code, suffix] of Object.entries(LANGUAGES)) {
    const localization = draft.localizations[code];
    const picture = (segment.localizedBlocks[code] || []).find((b) => b.type === 'illustration');
    set.localizedBlocks[code] = localization.content.blocks.map((block) => {
      if (block.type === 'illustration') {
        if (!picture) throw new Error(`${segment._id}: no ${code} picture to keep`);
        return picture;
      }
      return { id: block.id, type: block.type, text: block.text };
    });
    set[`title${suffix}`] = `${story[`title${suffix}`]} — ${localization.title}`;
  }
  return set;
}

async function main() {
  if (!storyId || !draftDir) throw new Error('Give a story ID and a draft folder.');
  const { connect } = require('../server/src/db');
  const db = await connect();

  const story = await db.collection('katha_stories').findOne({ _id: storyId });
  if (!story) throw new Error(`No story ${storyId}`);
  const segments = (await db.collection('katha_segments').find({ storyId }).toArray())
    .sort((a, b) => a.displayOrder - b.displayOrder);
  const drafts = segments.map((_, i) => read(`scene-${i + 1}.json`));
  if (fs.existsSync(path.join(draftDir, `scene-${segments.length + 1}.json`))) {
    throw new Error('The draft has more scenes than the story.');
  }

  const storySet = { contentVersion: (story.contentVersion || 1) + 1 };
  const fields = [
    ['title.json', 'title'], ['introduction.json', 'introduction'],
    ['riddle.json', 'betaalRiddle'], ['verdict.json', 'vikramVerdict'],
  ];
  for (const [file, field] of fields) {
    if (!fs.existsSync(path.join(draftDir, file))) continue;
    const text = read(file);
    for (const [code, suffix] of Object.entries(LANGUAGES)) {
      if (text[code]) storySet[field + suffix] = text[code];
    }
  }
  const changes = segments.map((segment, i) => ({
    collection: 'katha_segments',
    doc: segment,
    set: revise({ ...story, ...storySet }, segment, drafts[i]),
  }));
  changes.push({ collection: 'katha_stories', doc: story, set: storySet });

  console.log(`${story.titleEn}: ${segments.length} scenes and the story record`);
  if (!APPLY) {
    console.log('Preview only. Nothing was written. Add --apply to write.');
    return process.exit(0);
  }

  const backup = path.join(__dirname, `data/katha/publish-backup-${storyId}-${Date.now()}.json`);
  fs.mkdirSync(path.dirname(backup), { recursive: true });
  fs.writeFileSync(backup, JSON.stringify(
    changes.map(({ collection, doc, set }) => ({
      collection,
      _id: doc._id,
      old: Object.fromEntries(Object.keys(set).map((k) => [k, doc[k] ?? null])),
    })),
    null,
    2,
  ));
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
