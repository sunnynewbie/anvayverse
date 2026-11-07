const assert = require('assert');
const { ApiShield } = require('./index');

console.log('Testing ApiShield Node.js package...');

const shield = new ApiShield({
  secret: 'test_super_secret_key_1234567890123456',
  maxSkewSeconds: 30,
});

// 1. Test Encryption and Decryption
const originalData = {
  title: 'Jai Adhya Shakti Ambaji Aarti',
  views: 12500,
  stanzas: [
    { text: 'જય આદ્યા શક્તિ...', deva: 'जय आद्या शक्ति...' }
  ]
};

const encrypted = shield.encrypt(originalData);
console.log('1. Encrypted envelope:');
console.log(JSON.stringify(encrypted, null, 2));

assert.strictEqual(encrypted.shield, true);
assert.strictEqual(encrypted.v, 1);
assert.ok(encrypted.iv.length > 0);
assert.ok(encrypted.tag.length > 0);
assert.ok(encrypted.data.length > 0);
assert.ok(!encrypted.data.includes('Adhya Shakti'), 'Ciphertext must not leak plaintext data!');

const decrypted = shield.decrypt(encrypted);
assert.deepStrictEqual(decrypted, originalData, 'Decrypted data must match original!');
console.log('✓ Encrypt & Decrypt matches perfectly.');

// 2. Test Request Signature Verification
const method = 'GET';
const path = '/api/works/jai-adhya-shakti';
const timestamp = Math.floor(Date.now() / 1000);
const nonce = 'abcd1234efgh5678';

const validSignature = shield.computeSignature(method, path, timestamp, nonce);
console.log(`2. Generated HMAC Signature: ${validSignature}`);

// Mock Express req, res, next
function mockRequestGuard(req, expectedStatus) {
  let statusSet = 200;
  let responseData = null;
  const res = {
    status(code) {
      statusSet = code;
      return {
        json(data) {
          responseData = data;
        }
      };
    }
  };
  let nextCalled = false;
  const next = () => { nextCalled = true; };

  const guard = shield.requestGuardMiddleware();
  guard(req, res, next);

  return { statusSet, nextCalled, responseData };
}

// Valid request
const validReq = {
  method,
  path,
  originalUrl: path,
  headers: {
    'x-shield-signature': validSignature,
    'x-shield-timestamp': String(timestamp),
    'x-shield-nonce': nonce,
  }
};
const validResult = mockRequestGuard(validReq);
assert.strictEqual(validResult.nextCalled, true, 'Valid request must call next()');
console.log('✓ Valid signature passed through guard.');

// Replay attack with same nonce
const replayResult = mockRequestGuard(validReq);
assert.strictEqual(replayResult.statusSet, 403, 'Replay with same nonce must be rejected with 403');
console.log('✓ Replay attack successfully blocked.');

// Invalid signature
const badSigReq = {
  method,
  path,
  originalUrl: path,
  headers: {
    'x-shield-signature': '0000000000000000000000000000000000000000000000000000000000000000',
    'x-shield-timestamp': String(timestamp),
    'x-shield-nonce': 'new_nonce_123',
  }
};
const badSigResult = mockRequestGuard(badSigReq);
assert.strictEqual(badSigResult.statusSet, 403, 'Bad signature must be rejected with 403');
console.log('✓ Invalid signature successfully blocked.');

// Expired timestamp
const expiredReq = {
  method,
  path,
  originalUrl: path,
  headers: {
    'x-shield-signature': shield.computeSignature(method, path, timestamp - 100, 'nonce_exp'),
    'x-shield-timestamp': String(timestamp - 100),
    'x-shield-nonce': 'nonce_exp',
  }
};
const expiredResult = mockRequestGuard(expiredReq);
assert.strictEqual(expiredResult.statusSet, 403, 'Expired timestamp must be rejected with 403');
console.log('✓ Expired timestamp successfully blocked.');

console.log('\nAll ApiShield Node.js package tests passed successfully!');

