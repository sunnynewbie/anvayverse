// Simple optional auth middleware. Set DISABLE_AUTH=true to bypass authentication entirely.
function authenticate(req, res, next) {
  // 1️⃣ Bypass auth when disabled (useful for dev, device‑token flow, or when login is not required)
  if (process.env.DISABLE_AUTH === 'true') {
    req.user = { username: 'guest' };
    return next();
  }

  // 2️⃣ Existing Bearer‑token validation (kept for future JWT use)
  const authHeader = req.headers['authorization'];
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Missing or invalid Authorization header. Use: Bearer <token>' });
  }
  const token = authHeader.split(' ')[1];
  try {
    const jwt = require('jsonwebtoken');
    const payload = jwt.verify(token, process.env.JWT_SECRET || 'default_jwt_secret');
    if (!payload || !payload.username) {
      throw new Error('Invalid token payload');
    }
    req.user = { username: payload.username };
    next();
  } catch (err) {
    return res.status(401).json({ error: 'Invalid or expired token' });
  }
}

module.exports = { authenticate };
