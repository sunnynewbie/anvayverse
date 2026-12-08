const crypto = require('crypto');

// Constant-time string compare, padded to equal length first so timingSafeEqual
// never throws on a length mismatch (that itself would leak length via exception timing).
function safeEqual(a, b) {
  const aBuf = Buffer.from(String(a));
  const bBuf = Buffer.from(String(b));
  if (aBuf.length !== bBuf.length) {
    // Still run a fixed-cost comparison against a dummy of matching length so this
    // branch doesn't resolve faster than the equal-length case.
    crypto.timingSafeEqual(aBuf, Buffer.alloc(aBuf.length));
    return false;
  }
  return crypto.timingSafeEqual(aBuf, bBuf);
}

// Simple optional auth middleware. Set DISABLE_AUTH=true to bypass authentication entirely.
function authenticate(req, res, next) {
  // 1️⃣ Bypass auth when disabled (useful for dev, device‑token flow, or when login is not required)
  if (process.env.DISABLE_AUTH === 'true') {
    req.user = { username: 'guest' };
    return next();
  }

  const authHeader = req.headers['authorization'];
  if (!authHeader) {
    return res.status(401).json({ error: 'Missing Authorization header' });
  }

  // HTTP Basic Auth
  if (authHeader.startsWith('Basic ')) {
    const b64 = authHeader.split(' ')[1];
    const [user, pass] = Buffer.from(b64, 'base64').toString('utf8').split(':');
    const validUser = process.env.API_USER;
    const validPass = process.env.API_PASSWORD;

    if (!validUser || !validPass) {
      return res.status(500).json({ error: 'Server authentication credentials are not configured' });
    }

    if (safeEqual(user, validUser) && safeEqual(pass, validPass)) {
      req.user = { username: user };
      return next();
    }
    return res.status(401).json({ error: 'Invalid Basic authentication credentials' });
  }

  // Bearer token validation (JWT)
  if (authHeader.startsWith('Bearer ')) {
    const token = authHeader.split(' ')[1];
    const jwtSecret = process.env.JWT_SECRET;
    if (!jwtSecret) {
      return res.status(500).json({ error: 'JWT_SECRET is not configured' });
    }
    try {
      const jwt = require('jsonwebtoken');
      const payload = jwt.verify(token, jwtSecret);
      if (!payload || !payload.username) {
        throw new Error('Invalid token payload');
      }
      req.user = { username: payload.username };
      return next();
    } catch (err) {
      return res.status(401).json({ error: 'Invalid or expired token' });
    }
  }

  return res.status(401).json({ error: 'Invalid Authorization header format. Use Basic or Bearer' });
}

module.exports = { authenticate };
