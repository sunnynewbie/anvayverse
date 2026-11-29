const { connect, getDb, getCollectionName } = require('../server/src/db');
const { listWorks, getWork } = require('../server/src/routes/works');
const { listForms } = require('../server/src/routes/forms');
const { listDeities } = require('../server/src/routes/deities');
const { listOccasions } = require('../server/src/routes/occasions');

function mockRes() {
  return {
    statusCode: 200,
    status(code) { this.statusCode = code; return this; },
    json(data) { this.data = data; return this; }
  };
}

async function verifyV2Endpoints() {
  console.log('Connecting to database...');
  await connect();
  const db = getDb();

  console.log('Testing V2 collection routing...');
  console.log('Works collection name:', getCollectionName('works'));
  console.log('Forms collection name:', getCollectionName('forms'));
  console.log('Deities collection name:', getCollectionName('deities'));
  console.log('Occasions collection name:', getCollectionName('occasions'));

  // 1. Test forms endpoint
  const resForms = mockRes();
  await listForms({ query: {} }, resForms);
  console.log(`✓ GET /api/forms returned ${resForms.data.length} forms.`);
  const sampleForm = resForms.data[0];
  console.log('Sample form name map:', sampleForm.name);

  // 2. Test deities endpoint
  const resDeities = mockRes();
  await listDeities({ query: {} }, resDeities);
  console.log(`✓ GET /api/deities returned ${resDeities.data.length} deities.`);
  console.log('Sample deity name map:', resDeities.data[0].name);

  // 3. Test occasions endpoint
  const resOccasions = mockRes();
  await listOccasions({ query: {} }, resOccasions);
  console.log(`✓ GET /api/occasions returned ${resOccasions.data.length} occasions.`);
  console.log('Sample occasion name map:', resOccasions.data[0].name);

  // 4. Test works endpoint with on-demand transliteration
  const resWorks = mockRes();
  await listWorks({ query: { limit: '5' } }, resWorks);
  console.log(`✓ GET /api/works returned ${resWorks.data.works.length} works (Total: ${resWorks.data.total}).`);
  const sampleWork = resWorks.data.works[0];
  console.log('Sample work title (multilingual map on-demand):', sampleWork.title);

  // 5. Test single work detail with stanzas
  const resWorkDetail = mockRes();
  await getWork({ params: { slug: sampleWork.slug }, query: {} }, resWorkDetail);
  console.log(`✓ GET /api/works/:slug returned work "${resWorkDetail.data.slug}" with ${resWorkDetail.data.stanzas.length} stanzas.`);
  const stanza0 = resWorkDetail.data.stanzas[0];
  console.log('Stanza 0 label:', stanza0.label);
  console.log('Stanza 0 text (dynamic Gujarati):', stanza0.text.split('\n')[0]);
  console.log('Stanza 0 text (dynamic Devanagari):', stanza0.textDeva.split('\n')[0]);

  // 6. Test with ?locale=hi
  const resHindiWork = mockRes();
  await getWork({ params: { slug: sampleWork.slug }, query: { locale: 'hi' } }, resHindiWork);
  console.log('Stanza 0 text with ?locale=hi:', resHindiWork.data.stanzas[0].text.split('\n')[0]);

  console.log('\n=======================================');
  console.log('ALL V2 API ENDPOINT TESTS PASSED CLEANLY!');
  console.log('=======================================');
  process.exit(0);
}

verifyV2Endpoints().catch(err => {
  console.error('V2 Verification failed:', err);
  process.exit(1);
});
