// Generic per-world batch renderer. Usage: node render_world.js <world-key>
// World data source: scripts/data/katha/out/<world-key>/<world-key>.segments.json
//                     scripts/data/katha/out/<world-key>/<world-key>.stories.json
//
// Per the user's chosen approach: composition is heuristically inferred from
// each segment's real narrative text (brief-inference.js), since only the
// golden-bowl pilot has hand-authored structured briefs. Output is staged to
// scripts/threejs/world-renders/<world-key>/ for review - this does NOT touch
// the live production files in public/assets/images/katha/variants/.
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer');
const { composeScene } = require('./scene-composer');
const { inferBrief } = require('./brief-inference');
const { writeVariants } = require('./postprocess');

const WORLD_CONFIG = {
  hitopadesha: { dataDir: 'hitopadesha', imgPrefix: 'hitopadesha' },
  'jataka-tales': { dataDir: 'jataka-tales', imgPrefix: 'jataka' },
  panchatantra: { dataDir: 'panchatantra', imgPrefix: 'panchatantra' },
  'vikram-betaal': { dataDir: 'vikram-betaal', imgPrefix: 'vikram-betaal' },
};

function loadJson(p) {
  return JSON.parse(fs.readFileSync(p, 'utf8'));
}

function sceneText(segment) {
  // Prefer the real narrative paragraph text over the thin altText/prompt
  // (which for most worlds is just the scene's title, not its content).
  const paragraphs = (segment.localizedBlocks && segment.localizedBlocks.en) || [];
  const text = paragraphs.map((b) => b.text).filter(Boolean).join(' ');
  if (text.trim()) return text;
  const brief = (segment.illustrationBriefs || [])[0] || {};
  return brief.altText || brief.prompt || segment.titleEn || '';
}

async function main() {
  const worldKey = process.argv[2];
  const config = WORLD_CONFIG[worldKey];
  if (!config) {
    console.error(`Unknown world "${worldKey}". Known: ${Object.keys(WORLD_CONFIG).join(', ')}`);
    process.exit(1);
  }

  const dataDir = path.join(__dirname, '..', 'data', 'katha', 'out', config.dataDir);
  const segments = loadJson(path.join(dataDir, `${config.dataDir}.segments.json`));
  const stories = loadJson(path.join(dataDir, `${config.dataDir}.stories.json`));
  const storyById = new Map(stories.map((s) => [s._id, s]));

  const stagingDir = path.join(__dirname, 'world-renders', worldKey);
  fs.mkdirSync(stagingDir, { recursive: true });

  const browser = await puppeteer.launch({ headless: 'new' });
  const page = await browser.newPage();
  page.on('pageerror', (err) => console.log('[pageerror]', err.message));
  await page.setViewport({ width: 1920, height: 1080 });
  await page.goto('file://' + path.join(__dirname, 'scene-renderer.html'));

  const manifestEntries = {};
  let rendered = 0;
  let failed = 0;

  for (const segment of segments) {
    const story = storyById.get(segment.storyId);
    const slug = story ? story.slug : segment.storyId;
    const imgName = `${config.imgPrefix}_${slug}_scene_${segment.sceneNumber}`;
    const assetId = `ASSET_TODO:${config.imgPrefix}-${slug}-scene-${segment.sceneNumber}`;

    try {
      const text = sceneText(segment);
      const brief = inferBrief(text);
      const storyPalette = (story && story.colorPalette) || [];
      const spec = composeScene(brief, storyPalette);

      const dataUrl = await page.evaluate((s) => window.renderScene(s), spec);
      const base64 = dataUrl.replace(/^data:image\/png;base64,/, '');
      const pngBuffer = Buffer.from(base64, 'base64');

      const variants = await writeVariants(pngBuffer, imgName, stagingDir);
      manifestEntries[imgName] = {
        asset_id: assetId,
        original_filename: `${imgName}.png`,
        full_webp: `/assets/images/katha/variants/${imgName}_full.webp`,
        thumb_webp: `/assets/images/katha/variants/${imgName}_thumb.webp`,
        full_jpg: `/assets/images/katha/variants/${imgName}_full.jpg`,
        lqip: variants.lqip,
        aspect_ratio: '16:9',
        dimensions: variants.dimensions,
        inferred_brief: brief,
      };
      rendered++;
    } catch (err) {
      failed++;
      console.error(`[render_world:${worldKey}] FAILED ${imgName}:`, err.message);
    }
  }

  await browser.close();

  fs.writeFileSync(
    path.join(stagingDir, 'manifest.json'),
    JSON.stringify(
      {
        collection: worldKey,
        generated_at: new Date().toISOString(),
        total_images: rendered,
        failed,
        staging: true,
        by_image_name: manifestEntries,
      },
      null,
      2
    )
  );

  console.log(`[render_world:${worldKey}] done: ${rendered} rendered, ${failed} failed -> ${stagingDir}`);
}

main().catch((err) => {
  console.error('[render_world] fatal:', err);
  process.exit(1);
});
