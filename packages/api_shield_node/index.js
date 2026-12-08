const crypto = require('crypto');

/**
 * ApiShield - Enterprise API Response Encryption & Request Guard Middleware
 *
 * @param {Object} options
 * @param {string} options.secret - 32-byte or hex master encryption & signing secret
 * @param {number} [options.maxSkewSeconds=60] - Maximum allowed clock skew in seconds (replay prevention)
 * @param {Array<string|RegExp>} [options.excludePaths=[]] - Routes exempt from shield verification & encryption
 * @param {boolean} [options.enabled=true] - Toggle shield active state
 */
class ApiShield {
  constructor(options = {}) {
    this.enabled = options.enabled !== undefined ? options.enabled : (process.env.ENABLE_API_SHIELD !== 'false');
    this.secret = options.secret || process.env.API_SHIELD_SECRET;

    // Fail closed: a shield with no real secret is worse than no shield, because it gives
    // operators false confidence while being trivially bypassable. Never fall back to a
    // literal default here - that value would be sitting in this public source file.
    if (this.enabled && !this.secret) {
      throw new Error(
        'ApiShield: no secret configured. Set API_SHIELD_SECRET (env) or pass { secret } explicitly, ' +
        'or set { enabled: false } / ENABLE_API_SHIELD=false to run without the shield.'
      );
    }

    this.maxSkewSeconds = options.maxSkewSeconds || 60;
    this.excludePaths = options.excludePaths || ['/health', '/docs', '/favicon.ico'];

    // Derive a fixed 32-byte key from the secret using SHA-256. Skipped when disabled
    // with no secret, so a deliberately-disabled shield can still be constructed.
    this.keyBuffer = this.secret
      ? crypto.createHash('sha256').update(this.secret).digest()
      : null;

    // Cache of recently observed nonces to prevent replay attacks within maxSkew window
    this.observedNonces = new Map();
    this.cleanNonceInterval = setInterval(() => this._cleanupNonces(), 30000);
    if (this.cleanNonceInterval.unref) {
      this.cleanNonceInterval.unref();
    }
  }

  _cleanupNonces() {
    const now = Date.now();
    for (const [nonce, expiresAt] of this.observedNonces.entries()) {
      if (now > expiresAt) {
        this.observedNonces.delete(nonce);
      }
    }
  }

  isExcluded(rawPath) {
    if (!rawPath) return false;
    const cleanPath = rawPath.split('?')[0];
    for (const rule of this.excludePaths) {
      if (typeof rule === 'string') {
        if (rule === '/') {
          if (cleanPath === '/' || cleanPath === '') return true;
        } else if (cleanPath === rule || cleanPath.startsWith(rule)) {
          return true;
        }
      } else if (rule instanceof RegExp) {
        if (rule.test(cleanPath)) return true;
      }
    }
    return false;
  }

  /**
   * Encrypts any JS object or string using AES-256-GCM.
   *
   * @param {any} data - Object or string to encrypt
   * @returns {{ shield: true, v: number, iv: string, tag: string, data: string }}
   */
  encrypt(data) {
    const iv = crypto.randomBytes(12);
    const cipher = crypto.createCipheriv('aes-256-gcm', this.keyBuffer, iv);
    const plaintext = typeof data === 'string' ? data : JSON.stringify(data);

    let encrypted = cipher.update(plaintext, 'utf8');
    encrypted = Buffer.concat([encrypted, cipher.final()]);
    const tag = cipher.getAuthTag();

    // Combined ciphertext = encrypted + tag (standard for AES-GCM across Dart/WebCrypto/PointyCastle)
    const combined = Buffer.concat([encrypted, tag]);

    return {
      shield: true,
      v: 1,
      iv: iv.toString('base64'),
      tag: tag.toString('base64'),
      data: combined.toString('base64'),
    };
  }

  /**
   * Decrypts an encrypted payload envelope back to raw object or string.
   *
   * @param {{ iv: string, tag: string, data: string }} envelope
   * @returns {any} Parsed JSON or string
   */
  decrypt(envelope) {
    if (!envelope || !envelope.iv || !envelope.data) {
      throw new Error('Invalid shield envelope: missing iv or data');
    }
    const iv = Buffer.from(envelope.iv, 'base64');
    const combined = Buffer.from(envelope.data, 'base64');
    
    // In GCM, tag is the last 16 bytes
    const ciphertext = combined.subarray(0, combined.length - 16);
    const tag = combined.subarray(combined.length - 16);

    const decipher = crypto.createDecipheriv('aes-256-gcm', this.keyBuffer, iv);
    decipher.setAuthTag(tag);

    let decrypted = decipher.update(ciphertext, 'binary', 'utf8');
    decrypted += decipher.final('utf8');

    try {
      return JSON.parse(decrypted);
    } catch {
      return decrypted;
    }
  }

  /**
   * Computes expected HMAC-SHA256 signature for a request.
   */
  computeSignature(method, path, timestamp, nonce, secretOverride) {
    const key = secretOverride
      ? crypto.createHash('sha256').update(secretOverride).digest()
      : this.keyBuffer;
    const signaturePayload = `${method.toUpperCase()}:${path}:${timestamp}:${nonce}`;
    return crypto.createHmac('sha256', key).update(signaturePayload).digest('hex');
  }

  /**
   * Express Middleware: Response Encryption
   * Intercepts `res.json()` and replaces output with an encrypted payload envelope.
   */
  responseEncryptionMiddleware() {
    const self = this;
    return (req, res, next) => {
      if (!self.enabled || self.isExcluded(req.originalUrl || req.path)) {
        return next();
      }

      if (process.env.NODE_ENV !== 'production' && req.headers['x-shield-bypass'] === 'dev-mode') {
        return next();
      }

      const originalJson = res.json.bind(res);
      res.json = function (body) {
        // Do not re-encrypt errors or already shielded responses
        if (res.statusCode >= 400 || (body && body.shield === true)) {
          return originalJson(body);
        }

        try {
          const encryptedPayload = self.encrypt(body);
          res.setHeader('X-Shield-Encrypted', '1');
          res.setHeader('Content-Type', 'application/json');
          return originalJson(encryptedPayload);
        } catch (err) {
          console.error('[ApiShield] Response encryption failed:', err);
          return originalJson(body);
        }
      };

      next();
    };
  }

  /**
   * Express Middleware: Request Signature & Anti-Replay Guard
   * Verifies that requests contain a valid HMAC signature within the allowed time window.
   */
  requestGuardMiddleware() {
    const self = this;
    return (req, res, next) => {
      if (!self.enabled || self.isExcluded(req.originalUrl || req.path)) {
        return next();
      }

      // Check for bypass header in development if allowed
      if (process.env.NODE_ENV !== 'production' && req.headers['x-shield-bypass'] === 'dev-mode') {
        return next();
      }

      const clientSignature = req.headers['x-shield-signature'];
      const timestampStr = req.headers['x-shield-timestamp'];
      const nonce = req.headers['x-shield-nonce'];

      if (!clientSignature || !timestampStr || !nonce) {
        return res.status(403).json({
          error: 'Forbidden: Missing request security headers (X-Shield-Signature, X-Shield-Timestamp, X-Shield-Nonce)',
        });
      }

      const timestamp = parseInt(timestampStr, 10);
      const nowSec = Math.floor(Date.now() / 1000);

      // Replay prevention: verify timestamp skew
      if (isNaN(timestamp) || Math.abs(nowSec - timestamp) > self.maxSkewSeconds) {
        return res.status(403).json({
          error: `Forbidden: Request timestamp skew exceeded allowed window of ${self.maxSkewSeconds}s`,
        });
      }

      // Replay prevention: verify unique nonce
      if (self.observedNonces.has(nonce)) {
        return res.status(403).json({
          error: 'Forbidden: Replay attack detected. Nonce has already been consumed.',
        });
      }
      self.observedNonces.set(nonce, Date.now() + self.maxSkewSeconds * 1000);

      // Normalize path (ignoring query strings, preserving full mount prefix)
      const targetPath = (req.originalUrl ? req.originalUrl.split('?')[0] : req.path);

      // Verify HMAC-SHA256 signature against the configured secret only. There must be no
      // fallback literals here: any value hardcoded in this source file is public, since the
      // file ships in an open-source repo, and would let anyone forge a valid signature.
      let isValid = false;
      const sigBuf = Buffer.from(clientSignature, 'hex');
      const expectedSignature = self.computeSignature(req.method, targetPath, timestamp, nonce);
      const expBuf = Buffer.from(expectedSignature, 'hex');
      if (sigBuf.length === expBuf.length && crypto.timingSafeEqual(sigBuf, expBuf)) {
        isValid = true;
      }

      if (!isValid) {
        return res.status(403).json({
          error: 'Forbidden: Invalid request signature',
        });
      }

      next();
    };
  }

  /**
   * Route Handler for Key / Handshake Verification:
   * GET/POST /api/shield/handshake
   */
  handshakeHandler() {
    const self = this;
    return (req, res) => {
      const now = Math.floor(Date.now() / 1000);
      res.json({
        ok: true,
        service: 'api-shield',
        version: '1.0.0',
        timestamp: now,
        algorithm: 'AES-256-GCM',
        signatureHash: 'HMAC-SHA256',
        maxSkewSeconds: self.maxSkewSeconds,
      });
    };
  }
}

module.exports = { ApiShield };
