// Pilot driver for "The Royal Elephant and the Stray Dog" (Abhinha Jataka) -
// 4 hand-authored briefs grounded directly in the real narrative text (see
// jataka-tales.segments.json), replacing the rejected heuristic-generated
// version of this story. Stages to scripts/threejs/pilot-out/ only; does not
// touch public/assets/images/katha/variants/.
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer');
const { composeScene } = require('./scene-composer');
const { writeVariants } = require('./postprocess');

const PILOT_OUT_DIR = path.join(__dirname, 'pilot-out');

const STORY_PALETTE = [
  { name: 'Elephant Slate', hex: '#718096' },
  { name: 'Dog Fur Ochre', hex: '#B7791F' },
  { name: 'Royal Stable Crimson', hex: '#9B2C2C' },
  { name: 'Rice White', hex: '#F7FAFC' },
];

const SCENES = [
  {
    imgName: 'jataka_the-royal-elephant-and-the-stray-dog_scene_1',
    assetId: 'ASSET_TODO:jataka-the-royal-elephant-and-the-stray-dog-scene-1',
    brief: {
      moment: 'A stray dog lingers near the royal elephant stables, eating dropped rice. He and the state elephant become inseparable friends, playing daily - the dog even swings on the elephant\'s trunk.',
      setting: 'stable',
      composition: 'animal_pair',
      placement_hint: 'left_right_facing',
      mood: 'joyful',
      time_of_day: 'day',
      characters: [
        { type: 'animal', species: 'elephant' },
        { type: 'animal', species: 'dog' },
      ],
    },
  },
  {
    imgName: 'jataka_the-royal-elephant-and-the-stray-dog_scene_2',
    assetId: 'ASSET_TODO:jataka-the-royal-elephant-and-the-stray-dog-scene-2',
    brief: {
      moment: 'A villager buys the dog from the elephant keeper. Without his friend, the elephant becomes deeply depressed, refusing all food and water.',
      setting: 'stable',
      composition: 'animal_pair',
      placement_hint: 'center',
      mood: 'somber',
      time_of_day: 'day',
      characters: [{ type: 'animal', species: 'elephant' }],
    },
  },
  {
    imgName: 'jataka_the-royal-elephant-and-the-stray-dog_scene_3',
    assetId: 'ASSET_TODO:jataka-the-royal-elephant-and-the-stray-dog-scene-3',
    brief: {
      moment: 'The King sends his wise minister, the Bodhisatta, to investigate. Finding no physical illness, the minister deduces the elephant is suffering from a broken heart over a lost companion.',
      setting: 'stable',
      composition: 'animal_pair',
      placement_hint: 'left_right_facing',
      mood: 'somber',
      time_of_day: 'day',
      characters: [
        { type: 'animal', species: 'elephant' },
        { type: 'human', role: 'bodhisatta', age: 'adult' },
      ],
    },
  },
  {
    imgName: 'jataka_the-royal-elephant-and-the-stray-dog_scene_4',
    assetId: 'ASSET_TODO:jataka-the-royal-elephant-and-the-stray-dog-scene-4',
    brief: {
      moment: 'The King orders the dog returned. As the dog runs back into the stable, the elephant embraces him with his trunk, sheds tears of joy, and finally begins to eat.',
      setting: 'stable',
      composition: 'animal_pair',
      placement_hint: 'center',
      mood: 'triumphant',
      time_of_day: 'day',
      // The dog is placed as an explicit prop right at the elephant's trunk
      // (which hangs forward/down from the head) instead of the default
      // left_right_facing spacing, which put them too far apart to read as
      // a reunion embrace (identical framing to scene 1's "just met" beat).
      characters: [{ type: 'animal', species: 'elephant' }],
      props: [
        {
          builder: 'creature',
          args: { species: 'dog' },
          position: { x: 75, y: 0, z: 95 },
          rotationY: -Math.PI / 2,
        },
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
    console.log(`[render_pilot_elephant] wrote ${scene.imgName}`, variants.dimensions);
  }

  await browser.close();
  console.log(`[render_pilot_elephant] done: ${SCENES.length} scene(s) rendered -> ${PILOT_OUT_DIR}`);
}

main().catch((err) => {
  console.error('[render_pilot_elephant] failed:', err);
  process.exit(1);
});
