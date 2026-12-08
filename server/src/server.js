const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const mongoSanitize = require('express-mongo-sanitize');
const { connect, ping } = require('./db');

const languagesRouter = require('./routes/languages');
const eventsRouter = require('./routes/events');
const kathaRouter = require('./routes/katha');
const shareRouter = require('./routes/share');
const { swaggerSpec } = require('./swagger');
const swaggerUi = require('swagger-ui-express');
const { ApiShield } = require('../../packages/api_shield_node');

const app = express();
const PORT = process.env.PORT || 6500;

// Initialize ApiShield Enterprise Protection.
// No hardcoded fallback secret: ApiShield itself throws if enabled without a real
// API_SHIELD_SECRET. To run locally without the shield, set ENABLE_API_SHIELD=false.
// NOTE on coverage: every route mounted below is listed in excludePaths, so this shield
// does not currently gate any live traffic. That is intentional, not an oversight -
// /api/katha, /api/share, /download etc. are all public, unauthenticated, non-sensitive
// read endpoints that the plain-JS web portal (public/js/story-world.js) calls directly
// with no way to hold a signing secret in the browser. The shield exists for a future
// endpoint that needs it (e.g. write/admin routes); it is not "protecting" public content
// today, and should not be presented as if it were.
const shield = new ApiShield({
  secret: process.env.API_SHIELD_SECRET,
  excludePaths: [
    /^\/$/,
    /^\/api$/,
    /^\/api\/health/,
    /^\/api\/docs/,
    /^\/api\/events/,
    /^\/api\/katha(\/.*)?$/,
    /^\/api\/share(\/.*)?$/,
    /^\/api\/shield\/handshake/,
    /^\/download(\/.*)?$/,
    /^\/api\/download(\/.*)?$/,
    /^\/r(\/.*)?$/,
    /^\/\.well-known(\/.*)?$/,
    /^\/css(\/.*)?$/,
    /^\/js(\/.*)?$/,
    /^\/assets(\/.*)?$/,
    /^\/legacy\.html$/,
    /^\/favicon\.ico/,
  ],
  maxSkewSeconds: 60,
  enabled: process.env.ENABLE_API_SHIELD !== 'false',
});

app.use(helmet());
app.use(cors());

// Vercel Global Edge CDN Caching Middleware
// Allows Vercel Edge CDN nodes to cache public read-only data, reducing latency from 2000ms to <30ms
app.use((req, res, next) => {
  if (req.method === 'GET') {
    if (req.path === '/api/health') {
      res.setHeader('Cache-Control', 'public, max-age=10, s-maxage=30, stale-while-revalidate=60');
    } else if (req.path.startsWith('/api/')) {
      res.setHeader('Cache-Control', 'public, max-age=60, s-maxage=3600, stale-while-revalidate=86400');
    }
  }
  next();
});

app.use(express.json({ limit: '10mb' }));

// Strip Mongo operator keys ($ne, $where, ...) and dotted-path keys from
// req.body/req.query/req.params so client input can never be interpreted as a query
// operator. Express's default query parser (qs) turns bracket syntax like
// ?status[$ne]=x into nested objects, which would otherwise reach .find() filters as-is.
app.use(mongoSanitize({ replaceWith: '_' }));

// Response encryption & Request guard middleware
app.use(shield.responseEncryptionMiddleware());
app.use(shield.requestGuardMiddleware());

// Rate limiting: 100 requests per minute per IP
app.use(rateLimit({
  windowMs: 60 * 1000,
  max: 100,
  message: { error: 'Too many requests, please try again later' },
  standardHeaders: true,
  legacyHeaders: false,
}));

const fs = require('fs');
const path = require('path');
const publicDir = path.resolve(__dirname, '../../public');

// Android App Links & iOS Universal Links association files
app.use('/.well-known', express.static(path.join(publicDir, '.well-known'), {
  dotfiles: 'allow',
  setHeaders: (res, filePath) => {
    res.setHeader('Content-Type', 'application/json');
    res.setHeader('Cache-Control', 'public, max-age=86400');
  }
}));

// Strict static asset serving with security headers, traversal protection, and dotfile denial
app.use(express.static(publicDir, {
  dotfiles: 'deny',
  etag: true,
  index: 'index.html',
  maxAge: '1d',
  setHeaders: (res, filePath) => {
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.setHeader('X-Frame-Options', 'DENY');
    res.setHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
    res.setHeader('Permissions-Policy', 'camera=(), microphone=(), geolocation=(), payment=()');
    if (filePath.endsWith('.html')) {
      res.setHeader('Cache-Control', 'public, max-age=0, must-revalidate');
    }
  }
}));

// Root Launching Page
app.get('/', (req, res) => {
  res.sendFile(path.join(publicDir, 'index.html'));
});

// Smart Multi-Architecture APK Download Router (Vercel Direct & GitHub Releases CDN)
app.get(['/download', '/api/download'], (req, res) => {
  let versionInfo = { version: '0.8' };
  try {
    const raw = fs.readFileSync(path.join(__dirname, '../../version.json'), 'utf8');
    versionInfo = JSON.parse(raw);
  } catch (_) {}

  const currentVersion = versionInfo.version || '0.8';
  const archMap = {
    arm64: `anvay-v${currentVersion}-arm64-v8a.apk`,
    'arm64-v8a': `anvay-v${currentVersion}-arm64-v8a.apk`,
    armv7: `anvay-v${currentVersion}-armeabi-v7a.apk`,
    'armeabi-v7a': `anvay-v${currentVersion}-armeabi-v7a.apk`,
    x86_64: `anvay-v${currentVersion}-x86_64.apk`,
    x86: `anvay-v${currentVersion}-x86_64.apk`,
    universal: `anvay-v${currentVersion}-universal.apk`,
  };

  const requestedArch = (req.query.arch || 'arm64').toLowerCase();
  const targetApk = archMap[requestedArch] || archMap.arm64;
  const mirror = (req.query.mirror || 'vercel').toLowerCase();

  // Optional GitHub mirror only if explicitly requested (note: requires public releases repo)
  if (mirror === 'github') {
    const githubUrl = `https://github.com/sunnynewbie/anvayverse/releases/download/v${currentVersion}/${targetApk}`;
    return res.redirect(302, githubUrl);
  }

  // Default: serve directly from Vercel Edge CDN static downloads
  return res.redirect(302, `/downloads/${targetApk}`);
});

// Universal Link & Social Share Web Fallback (Sacred Reader Web Preview)
app.get('/r/:slug/:stanzaIndex?', shareRouter.renderWebFallback);

app.get('/api', (req, res) => {
  res.json({
    ok: true,
    service: 'anvay-api',
    status: 'online',
    endpoints: {
      health: '/api/health',
      docs: '/api/docs',
      share: '/api/share/:slug/:stanzaIndex?',
      languages: '/api/languages',
      katha: '/api/katha',
      events: '/api/events',
      download: '/download'
    }
  });
});

// Public Social Share Metadata API
app.get('/api/share/:slug/:stanzaIndex?', shareRouter.getShareMetadata);

// Health is public
app.get('/api/health', async (req, res) => {
  let dbOk = false;
  try {
    await ping();
    dbOk = true;
  } catch (e) {
    // MongoDB unavailable - report degraded state
  }
  res.json({ ok: true, service: 'anvay-api', db: dbOk ? 'mongodb' : 'unavailable' });
});

// ApiShield handshake verification (public diagnostic endpoint)
app.get('/api/shield/handshake', shield.handshakeHandler());

// Swagger API docs (public UI; protected endpoints require HTTP Basic Auth)
app.get('/api/docs/swagger.json', (req, res) => {
  res.setHeader('Content-Type', 'application/json');
  res.send(swaggerSpec);
});
app.use('/api/docs', swaggerUi.serve, swaggerUi.setup(swaggerSpec));

// Languages & Localization (7 Indian + English - public localization metadata)
app.get('/api/languages', languagesRouter.listLanguages);
app.get('/api/languages/:code', languagesRouter.getLanguage);
app.get('/api/languages/:code/translations', languagesRouter.getTranslations);

// MongoDB connection middleware - connect lazily on first API request
let dbReady = false;
let dbConnecting = false;
async function ensureDb(req, res, next) {
  if (dbReady) return next();
  if (dbConnecting) {
    const maxWait = 5000;
    const start = Date.now();
    while (!dbReady && Date.now() - start < maxWait) {
      await new Promise(r => setTimeout(r, 100));
    }
    return dbReady ? next() : res.status(503).json({ error: 'Database unavailable' });
  }
  dbConnecting = true;
  try {
    await connect();
    dbReady = true;
    next();
  } catch (e) {
    console.error('MongoDB connection failed:', e.message);
    res.status(503).json({ error: 'Database unavailable' });
  } finally {
    dbConnecting = false;
  }
}

// Telemetry & Event Tracking (Downloads, Installs, Chanting metrics)
app.post('/api/events', ensureDb, eventsRouter.recordEvent);
app.get('/api/events/stats', ensureDb, eventsRouter.getEventStats);

// Public KATHA Story World Read Endpoints (Mobile App & Web Portal)
app.use('/api/katha', ensureDb, kathaRouter);

// 404 for undefined API routes
app.use('/api', (req, res) => {
  res.status(404).json({ error: 'Endpoint not found' });
});

// Start server if executed directly
if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`ANVAY API listening on http://localhost:${PORT}`);
  });
}

module.exports = app;
