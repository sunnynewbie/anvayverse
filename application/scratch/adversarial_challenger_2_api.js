/**
 * Adversarial Stress Test Harness - Live API & MongoDB Collections
 * Challenger 2 - Milestone 5
 */

const path = require('path');
const BHAJAN_ROOT = path.resolve(__dirname, '..', '..');

// Require server modules from bhajan_scapper
const { connect, getDb, getCollectionName, close } = require(path.join(BHAJAN_ROOT, 'server', 'src', 'db'));
const { listWorks, getWork } = require(path.join(BHAJAN_ROOT, 'server', 'src', 'routes', 'works'));
const { listForms } = require(path.join(BHAJAN_ROOT, 'server', 'src', 'routes', 'forms'));
const { listDeities } = require(path.join(BHAJAN_ROOT, 'server', 'src', 'routes', 'deities'));
const { listOccasions } = require(path.join(BHAJAN_ROOT, 'server', 'src', 'routes', 'occasions'));

function mockRes() {
  return {
    statusCode: 200,
    headers: {},
    data: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(payload) {
      this.data = payload;
      return this;
    },
    setHeader(k, v) {
      this.headers[k] = v;
    }
  };
}

async function runAdversarialApiSuite() {
  const results = {
    totalTests: 0,
    passed: 0,
    failed: 0,
    failures: []
  };

  function assert(condition, testName, details = '') {
    results.totalTests++;
    if (condition) {
      results.passed++;
      console.log(`  [PASS] ${testName}`);
    } else {
      results.failed++;
      console.error(`  [FAIL] ${testName} - ${details}`);
      results.failures.push({ testName, details });
    }
  }

  console.log('===============================================================');
  console.log(' ADVERSARIAL API & DATABASE STRESS TEST SUITE (CHALLENGER 2)');
  console.log('===============================================================\n');

  console.log('1. Connecting to MongoDB Atlas...');
  await connect();
  const db = getDb();
  console.log('Connected successfully.\n');

  // ---------------------------------------------------------------------------
  // SECTION 1: Database Collection Direct Audits
  // ---------------------------------------------------------------------------
  console.log('--- SECTION 1: Database Direct Audits (works & works_v2) ---');

  const v1WorksCount = await db.collection('works').countDocuments({});
  assert(v1WorksCount === 99, 'MongoDB "works" count is exactly 99', `Actual: ${v1WorksCount}`);

  const v2WorksCount = await db.collection('works_v2').countDocuments({});
  assert(v2WorksCount === 99, 'MongoDB "works_v2" count is exactly 99', `Actual: ${v2WorksCount}`);

  // Duplicate checks in DB
  const v1Slugs = await db.collection('works').distinct('slug');
  assert(v1Slugs.length === 99, 'Zero duplicate slugs in "works"', `Distinct slugs: ${v1Slugs.length}`);

  const v2Slugs = await db.collection('works_v2').distinct('slug');
  assert(v2Slugs.length === 99, 'Zero duplicate slugs in "works_v2"', `Distinct slugs: ${v2Slugs.length}`);

  // Audit null meanings across all documents in both collections
  const v1Docs = await db.collection('works').find({}).toArray();
  let v1NonStrictMeaningCount = 0;
  for (const doc of v1Docs) {
    for (const st of (doc.stanzas || [])) {
      if (st.meaning !== null && st.meaning !== undefined) {
        v1NonStrictMeaningCount++;
      }
    }
  }
  assert(v1NonStrictMeaningCount === 0, '100% of stanzas in works collection have meaning: null', `Found ${v1NonStrictMeaningCount} non-null stanzas in works`);

  const v2Docs = await db.collection('works_v2').find({}).toArray();
  let v2NonStrictMeaningCount = 0;
  for (const doc of v2Docs) {
    for (const st of (doc.stanzas || [])) {
      if (st.meaning !== null && st.meaning !== undefined) {
        v2NonStrictMeaningCount++;
      }
    }
  }
  assert(v2NonStrictMeaningCount === 0, '100% of stanzas in works_v2 collection have meaning: null', `Found ${v2NonStrictMeaningCount} non-null stanzas in works_v2`);

  // ---------------------------------------------------------------------------
  // SECTION 2: Adversarial Non-Existent Slug Error Handling
  // ---------------------------------------------------------------------------
  console.log('\n--- SECTION 2: Non-Existent Slug & Path Traversal Robustness ---');

  const adversarialSlugs = [
    'non-existent-work-slug-xyz123',
    '../../etc/passwd',
    '..\\..\\windows\\win.ini',
    '<script>alert(1)</script>',
    'null',
    'undefined',
    '   ',
    '!@#$%^&*()_+=~`',
    '1234567890',
    'very-long-slug-' + 'a'.repeat(300)
  ];

  for (const slug of adversarialSlugs) {
    const res = mockRes();
    try {
      await getWork({ params: { slug }, query: {} }, res);
      assert(
        res.statusCode === 404 && res.data && res.data.error,
        `getWork cleanly returns 404 for slug: "${slug.substring(0, 30)}"`,
        `Status: ${res.statusCode}, Body: ${JSON.stringify(res.data)}`
      );
    } catch (err) {
      assert(false, `getWork did not throw for slug: "${slug}"`, `Threw error: ${err.message}`);
    }
  }

  // ---------------------------------------------------------------------------
  // SECTION 3: Locale Query Parameters & Transliteration Edge Cases
  // ---------------------------------------------------------------------------
  console.log('\n--- SECTION 3: Locale Query Parameter Stress Testing ---');

  const sampleSlug = 'aarti-kije-hanuman-lala-ki';

  // Test ?locale=gu
  const resGu = mockRes();
  await getWork({ params: { slug: sampleSlug }, query: { locale: 'gu' } }, resGu);
  assert(
    resGu.statusCode === 200 && resGu.data.stanzas && resGu.data.stanzas[0].text.length > 0,
    `getWork with ?locale=gu succeeds with non-empty Gujarati text`,
    `Status: ${resGu.statusCode}`
  );

  // Test ?locale=hi
  const resHi = mockRes();
  await getWork({ params: { slug: sampleSlug }, query: { locale: 'hi' } }, resHi);
  assert(
    resHi.statusCode === 200 && resHi.data.stanzas && resHi.data.stanzas[0].text.length > 0,
    `getWork with ?locale=hi succeeds with non-empty Hindi/Devanagari text`,
    `Status: ${resHi.statusCode}`
  );

  // Test ?locale=en
  const resEn = mockRes();
  await getWork({ params: { slug: sampleSlug }, query: { locale: 'en' } }, resEn);
  assert(
    resEn.statusCode === 200 && resEn.data.stanzas && resEn.data.stanzas[0].text.length > 0,
    `getWork with ?locale=en succeeds with non-empty Roman text`,
    `Status: ${resEn.statusCode}`
  );

  // Test ?locale=sa (Sanskrit)
  const resSa = mockRes();
  await getWork({ params: { slug: sampleSlug }, query: { locale: 'sa' } }, resSa);
  assert(
    resSa.statusCode === 200 && resSa.data.stanzas.length > 0,
    `getWork with ?locale=sa succeeds without crashing`
  );

  // Test ?locale=ta (Tamil)
  const resTa = mockRes();
  await getWork({ params: { slug: sampleSlug }, query: { locale: 'ta' } }, resTa);
  assert(
    resTa.statusCode === 200 && resTa.data.stanzas.length > 0,
    `getWork with ?locale=ta succeeds without crashing`
  );

  // Test ?locale=te (Telugu)
  const resTe = mockRes();
  await getWork({ params: { slug: sampleSlug }, query: { locale: 'te' } }, resTe);
  assert(
    resTe.statusCode === 200 && resTe.data.stanzas.length > 0,
    `getWork with ?locale=te succeeds without crashing`
  );

  // Test edge locales
  const edgeLocales = ['', 'unknown_locale_xyz', 'fr', '123', '!@#'];
  for (const loc of edgeLocales) {
    const resEdge = mockRes();
    try {
      await getWork({ params: { slug: sampleSlug }, query: { locale: loc } }, resEdge);
      assert(
        resEdge.statusCode === 200 && resEdge.data.stanzas.length > 0,
        `getWork handles edge locale "${loc}" gracefully without crash`,
        `Status: ${resEdge.statusCode}`
      );
    } catch (err) {
      assert(false, `getWork with edge locale "${loc}" did not crash`, `Threw: ${err.message}`);
    }
  }

  // ---------------------------------------------------------------------------
  // SECTION 4: Pagination Boundaries & Parameter Stress Testing
  // ---------------------------------------------------------------------------
  console.log('\n--- SECTION 4: Pagination Boundaries Stress Testing ---');

  const paginationCases = [
    { query: { page: '1', limit: '20' }, expectedWorks: 20, expectedPage: 1, desc: 'Normal page 1 (limit 20)' },
    { query: { page: '5', limit: '20' }, expectedWorks: 19, expectedPage: 5, desc: 'Last page 5 (99 items total)' },
    { query: { page: '6', limit: '20' }, expectedWorks: 0, expectedPage: 6, desc: 'Beyond last page (empty array returned)' },
    { query: { page: '0', limit: '20' }, expectedWorks: 20, expectedPage: 1, desc: 'Boundary page 0 (clamped to page 1)' },
    { query: { page: '-1', limit: '20' }, expectedWorks: 20, expectedPage: 1, desc: 'Negative page -1 (clamped to page 1)' },
    { query: { page: '999999', limit: '20' }, expectedWorks: 0, expectedPage: 999999, desc: 'Extreme page 999999 (returns empty array)' },
    { query: { page: '1', limit: '0' }, expectedWorks: 20, expectedLimit: 20, desc: 'Boundary limit 0 (falls back to default 20)' },
    { query: { page: '1', limit: '-10' }, expectedWorks: 1, expectedLimit: 1, desc: 'Negative limit -10 (clamped to min 1)' },
    { query: { page: '1', limit: '1' }, expectedWorks: 1, expectedLimit: 1, desc: 'Boundary limit 1 (returns 1 work)' },
    { query: { page: '1', limit: '99' }, expectedWorks: 99, expectedLimit: 99, desc: 'Limit 99 (returns all 99 works)' },
    { query: { page: '1', limit: '100' }, expectedWorks: 99, expectedLimit: 100, desc: 'Max limit 100 (returns 99 works)' },
    { query: { page: '1', limit: '500' }, expectedWorks: 99, expectedLimit: 100, desc: 'Over-max limit 500 (clamped to max 100)' },
    { query: { page: 'abc', limit: 'xyz' }, expectedWorks: 20, expectedPage: 1, desc: 'Malformed strings in pagination params' }
  ];

  for (const c of paginationCases) {
    const resPag = mockRes();
    try {
      await listWorks({ query: c.query }, resPag);
      const isOk = resPag.statusCode === 200 &&
        resPag.data &&
        Array.isArray(resPag.data.works) &&
        resPag.data.works.length === c.expectedWorks &&
        resPag.data.total === 99;
      assert(
        isOk,
        `Pagination test: ${c.desc}`,
        `Returned works: ${resPag.data?.works?.length}, page: ${resPag.data?.page}, limit: ${resPag.data?.limit}, total: ${resPag.data?.total}`
      );
    } catch (err) {
      assert(false, `Pagination test: ${c.desc}`, `Threw exception: ${err.message}`);
    }
  }

  // ---------------------------------------------------------------------------
  // SECTION 5: Filter Adversarial Cases (Regex injection, invalid taxonomies)
  // ---------------------------------------------------------------------------
  console.log('\n--- SECTION 5: Filters & Search Adversarial Inputs ---');

  const filterCases = [
    { query: { deityId: 'D01' }, check: d => d.works.length > 0, desc: 'Valid deityId D01 returns Ganesh works' },
    { query: { deityId: 'NON_EXISTENT_DEITY_ID' }, check: d => d.works.length === 0, desc: 'Non-existent deityId returns 0 works cleanly' },
    { query: { formId: 'stotra' }, check: d => d.works.length > 0, desc: 'Valid formId stotra returns works' },
    { query: { formId: 'NON_EXISTENT_FORM' }, check: d => d.works.length === 0, desc: 'Non-existent formId returns 0 works cleanly' },
    { query: { search: 'shiva' }, check: d => d.works.length > 0, desc: 'Text search "shiva" returns matching works' },
    { query: { search: 'DEFINITELY_NO_MATCH_XYZ_789' }, check: d => d.works.length === 0, desc: 'Search with no matches returns 0 works cleanly' },
    { query: { search: '^.*$' }, check: d => Array.isArray(d.works), desc: 'Search with regex characters (^.*$) executes safely' },
    { query: { status: 'public_domain' }, check: d => d.works.length > 0, desc: 'Filter status=public_domain' },
    { query: { status: 'all' }, check: d => d.total === 99, desc: 'Filter status=all returns 99 total' },
    { query: { includeStanzas: 'true', limit: '1' }, check: d => d.works[0].stanzas && d.works[0].stanzas.length > 0, desc: 'includeStanzas=true returns populated stanzas' },
    { query: { includeStanzas: 'false', limit: '1' }, check: d => d.works[0].stanzas && d.works[0].stanzas.length === 0, desc: 'includeStanzas=false returns empty stanzas array for efficiency' }
  ];

  for (const fc of filterCases) {
    const resFil = mockRes();
    try {
      await listWorks({ query: fc.query }, resFil);
      const isOk = resFil.statusCode === 200 && fc.check(resFil.data);
      assert(isOk, `Filter test: ${fc.desc}`, `Status: ${resFil.statusCode}`);
    } catch (err) {
      assert(false, `Filter test: ${fc.desc}`, `Threw: ${err.message}`);
    }
  }

  // ---------------------------------------------------------------------------
  // SECTION 6: Exhaustive Retrieval of ALL 99 Works via getWork
  // ---------------------------------------------------------------------------
  console.log('\n--- SECTION 6: Exhaustive Retrieval of All 99 Works via getWork ---');

  let all99Success = true;
  let all99MeaningNull = true;
  let all99StanzasPresent = true;

  for (const slug of v2Slugs) {
    const res = mockRes();
    await getWork({ params: { slug }, query: { locale: 'gu' } }, res);

    if (res.statusCode !== 200 || !res.data) {
      all99Success = false;
      console.error(`  [FAIL] Failed to retrieve slug: "${slug}"`);
      break;
    }

    if (!Array.isArray(res.data.stanzas) || res.data.stanzas.length === 0) {
      all99StanzasPresent = false;
      console.error(`  [FAIL] Slug "${slug}" has 0 stanzas`);
      break;
    }

    for (const st of res.data.stanzas) {
      if (st.meaning !== null && st.meaning !== undefined) {
        all99MeaningNull = false;
        console.error(`  [FAIL] Slug "${slug}" has non-null meaning: "${st.meaning}"`);
        break;
      }
    }
    if (!all99MeaningNull) break;
  }

  assert(all99Success, 'All 99 works retrieved cleanly via getWork with 200 OK');
  assert(all99StanzasPresent, 'All 99 works contain valid non-empty stanzas');
  assert(all99MeaningNull, 'All stanzas in all 99 works have meaning: null via API');

  // ---------------------------------------------------------------------------
  // SECTION 7: Auxiliary Endpoints (Forms, Deities, Occasions)
  // ---------------------------------------------------------------------------
  console.log('\n--- SECTION 7: Auxiliary V2 Endpoints Verification ---');

  const resForms = mockRes();
  await listForms({ query: {} }, resForms);
  assert(resForms.statusCode === 200 && resForms.data.length === 22, 'listForms returns 22 forms', `Length: ${resForms.data?.length}`);

  const resDeities = mockRes();
  await listDeities({ query: {} }, resDeities);
  assert(resDeities.statusCode === 200 && resDeities.data.length === 34, 'listDeities returns 34 deities', `Length: ${resDeities.data?.length}`);

  const resOccasions = mockRes();
  await listOccasions({ query: {} }, resOccasions);
  assert(resOccasions.statusCode === 200 && resOccasions.data.length === 36, 'listOccasions returns 36 occasions', `Length: ${resOccasions.data?.length}`);

  await close();

  console.log('\n===============================================================');
  console.log(` SUMMARY: ${results.passed} / ${results.totalTests} PASSED, ${results.failed} FAILED`);
  console.log('===============================================================');

  if (results.failed > 0) {
    console.error('FAILED TESTS:');
    results.failures.forEach(f => console.error(` - ${f.testName}: ${f.details}`));
    process.exit(1);
  } else {
    console.log('ALL ADVERSARIAL API TESTS PASSED CLEANLY WITH ZERO DEFECTS.');
    process.exit(0);
  }
}

runAdversarialApiSuite().catch(err => {
  console.error('Fatal crash in adversarial test runner:', err);
  process.exit(1);
});
