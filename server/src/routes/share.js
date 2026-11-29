const fs = require('fs');
const path = require('path');
const { connect, getDb, getCollectionName } = require('../db');
const { buildLocalizedLabel, transliterate } = require('../services/transliterator');

// In-memory cache for local pack works (instant fallback if MongoDB is cold/offline)
let localPacksCache = null;

function loadLocalPacks() {
  if (localPacksCache) return localPacksCache;

  localPacksCache = new Map();
  const packsDir = path.resolve(__dirname, '../../../application/data/exports/packs');
  if (!fs.existsSync(packsDir)) return localPacksCache;

  try {
    const files = fs.readdirSync(packsDir).filter(f => f.endsWith('.json') && f !== 'index.json');
    for (const file of files) {
      const filePath = path.join(packsDir, file);
      const data = JSON.parse(fs.readFileSync(filePath, 'utf8'));
      if (Array.isArray(data.works)) {
        for (const w of data.works) {
          if (w.slug) {
            localPacksCache.set(w.slug, w);
          }
        }
      }
    }
  } catch (err) {
    console.error('Failed to load local packs for share fallback:', err.message);
  }

  return localPacksCache;
}

/**
 * Maps a Katha story + its segments into the shape expected by share metadata / web fallback.
 */
async function findKathaStoryAsWork(db, slug) {
  const story = await db.collection('katha_stories').findOne({
    $or: [{ slug }, { _id: slug }],
  });
  if (!story) return null;

  const segments = await db.collection('katha_segments')
    .find({ storyId: story._id })
    .sort({ sequenceNumber: 1 })
    .toArray();

  const extractLangText = (locBlocks, lang) => {
    const blocks = Array.isArray(locBlocks?.[lang]) ? locBlocks[lang] : [];
    return blocks.map(b => b && b.text).filter(Boolean).join('\n');
  };

  const stanzas = segments.map((seg, i) => {
    const loc = seg.localizedBlocks || {};
    const gu = extractLangText(loc, 'gu') || extractLangText(loc, 'en');
    const hi = extractLangText(loc, 'hi');
    const en = extractLangText(loc, 'en');
    return {
      order: typeof seg.sequenceNumber === 'number' ? seg.sequenceNumber : i + 1,
      label: {
        gu: seg.titleGu || `ભાગ ${i + 1}`,
        en: seg.titleEn || `Scene ${i + 1}`,
      },
      text: gu,
      textDeva: hi,
      iast: en,
    };
  });

  return {
    slug: story.slug || story._id,
    title: {
      gu: story.titleGu || story.titleEn || '',
      en: story.titleEn || story.titleGu || '',
      gujlish: story.titleEn || '',
    },
    title_en: story.titleEn || '',
    deityId: story.universeId || 'katha',
    formId: 'katha',
    stanzas,
  };
}

/**
 * Find story/work by slug with robust fallback: KATHA DB -> Works DB -> Local JSON Packs
 */
async function findWorkBySlug(slug) {
  // 1. Try DB first (KATHA stories, then legacy works)
  try {
    let db = getDb();
    if (!db) {
      await connect();
      db = getDb();
    }
    if (db) {
      const kathaWork = await findKathaStoryAsWork(db, slug);
      if (kathaWork) return kathaWork;

      const collName = getCollectionName('works');
      const work = await db.collection(collName).findOne({ slug });
      if (work) return work;
    }
  } catch (_) {
    // DB offline/cold - proceed to local pack fallback
  }

  // 2. Fallback to bundled local JSON packs
  const packs = loadLocalPacks();
  if (packs.has(slug)) {
    return packs.get(slug);
  }

  return null;
}

/**
 * Resolves a safe display title string from localized title object or string
 */
function resolveTitle(titleObj, lang = 'gu') {
  if (!titleObj) return '';
  if (typeof titleObj === 'string') return titleObj;
  return titleObj[lang] || titleObj.gu || titleObj.en || titleObj.gujlish || '';
}

/**
 * Extracts a specific stanza safely by 1-based order or 0-based index
 */
function extractStanza(work, stanzaParam) {
  const stanzas = Array.isArray(work.stanzas) ? work.stanzas : [];
  if (stanzas.length === 0) return null;

  if (!stanzaParam) {
    return { stanza: stanzas[0], index: 0, order: stanzas[0].order || 1 };
  }

  const parsed = parseInt(stanzaParam, 10);
  if (isNaN(parsed)) {
    return { stanza: stanzas[0], index: 0, order: stanzas[0].order || 1 };
  }

  // Check by order first (1-based)
  const byOrderIdx = stanzas.findIndex(s => s.order === parsed);
  if (byOrderIdx !== -1) {
    return { stanza: stanzas[byOrderIdx], index: byOrderIdx, order: parsed };
  }

  // Check by 1-based index
  const index = Math.max(0, Math.min(parsed - 1, stanzas.length - 1));
  return { stanza: stanzas[index], index, order: stanzas[index].order || (index + 1) };
}

/**
 * Escape HTML special chars to prevent XSS in server-rendered templates
 */
function escapeHtml(str) {
  if (!str) return '';
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#039;');
}

/**
 * GET /r/:slug/:stanzaIndex?
 * Web fallback & OpenGraph metadata preview for social shares (Instagram, WhatsApp, etc.)
 */
async function renderWebFallback(req, res) {
  try {
    const { slug, stanzaIndex } = req.params;
    const work = await findWorkBySlug(slug);

    if (!work) {
      return res.status(404).send(`<!DOCTYPE html>
<html lang="gu">
<head>
  <meta charset="utf-8">
  <title>Work Not Found — ANVAY (અન્વય)</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; background: #FCFAF6; color: #2A2118; display: flex; align-items: center; justify-content: center; min-height: 100vh; margin: 0; text-align: center; padding: 20px; }
    .card { background: #FFFFFF; border-radius: 16px; padding: 32px; box-shadow: 0 4px 20px rgba(0,0,0,0.06); max-width: 420px; border: 1px solid #EFE8DE; }
    h1 { color: #C85A00; font-size: 20px; margin-bottom: 10px; }
    a { color: #C85A00; text-decoration: none; font-weight: bold; }
  </style>
</head>
<body>
  <div class="card">
    <h1>કૃતિ મળી નથી (Content Not Found)</h1>
    <p>The story you are looking for is unavailable or has moved.</p>
    <p><a href="/">Go to ANVAY Home</a></p>
  </div>
</body>
</html>`);
    }

    const titleGu = resolveTitle(work.title, 'gu');
    const titleEn = resolveTitle(work.title, 'en') || work.title_en || resolveTitle(work.title, 'gujlish');
    const titleDeva = resolveTitle(work.title, 'hi') || resolveTitle(work.title, 'sa');
    const totalStanzas = (work.stanzas && work.stanzas.length) || 1;

    const extracted = extractStanza(work, stanzaIndex);
    const stanza = extracted ? extracted.stanza : null;
    const currentOrder = extracted ? extracted.order : 1;

    let stanzaLabelGu = `શ્લોક ${currentOrder}`;
    let stanzaLabelEn = `Stanza ${currentOrder}`;
    if (stanza && stanza.label) {
      stanzaLabelGu = resolveTitle(stanza.label, 'gu') || stanzaLabelGu;
      stanzaLabelEn = resolveTitle(stanza.label, 'en') || stanzaLabelEn;
    }

    const textGu = stanza ? (stanza.text || '') : '';
    const textDeva = stanza ? (stanza.textDeva || transliterate(textGu, 'hi')) : '';
    const textIast = stanza ? (stanza.iast || stanza.text_en || '') : '';

    // Clean snippet for OG description (single line, max 160 chars)
    const rawSnippet = (textGu || textDeva || '').replace(/\r?\n|\r/g, ' ').trim();
    const ogDescription = escapeHtml(rawSnippet.length > 160 ? rawSnippet.substring(0, 157) + '...' : rawSnippet);

    const protocol = req.headers['x-forwarded-proto'] || 'https';
    const host = req.headers['x-forwarded-host'] || req.headers.host || 'anvay.app';
    const baseUrl = `${protocol}://${host}`;
    const canonicalUrl = `${baseUrl}/r/${slug}/${currentOrder}`;
    const deepLinkUrl = `anvay://reader/${slug}?stanza=${currentOrder}`;
    const downloadApkUrl = `${baseUrl}/downloads/anvay-v0.6.apk`;

    // High quality share image banner
    const ogImage = `${baseUrl}/assets/images/reader/reader_canvas_shiv_tandav.png`;

    const html = `<!DOCTYPE html>
<html lang="gu">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <title>${escapeHtml(titleGu)} (${escapeHtml(stanzaLabelGu)}) — ANVAY (અન્વય)</title>

  <!-- Open Graph & Social Card Metadata -->
  <meta property="og:title" content="${escapeHtml(titleGu)} — ${escapeHtml(stanzaLabelGu)} | ANVAY">
  <meta property="og:description" content="${ogDescription}">
  <meta property="og:image" content="${ogImage}">
  <meta property="og:url" content="${canonicalUrl}">
  <meta property="og:type" content="article">
  <meta property="og:site_name" content="ANVAY (અન્વય)">

  <!-- Twitter Card -->
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="${escapeHtml(titleGu)} — ${escapeHtml(stanzaLabelGu)} | ANVAY">
  <meta name="twitter:description" content="${ogDescription}">
  <meta name="twitter:image" content="${ogImage}">

  <!-- Canonical and App Links -->
  <link rel="canonical" href="${canonicalUrl}">
  <meta name="al:android:url" content="${deepLinkUrl}">
  <meta name="al:android:package" content="com.bhaktivaani.bhaktivaani">
  <meta name="al:android:app_name" content="ANVAY">

  <style>
    :root {
      --saffron-primary: #C85A00;
      --saffron-light: #FFF5EC;
      --pearl-surface: #FCFAF6;
      --card-bg: #FFFFFF;
      --text-primary: #241A12;
      --text-secondary: #6B5B4F;
      --text-muted: #9E8F82;
      --border-subtle: #EFE8DC;
    }

    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Noto Sans Gujarati", sans-serif;
      background: var(--pearl-surface);
      color: var(--text-primary);
      min-height: 100vh;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: space-between;
      padding: 16px;
    }

    .container {
      width: 100%;
      max-width: 540px;
      margin: auto 0;
    }

    .sacred-card {
      background: var(--card-bg);
      border-radius: 20px;
      border: 1px solid var(--border-subtle);
      box-shadow: 0 8px 30px rgba(74, 38, 12, 0.05);
      padding: 24px 20px;
      text-align: center;
      position: relative;
    }

    .invocation {
      font-size: 13px;
      font-weight: 600;
      color: var(--saffron-primary);
      letter-spacing: 1px;
      margin-bottom: 8px;
    }

    .work-title-gu {
      font-size: 22px;
      font-weight: 700;
      color: var(--text-primary);
      line-height: 1.3;
      margin-bottom: 2px;
    }

    .work-title-en {
      font-size: 12px;
      font-weight: 500;
      color: var(--text-muted);
      letter-spacing: 0.5px;
      margin-bottom: 16px;
    }

    .stanza-badge {
      display: inline-block;
      background: var(--saffron-light);
      color: var(--saffron-primary);
      font-size: 11px;
      font-weight: 700;
      padding: 4px 12px;
      border-radius: 12px;
      border: 1px solid rgba(200, 90, 0, 0.2);
      margin-bottom: 20px;
    }

    .verse-container {
      background: #FAF7F2;
      border-radius: 14px;
      padding: 18px 16px;
      margin-bottom: 16px;
      border: 1px dashed var(--border-subtle);
    }

    .verse-gu {
      font-size: 18px;
      font-weight: 600;
      line-height: 1.8;
      color: var(--text-primary);
      white-space: pre-line;
      margin-bottom: 12px;
    }

    .divider {
      height: 1px;
      background: var(--border-subtle);
      width: 60px;
      margin: 12px auto;
    }

    .verse-iast {
      font-size: 13px;
      font-style: italic;
      line-height: 1.6;
      color: var(--text-secondary);
      white-space: pre-line;
    }

    .verse-deva {
      font-size: 16px;
      font-weight: 500;
      line-height: 1.8;
      color: var(--text-secondary);
      white-space: pre-line;
      margin-bottom: 8px;
    }

    /* Subtle Promotion & App Launch Actions */
    .actions-bar {
      margin-top: 20px;
      display: flex;
      flex-direction: column;
      gap: 10px;
      align-items: center;
    }

    .btn-open-app {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 8px;
      background: var(--saffron-primary);
      color: #FFFFFF;
      text-decoration: none;
      font-size: 14px;
      font-weight: 600;
      padding: 12px 24px;
      border-radius: 24px;
      transition: transform 0.15s ease, background 0.15s ease;
      box-shadow: 0 4px 12px rgba(200, 90, 0, 0.25);
      width: 100%;
      max-width: 280px;
    }

    .btn-open-app:active {
      transform: scale(0.98);
      background: #A64700;
    }

    .subtle-install-link {
      font-size: 12px;
      color: var(--text-muted);
      text-decoration: none;
      transition: color 0.15s ease;
    }
    .subtle-install-link:hover {
      color: var(--saffron-primary);
      text-decoration: underline;
    }

    /* Micro-Signature Footer */
    footer {
      font-size: 11px;
      color: var(--text-muted);
      text-align: center;
      margin-top: 16px;
      letter-spacing: 0.4px;
    }

    footer span {
      color: var(--saffron-primary);
      font-weight: 600;
    }
  </style>

  <!-- Auto-launch App Scheme on mobile devices if available -->
  <script>
    (function() {
      var isMobile = /Android|iPhone|iPad|iPod/i.test(navigator.userAgent);
      if (isMobile) {
        var deepLink = "${deepLinkUrl}";
        var clicked = false;
        // Don't auto-redirect aggressive bots or headless crawlers
        var isBot = /facebookexternalhit|WhatsApp|Twitterbot|Instagram|Googlebot/i.test(navigator.userAgent);
        if (!isBot) {
          setTimeout(function() {
            window.location.href = deepLink;
          }, 350);
        }
      }
    })();
  </script>
</head>
<body>
  <div class="container">
    <div class="sacred-card">
      <div class="invocation">॥ श्री गणेशाय नमः ॥</div>
      <h1 class="work-title-gu">${escapeHtml(titleGu)}</h1>
      <div class="work-title-en">${escapeHtml(titleEn)}</div>
      
      <div class="stanza-badge">${escapeHtml(stanzaLabelGu)} &bull; ${currentOrder} / ${totalStanzas}</div>

      <div class="verse-container">
        <div class="verse-gu">${escapeHtml(textGu)}</div>
        ${textDeva && textDeva !== textGu ? `<div class="divider"></div><div class="verse-deva">${escapeHtml(textDeva)}</div>` : ''}
        ${textIast ? `<div class="divider"></div><div class="verse-iast">${escapeHtml(textIast)}</div>` : ''}
      </div>

      <div class="actions-bar">
        <a href="${deepLinkUrl}" class="btn-open-app">
          <span>📖</span>
          <span>Open in ANVAY (અન્વય)</span>
        </a>
        <a href="${downloadApkUrl}" class="subtle-install-link">
          Get ANVAY App for Android &bull; Sacred Devotional Library
        </a>
      </div>
    </div>

    <footer>
      <span>અન્વય કથા વિશ્વ (ANVAY Story World)</span> &bull; Illustrated Indian Classics &bull; anvay.app
    </footer>
  </div>
</body>
</html>`;

    res.setHeader('Content-Type', 'text/html; charset=utf-8');
    res.setHeader('Cache-Control', 'public, max-age=300, s-maxage=3600, stale-while-revalidate=86400');
    return res.send(html);
  } catch (err) {
    console.error('Error in renderWebFallback:', err);
    return res.status(500).send('Internal Server Error');
  }
}

/**
 * GET /api/share/:slug/:stanzaIndex?
 * Public JSON API for mobile app & sharing clients to resolve share URLs, preview metadata & captions
 */
async function getShareMetadata(req, res) {
  try {
    const { slug, stanzaIndex } = req.params;
    const work = await findWorkBySlug(slug);

    if (!work) {
      return res.status(404).json({ ok: false, error: `Work not found: ${slug}` });
    }

    const titleGu = resolveTitle(work.title, 'gu');
    const titleEn = resolveTitle(work.title, 'en') || work.title_en || resolveTitle(work.title, 'gujlish');
    const totalStanzas = (work.stanzas && work.stanzas.length) || 1;

    const extracted = extractStanza(work, stanzaIndex);
    const stanza = extracted ? extracted.stanza : null;
    const currentOrder = extracted ? extracted.order : 1;

    let stanzaLabelGu = `શ્લોક ${currentOrder}`;
    let stanzaLabelEn = `Stanza ${currentOrder}`;
    if (stanza && stanza.label) {
      stanzaLabelGu = resolveTitle(stanza.label, 'gu') || stanzaLabelGu;
      stanzaLabelEn = resolveTitle(stanza.label, 'en') || stanzaLabelEn;
    }

    const textGu = stanza ? (stanza.text || '') : '';
    const textDeva = stanza ? (stanza.textDeva || transliterate(textGu, 'hi')) : '';
    const textIast = stanza ? (stanza.iast || stanza.text_en || '') : '';

    const protocol = req.headers['x-forwarded-proto'] || 'https';
    const host = req.headers['x-forwarded-host'] || req.headers.host || 'anvay.app';
    const baseUrl = `${protocol}://${host}`;
    const webUrl = `${baseUrl}/r/${slug}/${currentOrder}`;
    const deepLinkUrl = `anvay://reader/${slug}?stanza=${currentOrder}`;

    // Clean snippet for respectful social sharing caption
    const firstLine = textGu.split('\n')[0] || '';
    const cleanSnippet = firstLine.length > 60 ? firstLine.substring(0, 57) + '...' : firstLine;
    const shareCaption = `"${cleanSnippet}" — ${titleGu} (${stanzaLabelGu}) • ${webUrl}`;

    return res.json({
      ok: true,
      work: {
        slug: work.slug,
        title: work.title,
        title_gu: titleGu,
        title_en: titleEn,
        deityId: work.deityId,
        formId: work.formId,
        totalStanzas,
      },
      stanza: {
        order: currentOrder,
        index: extracted ? extracted.index : 0,
        label: stanza ? stanza.label : { gu: stanzaLabelGu, en: stanzaLabelEn },
        text: textGu,
        textDeva: textDeva,
        iast: textIast,
      },
      links: {
        webUrl,
        deepLinkUrl,
        downloadApkUrl: `${baseUrl}/download?arch=arm64`,
      },
      shareCaption,
    });
  } catch (err) {
    console.error('Error in getShareMetadata:', err);
    return res.status(500).json({ ok: false, error: 'Internal Server Error' });
  }
}

module.exports = {
  renderWebFallback,
  getShareMetadata,
  findWorkBySlug,
};
