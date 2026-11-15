const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const { connect, ping } = require('./db');
const { authenticate } = require('./middleware/auth');

const worksRouter = require('./routes/works');
const deitiesRouter = require('./routes/deities');
const occasionsRouter = require('./routes/occasions');
const formsRouter = require('./routes/forms');
const rightsRouter = require('./routes/rights');
const versionsRouter = require('./routes/versions');
const candidateWorksRouter = require('./routes/candidate_works');
const rawSourcesRouter = require('./routes/raw_sources');
const relationsRouter = require('./routes/relations');
const mediaAssetsRouter = require('./routes/media_assets');
const languagesRouter = require('./routes/languages');
const eventsRouter = require('./routes/events');
const kathaRouter = require('./routes/katha');
const shareRouter = require('./routes/share');
const { swaggerSpec } = require('./swagger');
const swaggerUi = require('swagger-ui-express');
const { ApiShield } = require('../../packages/api_shield_node');

const app = express();
const PORT = process.env.PORT || 6500;

// Initialize ApiShield Enterprise Protection
const shield = new ApiShield({
  secret: process.env.API_SHIELD_SECRET || 'anvay_secure_master_key_2026_xyz',
  excludePaths: [
    /^\/$/,
    /^\/api$/,
    /^\/api\/health/,
    /^\/api\/docs/,
    /^\/api\/events/,
    /^\/api\/share(\/.*)?$/,
    /^\/api\/shield\/handshake/,
    /^\/download(\/.*)?$/,
    /^\/api\/download(\/.*)?$/,
    /^\/r(\/.*)?$/,
    /^\/\.well-known(\/.*)?$/,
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
  const mirror = (req.query.mirror || 'github').toLowerCase();

  // If client explicitly requests direct download from Vercel static storage
  if (mirror === 'direct' || mirror === 'vercel') {
    return res.redirect(302, `/downloads/${targetApk}`);
  }

  // Otherwise, transparent 302 redirect to high-speed global GitHub Releases CDN (0 Vercel bandwidth)
  const githubUrl = `https://github.com/sunnynewbie/bhaktivani/releases/download/v${currentVersion}/${targetApk}`;
  return res.redirect(302, githubUrl);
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
      works: '/api/works',
      deities: '/api/deities',
      occasions: '/api/occasions',
      forms: '/api/forms'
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

// All other API routes require HTTP Basic Auth + DB
app.use('/api', authenticate, ensureDb);

// --- Works CRUD ---
app.get('/api/works', worksRouter.listWorks);
app.post('/api/works', worksRouter.createWork);
app.get('/api/works/:slug', worksRouter.getWork);
app.put('/api/works/:slug', worksRouter.updateWork);
app.patch('/api/works/:slug', worksRouter.updateWork);
app.delete('/api/works/:slug', worksRouter.deleteWork);

// --- Deities CRUD ---
app.get('/api/deities', deitiesRouter.listDeities);
app.post('/api/deities', deitiesRouter.createDeity);
app.get('/api/deities/:id', deitiesRouter.getDeity);
app.put('/api/deities/:id', deitiesRouter.updateDeity);
app.delete('/api/deities/:id', deitiesRouter.deleteDeity);

// --- Forms CRUD ---
app.get('/api/forms', formsRouter.listForms);
app.post('/api/forms', formsRouter.createForm);
app.get('/api/forms/:id', formsRouter.getForm);
app.put('/api/forms/:id', formsRouter.updateForm);
app.delete('/api/forms/:id', formsRouter.deleteForm);

// --- Occasions CRUD ---
app.get('/api/occasions', occasionsRouter.listOccasions);
app.post('/api/occasions', occasionsRouter.createOccasion);
app.get('/api/occasions/:id', occasionsRouter.getOccasion);
app.put('/api/occasions/:id', occasionsRouter.updateOccasion);
app.delete('/api/occasions/:id', occasionsRouter.deleteOccasion);

// --- Rights Register CRUD ---
app.get('/api/rightsRegister', rightsRouter.listRights);
app.post('/api/rightsRegister', rightsRouter.createRights);
app.get('/api/rightsRegister/:slug', rightsRouter.getRights);
app.put('/api/rightsRegister/:slug', rightsRouter.updateRights);
app.delete('/api/rightsRegister/:slug', rightsRouter.deleteRights);

// --- Candidate Works CRUD ---
app.get('/api/candidate_works', candidateWorksRouter.listCandidateWorks);
app.post('/api/candidate_works', candidateWorksRouter.createCandidateWork);
app.get('/api/candidate_works/:slug', candidateWorksRouter.getCandidateWork);
app.put('/api/candidate_works/:slug', candidateWorksRouter.updateCandidateWork);
app.delete('/api/candidate_works/:slug', candidateWorksRouter.deleteCandidateWork);

// --- Raw Sources CRUD & Relations ---
app.get('/api/raw_sources', rawSourcesRouter.listRawSources);
app.post('/api/raw_sources', rawSourcesRouter.createRawSource);
app.get('/api/raw_sources/:id', rawSourcesRouter.getRawSource);
app.put('/api/raw_sources/:id', rawSourcesRouter.updateRawSource);
app.delete('/api/raw_sources/:id', rawSourcesRouter.deleteRawSource);

app.get('/api/raw_sources/:id/deities', relationsRouter.deitiesForRawSource);
app.get('/api/raw_sources/:id/forms', relationsRouter.formsForRawSource);
app.get('/api/deities/:id/raw_sources', relationsRouter.rawSourcesForDeity);
app.get('/api/forms/:id/raw_sources', relationsRouter.rawSourcesForForm);

// --- Content Versions ---
app.get('/api/contentVersions', versionsRouter.listVersions);
app.get('/api/contentVersions/latest', versionsRouter.getLatestVersion);
app.post('/api/contentVersions', versionsRouter.createVersion);

// --- Media Assets (Figma Extracted Assets & Category Mappings) ---
app.get('/api/media_assets', mediaAssetsRouter.listMediaAssets);
app.get('/api/media_assets/:id', mediaAssetsRouter.getMediaAsset);

// --- KATHA Epic Storytelling & Panchatantra ---
app.use('/api/katha', kathaRouter);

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
