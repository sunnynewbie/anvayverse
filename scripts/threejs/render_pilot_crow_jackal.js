// Pilot driver for "The Flattered Crow and the Deceitful Jackal"
// (Jambu-Khadaka Jataka) - 3 hand-authored briefs grounded directly in the
// real narrative text. Stages to scripts/threejs/pilot-out/ only; does not
// touch public/assets/images/katha/variants/.
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer');
const { composeScene } = require('./scene-composer');
const { writeVariants } = require('./postprocess');

const PILOT_OUT_DIR = path.join(__dirname, 'pilot-out');

const STORY_PALETTE = [
  { name: 'Rose Apple Red', hex: '#C53030' },
  { name: 'Crow Black', hex: '#1A202C' },
  { name: 'Jackal Rust', hex: '#C05621' },
  { name: 'Branch Brown', hex: '#744210' },
];

// The crow perches up in the Jambu tree for every scene (a prop, elevated,
// rather than a ground-level "character") while the jackal stays below.
const CROW_IN_TREE = { builder: 'creature', args: { species: 'crow' }, position: { x: -20, y: 150, z: -40 } };
const TREE_PROP = { builder: 'tree', args: { scale: 1.6 }, position: { x: -20, y: 0, z: -60 } };

const SCENES = [
  {
    imgName: 'jataka_the-flattered-crow-and-the-deceitful-jackal_scene_1',
    assetId: 'ASSET_TODO:jataka-the-flattered-crow-and-the-deceitful-jackal-scene-1',
    brief: {
      moment: 'A crow sits on the branch of a Jambu tree eating sweet red rose-apples. A hungry jackal wanders beneath the tree, wanting the fruit but unable to climb.',
      setting: 'forest',
      composition: 'wide',
      placement_hint: 'right',
      mood: 'default',
      time_of_day: 'day',
      characters: [{ type: 'animal', species: 'jackal' }],
      props: [CROW_IN_TREE, TREE_PROP],
    },
  },
  {
    imgName: 'jataka_the-flattered-crow-and-the-deceitful-jackal_scene_2',
    assetId: 'ASSET_TODO:jataka-the-flattered-crow-and-the-deceitful-jackal-scene-2',
    brief: {
      moment: 'The jackal sings praises of the crow, calling him a noble bird with a voice like a nightingale and a form like a peacock. The crow, despite his harsh caw and black feathers, is completely blinded by vanity.',
      setting: 'forest',
      composition: 'wide',
      placement_hint: 'right',
      mood: 'tense',
      time_of_day: 'day',
      characters: [{ type: 'animal', species: 'jackal' }],
      props: [CROW_IN_TREE, TREE_PROP],
    },
  },
  {
    imgName: 'jataka_the-flattered-crow-and-the-deceitful-jackal_scene_3',
    assetId: 'ASSET_TODO:jataka-the-flattered-crow-and-the-deceitful-jackal-scene-3',
    brief: {
      moment: 'Thrilled by the compliments, the crow shakes the branch, dropping a cluster of the best rose-apples down to the jackal, who catches his easy meal.',
      setting: 'forest',
      composition: 'wide',
      placement_hint: 'right',
      mood: 'triumphant',
      time_of_day: 'day',
      characters: [{ type: 'animal', species: 'jackal' }],
      props: [CROW_IN_TREE, TREE_PROP],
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
    console.log(`[render_pilot_crow_jackal] wrote ${scene.imgName}`, variants.dimensions);
  }

  await browser.close();
  console.log(`[render_pilot_crow_jackal] done: ${SCENES.length} scene(s) rendered -> ${PILOT_OUT_DIR}`);
}

main().catch((err) => {
  console.error('[render_pilot_crow_jackal] failed:', err);
  process.exit(1);
});
