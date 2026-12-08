const assert = require('assert');
const http = require('http');

// Set this before requiring the server so it (via dotenv, which never overrides an
// already-set var) picks up this exact test secret instead of whatever is in .env.
process.env.API_SHIELD_SECRET = process.env.API_SHIELD_SECRET || 'test_integration_secret_do_not_use_in_prod';

const app = require('./src/server');
const { ApiShield } = require('../packages/api_shield_node');

const shield = new ApiShield({
  secret: process.env.API_SHIELD_SECRET,
});

function makeRequest(server, options, body = null) {
  return new Promise((resolve, reject) => {
    const port = server.address().port;
    const req = http.request({
      hostname: '127.0.0.1',
      port,
      path: options.path,
      method: options.method || 'GET',
      headers: options.headers || {},
    }, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        try {
          const json = JSON.parse(data);
          resolve({ status: res.statusCode, headers: res.headers, body: json });
        } catch {
          resolve({ status: res.statusCode, headers: res.headers, body: data });
        }
      });
    });
    req.on('error', reject);
    if (body) req.write(typeof body === 'string' ? body : JSON.stringify(body));
    req.end();
  });
}

async function runTests() {
  console.log('--- Starting ApiShield End-to-End Integration Verification ---');

  const server = http.createServer(app);
  await new Promise(r => server.listen(0, '127.0.0.1', r));

  try {
    // 1. Health check (unshielded, public)
    const healthRes = await makeRequest(server, { path: '/api/health' });
    assert.strictEqual(healthRes.status, 200, 'Health endpoint must be 200');
    assert.strictEqual(healthRes.body.ok, true);
    assert.strictEqual(healthRes.body.service, 'anvay-api');
    assert.strictEqual(healthRes.body.shield, undefined, 'Health should not be encrypted');
    console.log('✓ Scenario 1: /api/health returned raw JSON unshielded');

    // 2. Shield Handshake (unshielded, public)
    const handshakeRes = await makeRequest(server, { path: '/api/shield/handshake' });
    assert.strictEqual(handshakeRes.status, 200);
    assert.strictEqual(handshakeRes.body.service, 'api-shield');
    assert.strictEqual(handshakeRes.body.algorithm, 'AES-256-GCM');
    console.log('✓ Scenario 2: /api/shield/handshake diagnostic parameters verified');

    // 3. Request without shield headers -> 403 Forbidden
    const unshieldedWorks = await makeRequest(server, {
      path: '/api/works',
      headers: {
        'Authorization': 'Basic ' + Buffer.from('admin:secret123').toString('base64'),
      },
    });
    assert.strictEqual(unshieldedWorks.status, 403, 'Missing shield headers must return 403');
    assert.match(unshieldedWorks.body.error, /Missing request security headers/);
    console.log('✓ Scenario 3: Scraping / direct curl without shield headers blocked with 403');

    // 4. Request with tampered / invalid signature -> 403 Forbidden
    const now = Math.floor(Date.now() / 1000);
    const tamperedRes = await makeRequest(server, {
      path: '/api/works',
      headers: {
        'Authorization': 'Basic ' + Buffer.from('admin:secret123').toString('base64'),
        'x-shield-signature': '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff',
        'x-shield-timestamp': String(now),
        'x-shield-nonce': 'fake-nonce-12345',
      },
    });
    assert.strictEqual(tamperedRes.status, 403, 'Tampered signature must return 403');
    assert.match(tamperedRes.body.error, /Invalid request signature/);
    console.log('✓ Scenario 4: Request with forged HMAC signature blocked with 403');

    // 5. Request with expired timestamp (> 60s skew) -> 403 Forbidden
    const oldTimestamp = now - 120;
    const oldNonce = 'old-nonce-' + Date.now();
    const expiredSig = shield.computeSignature('GET', '/api/works', oldTimestamp, oldNonce);
    const expiredRes = await makeRequest(server, {
      path: '/api/works',
      headers: {
        'Authorization': 'Basic ' + Buffer.from('admin:secret123').toString('base64'),
        'x-shield-signature': expiredSig,
        'x-shield-timestamp': String(oldTimestamp),
        'x-shield-nonce': oldNonce,
      },
    });
    assert.strictEqual(expiredRes.status, 403, 'Expired timestamp must return 403');
    assert.match(expiredRes.body.error, /skew exceeded/);
    console.log('✓ Scenario 5: Replayed request with expired timestamp window blocked with 403');

    // 6. Valid request to /api/languages (public localization metadata)
    const validNonce = 'nonce-' + Math.random().toString(36).substring(2, 10);
    const validSig = shield.computeSignature('GET', '/api/languages', now, validNonce);
    const langRes = await makeRequest(server, {
      path: '/api/languages',
      headers: {
        'x-shield-signature': validSig,
        'x-shield-timestamp': String(now),
        'x-shield-nonce': validNonce,
      },
    });
    assert.strictEqual(langRes.status, 200, 'Valid shielded request should succeed');
    assert.strictEqual(langRes.body.shield, true, 'Response body must be shielded envelope');
    assert.ok(langRes.body.iv, 'Envelope must contain IV');
    assert.ok(langRes.body.data, 'Envelope must contain ciphertext data');
    console.log('✓ Scenario 6: Response payload on the wire is AES-256-GCM ciphertext');

    // 7. Decrypting the response with ApiShield
    const decryptedLang = shield.decrypt(langRes.body);
    assert.ok(Array.isArray(decryptedLang.languages), 'Decrypted body must contain languages array');
    assert.strictEqual(decryptedLang.languages.length, 8, 'Must return all 8 languages');
    console.log('✓ Scenario 7: Response transparently decrypted into valid application JSON');

    // 8. Replay attack: resending the EXACT same nonce and signature -> 403 Forbidden
    const replayRes = await makeRequest(server, {
      path: '/api/languages',
      headers: {
        'x-shield-signature': validSig,
        'x-shield-timestamp': String(now),
        'x-shield-nonce': validNonce,
      },
    });
    assert.strictEqual(replayRes.status, 403, 'Replayed nonce must be rejected with 403');
    assert.match(replayRes.body.error, /Nonce has already been consumed/);
    console.log('✓ Scenario 8: Anti-replay guard stopped duplicate nonce request with 403');

    // 9. Dev mode bypass header verification
    const devBypassRes = await makeRequest(server, {
      path: '/api/languages',
      headers: {
        'x-shield-bypass': 'dev-mode',
      },
    });
    assert.strictEqual(devBypassRes.status, 200, 'Dev bypass header must be accepted in non-prod');
    console.log('✓ Scenario 9: Dev bypass header (x-shield-bypass: dev-mode) operates cleanly');

    console.log('\n======================================================');
    console.log('🎉 ALL 9 END-TO-END APISHIELD INTEGRATION TESTS PASSED!');
    console.log('======================================================\n');
    process.exit(0);
  } finally {
    server.close();
  }
}

runTests().catch((err) => {
  console.error('Integration test failed:', err);
  process.exit(1);
});
