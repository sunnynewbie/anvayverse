// Pilot driver: renders a hand-picked, hand-authored set of real Jataka Tales
// scenes end-to-end (composeScene -> Puppeteer/Three.js render -> postprocess),
// to validate the new pipeline's style/data-driven composition before scaling
// to the full prop library and all 82 scenes (per the implementation plan).
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer');
const { composeScene } = require('./scene-composer');
const { writeVariants, allVariantsExist } = require('./postprocess');

const OUT_DIR = path.join(__dirname, '..', '..', 'public', 'assets', 'images', 'katha', 'variants');
const PILOT_OUT_DIR = path.join(__dirname, 'pilot-out');

// Hand-authored briefs for "The Golden Bowl" (story-jataka-tales-the-golden-bowl),
// using the new bespoke schema (see plan: setting/composition/placement_hint/mood/
// time_of_day enums + structured characters[]), seeded from each scene's real
// altText/prompt + the story's actual colorPalette/fidelityNotes.
const STORY_PALETTE = [
  { name: 'Golden Brass', hex: '#D69E2E' },
  { name: 'Tarnish Charcoal', hex: '#2D3748' },
  { name: 'Earthy Ochre', hex: '#9C4221' },
  { name: 'Village Clay', hex: '#DD6B20' },
];

const SCENES = [
  {
    imgName: 'jataka_the-golden-bowl_scene_1',
    assetId: 'ASSET_TODO:jataka-the-golden-bowl-scene-1',
    brief: {
      moment: 'Grandmother and granddaughter eating from the tarnished bowl in their hut.',
      setting: 'village_hut',
      composition: 'wide',
      placement_hint: 'left_right_facing',
      mood: 'peaceful',
      time_of_day: 'dawn',
      characters: [
        { type: 'human', role: 'grandmother', age: 'elderly' },
        { type: 'human', role: 'granddaughter', age: 'child' },
      ],
      props: [
        { builder: 'bowl', args: { golden: false }, position: { x: 0, y: 0, z: 60 }, scale: 1.4 },
        { builder: 'hut', args: {}, position: { x: 0, y: 0, z: -260 }, scale: 1.3 },
      ],
    },
  },
  {
    imgName: 'jataka_the-golden-bowl_scene_2',
    assetId: 'ASSET_TODO:jataka-the-golden-bowl-scene-2',
    brief: {
      moment: 'A cunning merchant scrutinizes the bowl, realizing it may be gold.',
      setting: 'village_hut',
      composition: 'close_up',
      placement_hint: 'center',
      mood: 'tense',
      time_of_day: 'day',
      characters: [{ type: 'human', role: 'merchant', age: 'adult' }],
      props: [{ builder: 'bowl', args: { golden: false }, position: { x: 55, y: 0, z: 50 }, scale: 1.6 }],
    },
  },
  {
    imgName: 'jataka_the-golden-bowl_scene_3',
    assetId: 'ASSET_TODO:jataka-the-golden-bowl-scene-3',
    brief: {
      moment: 'The honest hawker (bodhisatta) kneels, offering his purse and wares for the golden bowl.',
      setting: 'village_hut',
      composition: 'two_shot',
      placement_hint: 'left_right_facing',
      mood: 'triumphant',
      time_of_day: 'day',
      characters: [
        { type: 'human', role: 'bodhisatta', age: 'adult' },
        { type: 'human', role: 'grandmother', age: 'elderly' },
      ],
      props: [
        { builder: 'bowl', args: { golden: true }, position: { x: 0, y: 0, z: 80 }, scale: 1.4 },
        { builder: 'hut', args: {}, position: { x: -260, y: 0, z: -300 }, scale: 1.1 },
      ],
    },
  },
];

async function main() {
  fs.mkdirSync(PILOT_OUT_DIR, { recursive: true });

  const browser = await puppeteer.launch({ headless: 'new' });
  const page = await browser.newPage();
  page.on('console', (msg) => console.log('[page]', msg.text()));
  page.on('pageerror', (err) => console.log('[pageerror]', err.message));
  await page.setViewport({ width: 1920, height: 1080 });
  await page.goto('file://' + path.join(__dirname, 'scene-renderer.html'));

  const results = [];
  for (const scene of SCENES) {
    const spec = composeScene(scene.brief, STORY_PALETTE);
    const dataUrl = await page.evaluate((s) => window.renderScene(s), spec);
    const base64 = dataUrl.replace(/^data:image\/png;base64,/, '');
    const pngBuffer = Buffer.from(base64, 'base64');

    // Write a copy into the pilot scratch dir for quick visual inspection,
    // and the real variant set into the actual served assets directory.
    fs.writeFileSync(path.join(PILOT_OUT_DIR, `${scene.imgName}.png`), pngBuffer);

    if (!allVariantsExist(scene.imgName, OUT_DIR)) {
      const variants = await writeVariants(pngBuffer, scene.imgName, OUT_DIR);
      console.log(`[render_pilot] wrote variants for ${scene.imgName}`, variants.dimensions);
      results.push({ imgName: scene.imgName, assetId: scene.assetId, ...variants });
    } else {
      console.log(`[render_pilot] variants already exist for ${scene.imgName}, skipping overwrite`);
    }
  }

  await browser.close();
  console.log(`[render_pilot] done: ${results.length} scene(s) rendered`);
}

main().catch((err) => {
  console.error('[render_pilot] failed:', err);
  process.exit(1);
});
