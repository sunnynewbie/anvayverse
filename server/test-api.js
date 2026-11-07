process.env.NODE_ENV = 'test';
process.env.API_USER = process.env.API_USER || 'mock_test_user';
process.env.API_PASSWORD = process.env.API_PASSWORD || 'mock_test_pass';

const assert = require('assert');
const path = require('path');

// Mock in-memory database to test all route handlers comprehensively
class MockCollection {
  constructor(name) {
    this.name = name;
    this.items = [];
  }

  find(filter = {}) {
    let result = [...this.items];
    if (Object.keys(filter).length > 0) {
      result = result.filter(item => {
        for (const [k, v] of Object.entries(filter)) {
          if (v && typeof v === 'object' && v.$in) {
            const itemVal = item[k];
            if (Array.isArray(itemVal)) {
              if (!itemVal.some(val => v.$in.includes(val))) return false;
            } else if (!v.$in.includes(itemVal)) {
              return false;
            }
          } else if (v instanceof RegExp) {
            if (!v.test(item[k])) return false;
          } else if (item[k] !== v) {
            return false;
          }
        }
        return true;
      });
    }

    return {
      sort: (s) => ({
        skip: (sk) => ({
          limit: (l) => ({
            toArray: async () => result.slice(sk, sk + l),
          }),
          toArray: async () => result.slice(sk),
        }),
        limit: (l) => ({
          toArray: async () => result.slice(0, l),
        }),
        toArray: async () => result,
      }),
      toArray: async () => result,
    };
  }

  async findOne(query) {
    for (const item of this.items) {
      let match = true;
      for (const [k, v] of Object.entries(query)) {
        if (item[k] !== v) match = false;
      }
      if (match) return JSON.parse(JSON.stringify(item));
    }
    return null;
  }

  async countDocuments(filter = {}) {
    return this.items.length;
  }

  async insertOne(doc) {
    this.items.push(JSON.parse(JSON.stringify(doc)));
    return { insertedId: doc._id || 'mock-id' };
  }

  async updateOne(query, update) {
    const idx = this.items.findIndex(item => {
      for (const [k, v] of Object.entries(query)) {
        if (item[k] !== v) return false;
      }
      return true;
    });
    if (idx !== -1) {
      if (update.$set) {
        Object.assign(this.items[idx], update.$set);
      }
      return { matchedCount: 1, modifiedCount: 1 };
    }
    return { matchedCount: 0, modifiedCount: 0 };
  }

  async deleteOne(query) {
    const idx = this.items.findIndex(item => {
      for (const [k, v] of Object.entries(query)) {
        if (item[k] !== v) return false;
      }
      return true;
    });
    if (idx !== -1) {
      this.items.splice(idx, 1);
      return { deletedCount: 1 };
    }
    return { deletedCount: 0 };
  }
}

class MockDb {
  constructor() {
    this.collections = {};
  }
  collection(name) {
    if (!this.collections[name]) {
      this.collections[name] = new MockCollection(name);
    }
    return this.collections[name];
  }
}

const mockDb = new MockDb();
const dbModule = require('./src/db');
dbModule.getDb = () => mockDb;

function mockRes() {
  const res = {
    statusCode: 200,
    headers: {},
    body: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(data) {
      this.body = data;
      return this;
    },
  };
  return res;
}

async function runTests() {
  console.log('--- Starting Bhakti Vani API Test Suite ---');

  const works = require('./src/routes/works');
  const deities = require('./src/routes/deities');
  const forms = require('./src/routes/forms');
  const occasions = require('./src/routes/occasions');
  const rights = require('./src/routes/rights');
  const candidateWorks = require('./src/routes/candidate_works');
  const rawSources = require('./src/routes/raw_sources');
  const versions = require('./src/routes/versions');
  const { authenticate } = require('./src/middleware/auth');

  // 1. Works CRUD
  console.log('\n[1/8] Testing Works CRUD...');
  // Create
  let res = mockRes();
  await works.createWork({
    body: {
      slug: 'test-aarti',
      title: { gu: 'ટેસ્ટ આરતી', gujlish: 'Test Aarti' },
      deityId: 'D01',
      formId: 'aarti',
      language: 'gu',
      script: 'gu',
      stanzas: [{ order: 1, text: 'જય ગણેશ', isRefrain: false }]
    }
  }, res);
  assert.strictEqual(res.statusCode, 201, 'Create work should return 201');
  assert.strictEqual(res.body.slug, 'test-aarti');
  assert.strictEqual(res.body.version, 1);

  // Duplicate create conflict
  res = mockRes();
  await works.createWork({
    body: {
      slug: 'test-aarti',
      title: { gu: 'ટેસ્ટ', gujlish: 'Test' },
      deityId: 'D01',
      formId: 'aarti',
    }
  }, res);
  assert.strictEqual(res.statusCode, 409, 'Duplicate work slug should return 409 Conflict');

  // Get
  res = mockRes();
  await works.getWork({ params: { slug: 'test-aarti' } }, res);
  assert.strictEqual(res.statusCode, 200);
  assert.strictEqual(res.body.title.gujlish, 'Test Aarti');

  // Update (PUT)
  res = mockRes();
  await works.updateWork({
    params: { slug: 'test-aarti' },
    body: { authorName: 'Sant Kabir', incrementVersion: true }
  }, res);
  assert.strictEqual(res.statusCode, 200);
  assert.strictEqual(res.body.authorName, 'Sant Kabir');
  assert.strictEqual(res.body.version, 2);

  // List
  res = mockRes();
  await works.listWorks({ query: { page: 1, limit: 10 } }, res);
  assert.strictEqual(res.statusCode, 200);
  assert.strictEqual(res.body.total, 1);

  // Delete
  res = mockRes();
  await works.deleteWork({ params: { slug: 'test-aarti' }, query: {} }, res);
  assert.strictEqual(res.statusCode, 200);

  // Verify deletion
  res = mockRes();
  await works.getWork({ params: { slug: 'test-aarti' } }, res);
  assert.strictEqual(res.statusCode, 404);
  console.log('  ✓ Works CRUD passed');

  // 2. Deities CRUD
  console.log('\n[2/8] Testing Deities CRUD...');
  res = mockRes();
  await deities.createDeity({
    body: { id: 'D18', parentId: 'D02', gu: 'કાળભૈરવ', gujlish: 'Kalabhairav' }
  }, res);
  assert.strictEqual(res.statusCode, 201);
  assert.strictEqual(res.body.id, 'D18');
  assert.strictEqual(res.body.name.gujlish, 'Kalabhairav');

  res = mockRes();
  await deities.getDeity({ params: { id: 'D18' } }, res);
  assert.strictEqual(res.statusCode, 200);
  assert.strictEqual(res.body.gujlish, 'Kalabhairav');

  res = mockRes();
  await deities.updateDeity({ params: { id: 'D18' }, body: { gujlish: 'Kaal Bhairav' } }, res);
  assert.strictEqual(res.statusCode, 200);

  res = mockRes();
  await deities.listDeities({ query: {} }, res);
  assert.strictEqual(res.statusCode, 200);
  assert.strictEqual(res.body.length, 1);

  res = mockRes();
  await deities.deleteDeity({ params: { id: 'D18' } }, res);
  assert.strictEqual(res.statusCode, 200);
  console.log('  ✓ Deities CRUD passed');

  // 3. Forms CRUD
  console.log('\n[3/8] Testing Forms CRUD...');
  res = mockRes();
  await forms.createForm({
    body: { id: 'shloka', gu: 'શ્લોક', gujlish: 'Shloka' }
  }, res);
  assert.strictEqual(res.statusCode, 201);

  res = mockRes();
  await forms.getForm({ params: { id: 'shloka' } }, res);
  assert.strictEqual(res.statusCode, 200);

  res = mockRes();
  await forms.deleteForm({ params: { id: 'shloka' } }, res);
  assert.strictEqual(res.statusCode, 200);
  console.log('  ✓ Forms CRUD passed');

  // 4. Occasions CRUD
  console.log('\n[4/8] Testing Occasions CRUD...');
  res = mockRes();
  await occasions.createOccasion({
    body: { id: 'tahevar-holi', group: 'Tahevar', group_gu: 'તહેવાર', gu: 'હોળી', gujlish: 'Holi' }
  }, res);
  assert.strictEqual(res.statusCode, 201);

  res = mockRes();
  await occasions.getOccasion({ params: { id: 'tahevar-holi' } }, res);
  assert.strictEqual(res.statusCode, 200);

  res = mockRes();
  await occasions.deleteOccasion({ params: { id: 'tahevar-holi' } }, res);
  assert.strictEqual(res.statusCode, 200);
  console.log('  ✓ Occasions CRUD passed');

  // 5. Rights Register CRUD
  console.log('\n[5/8] Testing Rights Register CRUD...');
  res = mockRes();
  await rights.createRights({
    body: { workSlug: 'shiv-tandav', licence: 'public_domain', authorName: 'Ravana' }
  }, res);
  assert.strictEqual(res.statusCode, 201);

  res = mockRes();
  await rights.getRights({ params: { slug: 'shiv-tandav' } }, res);
  assert.strictEqual(res.statusCode, 200);
  assert.strictEqual(res.body.authorName, 'Ravana');

  res = mockRes();
  await rights.deleteRights({ params: { slug: 'shiv-tandav' } }, res);
  assert.strictEqual(res.statusCode, 200);
  console.log('  ✓ Rights Register CRUD passed');

  // 6. Candidate Works CRUD
  console.log('\n[6/8] Testing Candidate Works CRUD...');
  res = mockRes();
  await candidateWorks.createCandidateWork({
    body: { slug: 'cand-1', title: { gu: 'નવું કાવ્ય', gujlish: 'Navu Kavya' }, gate: 'pass' }
  }, res);
  assert.strictEqual(res.statusCode, 201);

  res = mockRes();
  await candidateWorks.getCandidateWork({ params: { slug: 'cand-1' } }, res);
  assert.strictEqual(res.statusCode, 200);

  res = mockRes();
  await candidateWorks.deleteCandidateWork({ params: { slug: 'cand-1' } }, res);
  assert.strictEqual(res.statusCode, 200);
  console.log('  ✓ Candidate Works CRUD passed');

  // 7. Raw Sources CRUD
  console.log('\n[7/8] Testing Raw Sources CRUD...');
  res = mockRes();
  await rawSources.createRawSource({
    body: { title: 'Raw Stotra Text', content: 'જટાટવી...', language: 'sa', licence: 'public_domain' }
  }, res);
  assert.strictEqual(res.statusCode, 201);

  res = mockRes();
  await rawSources.listRawSources({ query: {} }, res);
  assert.strictEqual(res.statusCode, 200);
  assert.strictEqual(res.body.total, 1);
  console.log('  ✓ Raw Sources CRUD passed');

  // 8. Content Versions CRUD & Auth Middleware
  console.log('\n[8/8] Testing Content Versions & Auth Middleware...');
  res = mockRes();
  await versions.createVersion({
    body: { version: 1, notes: 'Initial clean release with 12 Aartis' }
  }, res);
  assert.strictEqual(res.statusCode, 201);

  res = mockRes();
  await versions.getLatestVersion({}, res);
  assert.strictEqual(res.statusCode, 200);
  assert.strictEqual(res.body.version, 1);

  // Auth: Missing header
  res = mockRes();
  let nextCalled = false;
  authenticate({ headers: {} }, res, () => { nextCalled = true; });
  assert.strictEqual(res.statusCode, 401);
  assert.strictEqual(nextCalled, false);

  // Auth: Bad credentials
  res = mockRes();
  authenticate({ headers: { authorization: 'Basic ' + Buffer.from('bad:creds').toString('base64') } }, res, () => { nextCalled = true; });
  assert.strictEqual(res.statusCode, 401);

  // Auth: Valid credentials from environment
  res = mockRes();
  let authenticatedUser = null;
  const testUser = process.env.API_USER;
  const testPass = process.env.API_PASSWORD;
  const mockReq = { headers: { authorization: 'Basic ' + Buffer.from(`${testUser}:${testPass}`).toString('base64') } };
  authenticate(mockReq, res, () => { nextCalled = true; authenticatedUser = mockReq.user; });
  assert.strictEqual(nextCalled, true);
  assert.strictEqual(authenticatedUser.username, testUser);
  console.log('  ✓ Content Versions and Auth Middleware passed');

  console.log('\n======================================================');
  console.log('ALL API UNIT & INTEGRATION CRUD TESTS PASSED CLEANLY!');
  console.log('======================================================\n');
}

runTests().catch(err => {
  console.error('Test suite failed:', err);
  process.exit(1);
});
