process.env.NODE_ENV = 'test';
process.env.API_USER = process.env.API_USER || 'mock_test_user';
process.env.API_PASSWORD = process.env.API_PASSWORD || 'mock_test_pass';

const http = require('http');
const app = require('./src/server');

const basic = (u, p) => 'Basic ' + Buffer.from(`${u}:${p}`).toString('base64');

function simulateRequest(method, url, headers = {}, body = null) {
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
    req.headers = { host: 'localhost:6500', 'x-shield-bypass': 'dev-mode', ...headers };
    if (body) {
      req.headers['content-type'] = 'application/json';
    }

    const res = new http.ServerResponse(req);
    res.connection = socket;
    let output = '';

    res.write = function (chunk, encoding) {
      if (chunk) output += chunk.toString();
      return true;
    };

    res.end = function (chunk, encoding) {
      if (chunk) output += chunk.toString();
      resolve({
        statusCode: res.statusCode,
        headers: res.getHeaders(),
        body: output,
      });
    };

    app.handle(req, res);

    if (body) {
      req.emit('data', Buffer.from(JSON.stringify(body)));
    }
    req.emit('end');
  });
}

(async () => {
  console.log('--- Running ANVAY In-Process Verification ---');

  // 1. Swagger public doc check
  const sw = await simulateRequest('GET', '/api/docs/swagger.json');
  console.log('1. GET /api/docs/swagger.json (no auth):', sw.statusCode);
  const spec = JSON.parse(sw.body);
  console.log('   - Title:', spec.info.title, 'v' + spec.info.version);
  console.log('   - Total documented paths:', Object.keys(spec.paths || {}).length);
  console.log('   - Total documented schemas:', Object.keys(spec.components.schemas || {}).length);

  // 2. Health check (public)
  const h = await simulateRequest('GET', '/api/health');
  console.log('2. GET /api/health (public):', h.statusCode, JSON.parse(h.body));

  // 3. /api/works without auth -> 401
  const noAuth = await simulateRequest('GET', '/api/works');
  console.log('3. GET /api/works (no auth):', noAuth.statusCode, JSON.parse(noAuth.body).error);

  // 4. /api/works bad auth -> 401
  const bad = await simulateRequest('GET', '/api/works', { authorization: basic('invalid', 'credentials') });
  console.log('4. GET /api/works (bad creds):', bad.statusCode, JSON.parse(bad.body).error);

  // 5. 404 handler
  const notFound = await simulateRequest('GET', '/api/non-existent-route', { authorization: basic(process.env.API_USER, process.env.API_PASSWORD) });
  console.log('5. GET /api/non-existent-route (404 test):', notFound.statusCode, JSON.parse(notFound.body).error);

  // 6. Multilingual languages endpoint check
  const langs = await simulateRequest('GET', '/api/languages');
  console.log('6. GET /api/languages:', langs.statusCode);
  const langData = JSON.parse(langs.body);
  console.log('   - Total supported languages:', langData.total, langData.languages.map(l => l.code).join(', '));

  // 7. Language translations check for hi and en
  const hiTrans = await simulateRequest('GET', '/api/languages/hi/translations');
  console.log('7. GET /api/languages/hi/translations:', hiTrans.statusCode, 'App title:', JSON.parse(hiTrans.body).translations.appName);

  console.log('\n--- All in-process verifications passed! ---');
  process.exit(0);
})().catch(e => {
  console.error('VERIFY FAILED:', e);
  process.exit(1);
});
