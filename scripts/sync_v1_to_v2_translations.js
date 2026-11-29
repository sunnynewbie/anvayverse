/**
 * Synchronizes verified multilingual translations from v1 collections
 * (deities, forms, occasions, works) to v2 collections (deities_v2, forms_v2, occasions_v2, works_v2).
 */
const mongoose = require('mongoose');
require('dotenv').config({ path: 'server/.env' });
const { connect, getDb } = require('../server/src/db');

async function syncTranslations() {
  await connect();
  const db = getDb();
  console.log('Connected to MongoDB. Beginning translation sync...');

  // 1. Sync deities -> deities_v2
  const deitiesV1 = await db.collection('deities').find({}).toArray();
  let deitiesUpdated = 0;
  for (const d of deitiesV1) {
    const key = d.id || d._id;
    const updateFields = {
      gu: d.gu,
      hi: d.hi,
      sa: d.sa,
      mr: d.mr,
      bn: d.bn,
      ta: d.ta,
      te: d.te,
      gujlish: d.gujlish || d.en,
    };
    // remove undefined
    Object.keys(updateFields).forEach(k => updateFields[k] === undefined && delete updateFields[k]);

    const res = await db.collection('deities_v2').updateOne(
      { $or: [{ id: key }, { _id: key }] },
      { $set: updateFields }
    );
    if (res.matchedCount > 0) deitiesUpdated++;
  }
  console.log(`[DEITIES] Updated ${deitiesUpdated}/${deitiesV1.length} documents in deities_v2`);

  // 2. Sync forms -> forms_v2
  const formsV1 = await db.collection('forms').find({}).toArray();
  let formsUpdated = 0;
  for (const f of formsV1) {
    const key = f.id || f._id;
    const updateFields = {
      gu: f.gu,
      hi: f.hi,
      sa: f.sa,
      mr: f.mr,
      bn: f.bn,
      ta: f.ta,
      te: f.te,
      gujlish: f.gujlish || f.en,
    };
    Object.keys(updateFields).forEach(k => updateFields[k] === undefined && delete updateFields[k]);

    const res = await db.collection('forms_v2').updateOne(
      { $or: [{ id: key }, { _id: key }] },
      { $set: updateFields }
    );
    if (res.matchedCount > 0) formsUpdated++;
  }
  console.log(`[FORMS] Updated ${formsUpdated}/${formsV1.length} documents in forms_v2`);

  // 3. Sync occasions -> occasions_v2
  const occasionsV1 = await db.collection('occasions').find({}).toArray();
  let occasionsUpdated = 0;
  for (const o of occasionsV1) {
    const key = o.id || o._id;
    const updateFields = {
      gu: o.gu,
      hi: o.hi,
      sa: o.sa,
      mr: o.mr,
      bn: o.bn,
      ta: o.ta,
      te: o.te,
      gujlish: o.gujlish || o.en,
      group: o.group,
      group_gu: o.group_gu,
    };
    Object.keys(updateFields).forEach(k => updateFields[k] === undefined && delete updateFields[k]);

    const res = await db.collection('occasions_v2').updateOne(
      { $or: [{ id: key }, { _id: key }] },
      { $set: updateFields }
    );
    if (res.matchedCount > 0) occasionsUpdated++;
  }
  console.log(`[OCCASIONS] Updated ${occasionsUpdated}/${occasionsV1.length} documents in occasions_v2`);

  // 4. Sync works -> works_v2
  const worksV1 = await db.collection('works').find({}).toArray();
  let worksUpdated = 0;
  for (const w of worksV1) {
    const key = w.slug || w.id || w._id;
    const updateFields = {};
    if (w.title) updateFields.title = w.title;
    if (w.stanzas) updateFields.stanzas = w.stanzas;
    if (w.deity) updateFields.deity = w.deity;
    if (w.form) updateFields.form = w.form;

    const res = await db.collection('works_v2').updateOne(
      { $or: [{ slug: key }, { id: key }, { _id: key }] },
      { $set: updateFields }
    );
    if (res.matchedCount > 0) worksUpdated++;
  }
  console.log(`[WORKS] Updated ${worksUpdated}/${worksV1.length} documents in works_v2`);

  await mongoose.disconnect();
  console.log('Sync complete.');
}

syncTranslations().catch(err => {
  console.error('Sync failed:', err);
  process.exit(1);
});
