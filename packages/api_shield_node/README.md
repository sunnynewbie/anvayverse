# api-shield-node

Production-grade API response encryption and anti-scraping shield middleware for Express / Node.js.

## Features
- **AES-256-GCM Response Encryption**: Automatically encrypts outbound JSON into authenticated cipher envelopes (`{ shield: true, v: 1, iv, tag, data }`). Inspectors and proxy tools see unreadable ciphertext instead of plain text JSON.
- **HMAC-SHA256 Request Integrity**: Verifies that every request originated from an authentic client with a matching secret.
- **Replay Protection**: Strict timestamp window validation and nonce deduplication prevents replay attacks.
- **Zero Heavy Dependencies**: Uses Node.js native `crypto`.
- **Drop-in Express Middleware**: Seamless integration with existing `res.json()` calls.

## Installation / Usage in Any Express Project
```javascript
const express = require('express');
const { ApiShield } = require('api-shield-node');

const app = express();
const shield = new ApiShield({
  secret: process.env.API_SHIELD_SECRET || 'your_32_byte_secret_key',
  maxSkewSeconds: 60,
  excludePaths: ['/api/health', '/api/docs'],
});

// 1. Guard against scrapers, cURL, and replay attacks
app.use(shield.requestGuardMiddleware());

// 2. Encrypt all outbound JSON responses
app.use(shield.responseEncryptionMiddleware());

// Handshake endpoint
app.get('/api/shield/handshake', shield.handshakeHandler());
```

