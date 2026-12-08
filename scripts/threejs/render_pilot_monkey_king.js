// Pilot driver for "The Great Monkey King" (Mahakapi Jataka) - 5
// hand-authored briefs grounded directly in the real narrative text. Stages
// to scripts/threejs/pilot-out/ only; does not touch
// public/assets/images/katha/variants/.
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer');
const { composeScene } = require('./scene-composer');
const { writeVariants } = require('./postprocess');

const PILOT_OUT_DIR = path.join(__dirname, 'pilot-out');

const STORY_PALETTE = [
  { name: 'Mango Orange', hex: '#DD6B20' },
  { name: 'Jungle Green', hex: '#2F855A' },
  { name: 'River Rapid Blue', hex: '#3182CE' },
  { name: 'Tree Bark Brown', hex: '#744210' },
];

const SCENES = [
  {
    imgName: 'jataka_the-great-monkey-king_scene_1',
    assetId: 'ASSET_TODO:jataka-the-great-monkey-king-scene-1',
    brief: {
      moment: 'High on the forested banks of the holy Ganges, a troop of monkeys makes its home in a colossal wild mango tree, led by their noble Monkey King, who commands that no ripe fruit be let to drop into the river.',
      setting: 'river',
      composition: 'wide',
      placement_hint: 'right',
      mood: 'peaceful',
      time_of_day: 'day',
      characters: [
        { type: 'animal', species: 'monkey' },
        { type: 'animal', species: 'monkey' },
      ],
      props: [{ builder: 'tree', args: { scale: 1.8 }, position: { x: -40, y: 0, z: -80 } }],
    },
  },
  {
    imgName: 'jataka_the-great-monkey-king_scene_2',
    assetId: 'ASSET_TODO:jataka-the-great-monkey-king-scene-2',
    brief: {
      moment: 'A fallen mango floats into the royal fishing nets of the King of Benares. Enchanted by its celestial flavor, the human king sails upriver with his archers, completely surrounding the tree by nightfall to slaughter the monkeys at dawn.',
      setting: 'river',
      composition: 'medium',
      placement_hint: 'center',
      mood: 'tense',
      time_of_day: 'night',
      characters: [{ type: 'human', role: 'king', age: 'adult' }],
    },
  },
  {
    imgName: 'jataka_the-great-monkey-king_scene_3',
    assetId: 'ASSET_TODO:jataka-the-great-monkey-king-scene-3',
    brief: {
      moment: 'Hearing his troop weeping in terror, the Monkey King bounds across the river, ties a bamboo cane from the cliff to his own ankle, and finding it short by a span, grips the mango tree\'s branch with his hands - making his own stretched body the bridge.',
      setting: 'river',
      composition: 'animal_close_up',
      placement_hint: 'center',
      mood: 'tense',
      time_of_day: 'night',
      characters: [{ type: 'animal', species: 'monkey' }],
    },
  },
  {
    imgName: 'jataka_the-great-monkey-king_scene_4',
    assetId: 'ASSET_TODO:jataka-the-great-monkey-king-scene-4',
    brief: {
      moment: 'One by one, the troop crosses the Monkey King\'s trembling body to safety. But the last, his jealous cousin Devadatta, leaps with savage force onto the Monkey King\'s spine, breaking it, before escaping.',
      setting: 'river',
      composition: 'animal_pair',
      placement_hint: 'left_right_facing',
      mood: 'somber',
      time_of_day: 'night',
      characters: [
        { type: 'animal', species: 'monkey' },
        { type: 'animal', species: 'monkey' },
      ],
    },
  },
  {
    imgName: 'jataka_the-great-monkey-king_scene_5',
    assetId: 'ASSET_TODO:jataka-the-great-monkey-king-scene-5',
    brief: {
      moment: 'The King of Benares, watching in awe, orders a silk sheet spread below and gently lowers the wounded hero, weeping as he asks what the Monkey King is to his subjects. "I am their king," the Bodhisatta smiles, before passing into bliss after sublime counsel on just governance.',
      setting: 'river',
      composition: 'two_shot',
      placement_hint: 'left_right_facing',
      mood: 'somber',
      time_of_day: 'dawn',
      characters: [
        { type: 'human', role: 'king', age: 'adult' },
        { type: 'animal', species: 'monkey' },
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
    console.log(`[render_pilot_monkey_king] wrote ${scene.imgName}`, variants.dimensions);
  }

  await browser.close();
  console.log(`[render_pilot_monkey_king] done: ${SCENES.length} scene(s) rendered -> ${PILOT_OUT_DIR}`);
}

main().catch((err) => {
  console.error('[render_pilot_monkey_king] failed:', err);
  process.exit(1);
});
