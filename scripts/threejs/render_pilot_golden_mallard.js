// Pilot driver for "The Golden Mallard" (Suvannahamsa Jataka) - 4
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
  { name: 'Feather Gold', hex: '#D69E2E' },
  { name: 'Crane White', hex: '#E2E8F0' },
  { name: 'Woven Brown', hex: '#8B4513' },
  { name: 'Village Terracotta', hex: '#DD6B20' },
];

// Roles reused: "grandmother" for the widowed mother, "granddaughter" for
// the daughters - the role library has no dedicated mother/daughter
// costume, and these are the closest existing fit (adult woman / younger
// woman, both already flagged longHair).
const SCENES = [
  {
    imgName: 'jataka_the-golden-mallard_scene_1',
    assetId: 'ASSET_TODO:jataka-the-golden-mallard-scene-1',
    brief: {
      moment: 'A wealthy brahmin, reborn as a golden-feathered goose, looks down from the skies and sees his former wife and daughters living in bitter destitution, working as menial laborers for a meager cup of rice.',
      setting: 'village_hut',
      composition: 'wide',
      placement_hint: 'left_right_facing',
      mood: 'somber',
      time_of_day: 'day',
      characters: [
        { type: 'human', role: 'grandmother', age: 'adult' },
        { type: 'human', role: 'granddaughter', age: 'child' },
      ],
      props: [
        { builder: 'creature', args: { species: 'golden_goose' }, position: { x: 0, y: 180, z: 60 } },
      ],
    },
  },
  {
    imgName: 'jataka_the-golden-mallard_scene_2',
    assetId: 'ASSET_TODO:jataka-the-golden-mallard-scene-2',
    brief: {
      moment: 'Moved by compassion, the golden bird flies into their courtyard, speaks in a human tongue, and plucks one shining golden feather to give them before flying away - lifting them from poverty.',
      setting: 'village_hut',
      composition: 'animal_pair',
      placement_hint: 'left_right_facing',
      mood: 'joyful',
      time_of_day: 'day',
      characters: [
        { type: 'human', role: 'grandmother', age: 'adult' },
        { type: 'animal', species: 'golden_goose' },
      ],
    },
  },
  {
    imgName: 'jataka_the-golden-mallard_scene_3',
    assetId: 'ASSET_TODO:jataka-the-golden-mallard-scene-3',
    brief: {
      moment: 'With every visit their home grows wealthier, but the mother grows insatiably greedy, plotting with hidden cords to seize the bird and pluck all his feathers at once. Her daughters plead against such cruelty.',
      setting: 'village_hut',
      composition: 'two_shot',
      placement_hint: 'left_right_facing',
      mood: 'tense',
      time_of_day: 'night',
      characters: [
        { type: 'human', role: 'grandmother', age: 'adult' },
        { type: 'human', role: 'granddaughter', age: 'child' },
      ],
    },
  },
  {
    imgName: 'jataka_the-golden-mallard_scene_4',
    assetId: 'ASSET_TODO:jataka-the-golden-mallard-scene-4',
    brief: {
      moment: 'When the friendly goose lands, the woman seizes him by the neck and plucks every feather. Torn out against his will, the feathers turn to coarse worthless white quills, and the betrayed bird will fly away forever once they regrow.',
      setting: 'village_hut',
      composition: 'animal_pair',
      placement_hint: 'left_right_facing',
      mood: 'somber',
      time_of_day: 'day',
      characters: [
        { type: 'human', role: 'grandmother', age: 'adult' },
        { type: 'animal', species: 'golden_goose' },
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
    console.log(`[render_pilot_golden_mallard] wrote ${scene.imgName}`, variants.dimensions);
  }

  await browser.close();
  console.log(`[render_pilot_golden_mallard] done: ${SCENES.length} scene(s) rendered -> ${PILOT_OUT_DIR}`);
}

main().catch((err) => {
  console.error('[render_pilot_golden_mallard] failed:', err);
  process.exit(1);
});
