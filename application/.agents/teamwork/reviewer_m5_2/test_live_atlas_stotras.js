const { connect, getDb } = require('../../../../server/src/db');
const { getWork } = require('../../../../server/src/routes/works');

function mockRes() {
  return {
    statusCode: 200,
    status(code) { this.statusCode = code; return this; },
    json(data) { this.data = data; return this; }
  };
}

async function checkNewStotras() {
  await connect();
  const db = getDb();
  
  const worksV1Count = await db.collection('works').countDocuments();
  const worksV2Count = await db.collection('works_v2').countDocuments();
  console.log('Live Atlas works count:', worksV1Count);
  console.log('Live Atlas works_v2 count:', worksV2Count);
  
  const testSlugs = ['gayatri-stotram', 'ardhanarishvara-stotram', 'mahishasuramardini-stotram', 'kalabhairava-ashtaka-stotram'];
  
  for (const slug of testSlugs) {
    const v1 = await db.collection('works').findOne({ slug });
    const v2 = await db.collection('works_v2').findOne({ slug });
    console.log('\nSlug:', slug);
    console.log('  V1 present:', !!v1, 'Stanzas:', v1?.stanzas?.length);
    console.log('  V2 present:', !!v2, 'Stanzas:', v2?.stanzas?.length);
    
    // Test API route
    const res = mockRes();
    await getWork({ params: { slug }, query: {} }, res);
    console.log('  API call status:', res.statusCode, 'Title en:', res.data.title?.en);
    console.log('  API Stanza 0 dynamic Guj:', res.data.stanzas?.[0]?.text?.split('\n')[0]);
    console.log('  API Stanza 0 dynamic Deva:', res.data.stanzas?.[0]?.textDeva?.split('\n')[0]);
    console.log('  API Stanza 0 IAST:', res.data.stanzas?.[0]?.iast?.split('\n')[0]);
  }
  process.exit(0);
}

checkNewStotras().catch(e => { console.error(e); process.exit(1); });
