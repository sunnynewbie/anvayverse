// Pilot driver for "The Donkey in the Lion's Skin" (Sihacamma Jataka) - 3
// hand-authored briefs grounded directly in the real narrative text (see
// jataka-tales.segments.json). Stages to scripts/threejs/pilot-out/ only;
// does not touch public/assets/images/katha/variants/.
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer');
const { composeScene } = require('./scene-composer');
const { writeVariants } = require('./postprocess');

const PILOT_OUT_DIR = path.join(__dirname, 'pilot-out');

const STORY_PALETTE = [
  { name: 'Barley Gold', hex: '#ECC94B' },
  { name: 'Lion Mane Ochre', hex: '#D69E2E' },
  { name: 'Donkey Slate', hex: '#718096' },
  { name: 'Village Dust', hex: '#C05621' },
];

const SCENES = [
  {
    imgName: 'jataka_the-donkey-in-the-lions-skin_scene_1',
    assetId: 'ASSET_TODO:jataka-the-donkey-in-the-lions-skin-scene-1',
    brief: {
      moment: 'A hawker travels with a tired donkey carrying his packs. To save on fodder, the cunning merchant drapes a dried lion\'s pelt over the donkey and turns him loose into the villagers\' lush barley fields at nightfall.',
      setting: 'village_hut',
      composition: 'animal_pair',
      placement_hint: 'left_right_facing',
      mood: 'tense',
      time_of_day: 'night',
      characters: [
        { type: 'human', role: 'hawker', age: 'adult' },
        { type: 'animal', species: 'donkey' },
      ],
    },
  },
  {
    imgName: 'jataka_the-donkey-in-the-lions-skin_scene_2',
    assetId: 'ASSET_TODO:jataka-the-donkey-in-the-lions-skin-scene-2',
    brief: {
      moment: 'Seeing their crops destroyed night after night, the farmers band together with wooden clubs and flaming torches, shouting war cries to drive the supposed beast of prey away.',
      setting: 'village_hut',
      composition: 'wide',
      placement_hint: 'left_right_facing',
      mood: 'tense',
      time_of_day: 'night',
      characters: [
        { type: 'human', role: 'hawker', age: 'adult' },
        { type: 'animal', species: 'donkey' },
      ],
    },
  },
  {
    imgName: 'jataka_the-donkey-in-the-lions-skin_scene_3',
    assetId: 'ASSET_TODO:jataka-the-donkey-in-the-lions-skin-scene-3',
    brief: {
      moment: 'Terrified by the drums and shouting, the donkey loses composure and lets out an unmistakable bray. The villagers burst into laughter, throw off their fear, and beat the imposter soundly, while a wise farmer looks on.',
      setting: 'village_hut',
      composition: 'wide',
      placement_hint: 'left_right_facing',
      mood: 'triumphant',
      time_of_day: 'dawn',
      characters: [
        { type: 'animal', species: 'donkey' },
        { type: 'human', role: 'bodhisatta', age: 'elderly' },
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
    console.log(`[render_pilot_donkey_lion] wrote ${scene.imgName}`, variants.dimensions);
  }

  await browser.close();
  console.log(`[render_pilot_donkey_lion] done: ${SCENES.length} scene(s) rendered -> ${PILOT_OUT_DIR}`);
}

main().catch((err) => {
  console.error('[render_pilot_donkey_lion] failed:', err);
  process.exit(1);
});
