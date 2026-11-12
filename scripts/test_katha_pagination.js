process.env.NODE_ENV = 'test';
process.env.DISABLE_AUTH = 'true';

const http = require('http');
const path = require('path');
const app = require('../server/src/server');
const { connect, close } = require('../server/src/db');

function simulate(method, url) {
  return new Promise((resolve) => {
    const socket = {
      remoteAddress: '127.0.0.1',
      encrypted: false,
      readable: true,
      writable: true,
      destroy: () => {},
      on: () => {},
    };
    const req = new http.IncomingMessage(socket);
    req.socket = socket;
    req.connection = socket;
    req.method = method;
    req.url = url;
    req.headers = { host: 'localhost:6500', 'x-shield-bypass': 'dev-mode' };

    const res = new http.ServerResponse(req);
    let chunks = [];
    res.write = (chunk) => { if (chunk) chunks.push(Buffer.from(chunk)); return true; };
    res.end = (chunk) => {
      if (chunk) chunks.push(Buffer.from(chunk));
      const body = Buffer.concat(chunks).toString('utf-8');
      try {
        resolve({ status: res.statusCode, data: JSON.parse(body) });
      } catch {
        resolve({ status: res.statusCode, raw: body });
      }
    };

    app(req, res);
  });
}

async function run() {
  await connect();

  console.log('\n--- 1. Universes: Default (no pagination params) ---');
  let r = await simulate('GET', '/api/katha/universes?status=all');
  console.log('Status:', r.status, '| Is array:', Array.isArray(r.data), '| Count:', r.data.length);

  console.log('\n--- 2. Universes: Paginated (page=1&limit=1) ---');
  r = await simulate('GET', '/api/katha/universes?status=all&page=1&limit=1');
  console.log('Status:', r.status, '| Response keys:', Object.keys(r.data));
  console.log('Pagination meta:', { total: r.data.total, page: r.data.page, limit: r.data.limit, totalPages: r.data.totalPages });
  console.log('Items returned:', r.data.universes.length, 'Title:', r.data.universes[0]?.titleEn);

  console.log('\n--- 3. Stories: Default (no pagination params, universe=u-vikram-betaal, status=all) ---');
  r = await simulate('GET', '/api/katha/stories?universeId=u-vikram-betaal&status=all');
  console.log('Status:', r.status, '| Is array:', Array.isArray(r.data), '| Count:', r.data.length);

  console.log('\n--- 4. Stories: Paginated (page=1&limit=10, universe=u-vikram-betaal, status=all) ---');
  r = await simulate('GET', '/api/katha/stories?universeId=u-vikram-betaal&status=all&page=1&limit=10');
  console.log('Status:', r.status, '| Response keys:', Object.keys(r.data));
  console.log('Pagination meta:', { total: r.data.total, page: r.data.page, limit: r.data.limit, totalPages: r.data.totalPages });
  console.log('Page 1 items count:', r.data.stories.length, 'First item:', r.data.stories[0]?.titleEn);

  console.log('\n--- 5. Stories: Paginated Page 2 (page=2&limit=10, universe=u-vikram-betaal, status=all) ---');
  r = await simulate('GET', '/api/katha/stories?universeId=u-vikram-betaal&status=all&page=2&limit=10');
  console.log('Page 2 items count:', r.data.stories.length, 'First item on page 2:', r.data.stories[0]?.titleEn);

  console.log('\n--- 6. Stories: Paginated Page 3 (page=3&limit=10, universe=u-vikram-betaal, status=all) ---');
  r = await simulate('GET', '/api/katha/stories?universeId=u-vikram-betaal&status=all&page=3&limit=10');
  console.log('Page 3 items count:', r.data.stories.length, 'First item on page 3:', r.data.stories[0]?.titleEn);

  await close();
  process.exit(0);
}

run().catch(e => { console.error('Test error:', e); process.exit(1); });
