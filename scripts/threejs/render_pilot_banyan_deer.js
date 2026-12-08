// Pilot driver for "The Banyan Deer" (Nigrodhamiga Jataka) - 5 hand-authored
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
  { name: 'Golden Deer Hide', hex: '#ECC94B' },
  { name: 'Royal Maroon', hex: '#702459' },
  { name: 'Forest Emerald', hex: '#276749' },
  { name: 'Canopy Shadow', hex: '#1C4532' },
];

const SCENES = [
  {
    imgName: 'jataka_the-banyan-deer_scene_1',
    assetId: 'ASSET_TODO:jataka-the-banyan-deer-scene-1',
    brief: {
      moment: 'The King of Benares forces citizens to drive wild deer herds into the royal park for daily hunts. Two herds are trapped inside - the Banyan deer, led by a golden-antlered King, and the Branch herd. Panic and slaughter throughout the groves.',
      setting: 'forest',
      composition: 'wide',
      placement_hint: 'left',
      mood: 'tense',
      time_of_day: 'day',
      characters: [
        { type: 'human', role: 'king', age: 'adult' },
        { type: 'animal', species: 'deer' },
        { type: 'animal', species: 'golden_deer' },
      ],
    },
  },
  {
    imgName: 'jataka_the-banyan-deer_scene_2',
    assetId: 'ASSET_TODO:jataka-the-banyan-deer-scene-2',
    brief: {
      moment: 'The Banyan Deer King approaches the human king with dignified nobility, proposing a covenant: one deer chosen by daily lottery will present itself at the executioner\'s block each morning, sparing the rest.',
      setting: 'forest',
      composition: 'two_shot',
      placement_hint: 'left_right_facing',
      mood: 'default',
      time_of_day: 'day',
      characters: [
        { type: 'animal', species: 'golden_deer' },
        { type: 'human', role: 'king', age: 'adult' },
      ],
    },
  },
  {
    imgName: 'jataka_the-banyan-deer_scene_3',
    assetId: 'ASSET_TODO:jataka-the-banyan-deer-scene-3',
    brief: {
      moment: 'The lot falls on a pregnant doe of the Branch herd. Desperate, she begs her own herd king to delay her turn until after birth; he refuses. Weeping, she flees to the Banyan Deer King for sanctuary.',
      setting: 'forest',
      composition: 'animal_pair',
      placement_hint: 'left_right_facing',
      mood: 'somber',
      time_of_day: 'day',
      characters: [
        { type: 'animal', species: 'deer' },
        { type: 'animal', species: 'golden_deer' },
      ],
    },
  },
  {
    imgName: 'jataka_the-banyan-deer_scene_4',
    assetId: 'ASSET_TODO:jataka-the-banyan-deer-scene-4',
    brief: {
      moment: 'Resolving that no mother should die for two lives, the Banyan Deer King walks serenely to the execution block and lays his own golden neck upon it. The royal cook drops his cleaver in disbelief.',
      setting: 'forest',
      composition: 'animal_close_up',
      placement_hint: 'center',
      mood: 'somber',
      time_of_day: 'day',
      characters: [{ type: 'animal', species: 'golden_deer' }],
      props: [
        // Flattened rock stands in for the low wooden execution block.
        { builder: 'rock', args: { scale: 1.3, rotationSeed: 0.3 }, position: { x: 0, y: 0, z: -25 } },
      ],
    },
  },
  {
    imgName: 'jataka_the-banyan-deer_scene_5',
    assetId: 'ASSET_TODO:jataka-the-banyan-deer-scene-5',
    brief: {
      moment: 'The King of Benares hurries to the grove and falls to his knees in wonder before the golden deer king. Deeply humbled, he weeps and proclaims sanctuary for all beasts and birds of his realm.',
      setting: 'forest',
      composition: 'two_shot',
      placement_hint: 'left_right_facing',
      mood: 'triumphant',
      time_of_day: 'dawn',
      characters: [
        { type: 'human', role: 'king', age: 'adult' },
        { type: 'animal', species: 'golden_deer' },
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
    console.log(`[render_pilot_banyan_deer] wrote ${scene.imgName}`, variants.dimensions);
  }

  await browser.close();
  console.log(`[render_pilot_banyan_deer] done: ${SCENES.length} scene(s) rendered -> ${PILOT_OUT_DIR}`);
}

main().catch((err) => {
  console.error('[render_pilot_banyan_deer] failed:', err);
  process.exit(1);
});
