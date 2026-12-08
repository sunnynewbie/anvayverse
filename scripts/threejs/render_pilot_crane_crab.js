// Pilot driver for "The Crane and the Crab" (Baka Jataka) - 4 hand-authored
// briefs grounded directly in the real narrative text (see
// jataka-tales.segments.json). Stages to scripts/threejs/pilot-out/ only;
// does not touch public/assets/images/katha/variants/.
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer');
const { composeScene } = require('./scene-composer');
const { writeVariants } = require('./postprocess');

const PILOT_OUT_DIR = path.join(__dirname, 'pilot-out');

const STORY_PALETTE = [
  { name: 'Crane White', hex: '#F7FAFC' },
  { name: 'Muddy Pond', hex: '#744210' },
  { name: 'Crab Shell Crimson', hex: '#C53030' },
  { name: 'Sky Blue', hex: '#63B3ED' },
];

const SCENES = [
  {
    imgName: 'jataka_the-crane-and-the-crab-baka-jataka_scene_1',
    assetId: 'ASSET_TODO:jataka-the-crane-and-the-crab-baka-jataka-scene-1',
    brief: {
      moment: 'During a harsh drought the forest pond dries to mud. A crafty crane stands beside the shallow water, weeping crocodile tears, offering to carry the panicked fish to a deep lake that never dries up.',
      setting: 'pond',
      composition: 'animal_pair',
      placement_hint: 'left_right_facing',
      mood: 'tense',
      time_of_day: 'day',
      characters: [
        { type: 'animal', species: 'crane' },
        { type: 'animal', species: 'fish' },
      ],
    },
  },
  {
    imgName: 'jataka_the-crane-and-the-crab-baka-jataka_scene_2',
    assetId: 'ASSET_TODO:jataka-the-crane-and-the-crab-baka-jataka-scene-2',
    brief: {
      moment: 'Every day the crane flies off with a trusting passenger, lands upon a high tree, devours the fish, and scatters the bones across a jagged black rock below.',
      setting: 'forest',
      composition: 'animal_close_up',
      placement_hint: 'center',
      mood: 'somber',
      time_of_day: 'day',
      characters: [{ type: 'animal', species: 'crane' }],
      props: [
        { builder: 'rock', args: { scale: 1.6, rotationSeed: 1.1 }, position: { x: 0, y: 0, z: 40 } },
      ],
    },
  },
  {
    imgName: 'jataka_the-crane-and-the-crab-baka-jataka_scene_3',
    assetId: 'ASSET_TODO:jataka-the-crane-and-the-crab-baka-jataka-scene-3',
    brief: {
      moment: 'When all the fish are gone, the crane offers to carry the old crab too. Suspicious, the crab insists on holding the crane\'s neck with his strong pincers instead of riding in its beak. The greedy crane agrees, thinking only of crab meat.',
      setting: 'pond',
      composition: 'animal_pair',
      placement_hint: 'left_right_facing',
      mood: 'tense',
      time_of_day: 'day',
      characters: [
        { type: 'animal', species: 'crane' },
        { type: 'animal', species: 'crab' },
      ],
    },
  },
  {
    imgName: 'jataka_the-crane-and-the-crab-baka-jataka_scene_4',
    assetId: 'ASSET_TODO:jataka-the-crane-and-the-crab-baka-jataka-scene-4',
    brief: {
      moment: 'Spotting the grisly bone heap, the crab realizes the truth and tightens his pincers around the crane\'s throat, forcing the traitor back down to the muddy pond bank.',
      setting: 'pond',
      composition: 'animal_pair',
      placement_hint: 'center',
      mood: 'triumphant',
      time_of_day: 'day',
      characters: [],
      props: [
        { builder: 'creature', args: { species: 'crane' }, position: { x: 0, y: 0, z: 0 } },
        { builder: 'creature', args: { species: 'crab' }, position: { x: 10, y: 34, z: 14 }, scale: 0.7 },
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

  for (const scene of SCENES) {
    const spec = composeScene(scene.brief, STORY_PALETTE);
    const dataUrl = await page.evaluate((s) => window.renderScene(s), spec);
    const base64 = dataUrl.replace(/^data:image\/png;base64,/, '');
    const pngBuffer = Buffer.from(base64, 'base64');

    fs.writeFileSync(path.join(PILOT_OUT_DIR, `${scene.imgName}.png`), pngBuffer);
    const variants = await writeVariants(pngBuffer, scene.imgName, PILOT_OUT_DIR);
    console.log(`[render_pilot_crane_crab] wrote ${scene.imgName}`, variants.dimensions);
  }

  await browser.close();
  console.log(`[render_pilot_crane_crab] done: ${SCENES.length} scene(s) rendered -> ${PILOT_OUT_DIR}`);
}

main().catch((err) => {
  console.error('[render_pilot_crane_crab] failed:', err);
  process.exit(1);
});
