// Pilot driver for "The Cloud Horse and the Demon Isle" (Valahassa Jataka) -
// 4 hand-authored briefs grounded directly in the real narrative text (see
// jataka-tales.segments.json). Stages to scripts/threejs/pilot-out/ only;
// does not touch public/assets/images/katha/variants/.
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer');
const { composeScene } = require('./scene-composer');
const { writeVariants } = require('./postprocess');

const PILOT_OUT_DIR = path.join(__dirname, 'pilot-out');

const STORY_PALETTE = [
  { name: 'Cloud White', hex: '#F7FAFC' },
  { name: 'Island Turquoise', hex: '#319795' },
  { name: 'Demon Coral', hex: '#E53E3E' },
  { name: 'Ocean Deep', hex: '#1A365D' },
];

const SCENES = [
  {
    imgName: 'jataka_the-cloud-horse-and-the-demon-isle_scene_1',
    assetId: 'ASSET_TODO:jataka-the-cloud-horse-and-the-demon-isle-scene-1',
    brief: {
      moment: 'Five hundred shipwrecked merchants are welcomed on the island by female Yakkhas disguised as beautiful women, offering food, music and marriage - secretly plotting to eat the men once they grow fat.',
      setting: 'ocean',
      composition: 'two_shot',
      placement_hint: 'left_right_facing',
      mood: 'joyful',
      time_of_day: 'day',
      characters: [
        { type: 'human', role: 'merchant', age: 'adult' },
        { type: 'human', role: 'demoness', age: 'adult' },
      ],
    },
  },
  {
    imgName: 'jataka_the-cloud-horse-and-the-demon-isle_scene_2',
    assetId: 'ASSET_TODO:jataka-the-cloud-horse-and-the-demon-isle-scene-2',
    brief: {
      moment: 'The merchant leader discovers human bones hidden in the women\'s palace and realizes their true nature. He warns his men they must escape.',
      setting: 'palace',
      composition: 'close_up',
      placement_hint: 'center',
      mood: 'tense',
      time_of_day: 'night',
      characters: [{ type: 'human', role: 'merchant', age: 'adult' }],
    },
  },
  {
    imgName: 'jataka_the-cloud-horse-and-the-demon-isle_scene_3',
    assetId: 'ASSET_TODO:jataka-the-cloud-horse-and-the-demon-isle-scene-3',
    brief: {
      moment: 'A magnificent flying white horse, the Cloud Horse, soars over the island, announcing he will carry anyone to safety. Two hundred and fifty men, seduced by the demons\' comforts, refuse to believe the danger and choose to stay.',
      setting: 'ocean',
      composition: 'wide',
      placement_hint: 'left',
      mood: 'tense',
      time_of_day: 'day',
      characters: [{ type: 'human', role: 'merchant', age: 'adult' }],
      props: [
        // Close and high in frame (not just elevated) so it unmistakably
        // reads as flying overhead rather than a distant animal on the
        // ground - the earlier far/small placement blended into the
        // horizon instead of reading as "in the sky".
        { builder: 'creature', args: { species: 'horse' }, position: { x: 60, y: 190, z: 80 }, rotationY: Math.PI },
      ],
    },
  },
  {
    imgName: 'jataka_the-cloud-horse-and-the-demon-isle_scene_4',
    assetId: 'ASSET_TODO:jataka-the-cloud-horse-and-the-demon-isle-scene-4',
    brief: {
      moment: 'The wise leader and the remaining men climb onto the horse\'s back and cling to its tail, flying safely back to their homes over the open sea.',
      setting: 'ocean',
      composition: 'wide',
      placement_hint: 'center',
      mood: 'triumphant',
      time_of_day: 'dawn',
      characters: [],
      props: [
        { builder: 'creature', args: { species: 'horse' }, position: { x: -70, y: 120, z: -60 } },
        // Offset sideways from the horse (not stacked at the same x/z) so
        // the two don't visually merge into one silhouette in projection -
        // positioned low and behind, suggesting clinging to its tail
        // mid-flight (no rider-attachment rig exists yet, so proximity +
        // matched elevation stands in for it).
        { builder: 'person', args: { role: 'merchant', age: 'adult' }, position: { x: 60, y: 75, z: 20 }, scale: 0.55 },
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
    console.log(`[render_pilot_cloud_horse] wrote ${scene.imgName}`, variants.dimensions);
  }

  await browser.close();
  console.log(`[render_pilot_cloud_horse] done: ${SCENES.length} scene(s) rendered -> ${PILOT_OUT_DIR}`);
}

main().catch((err) => {
  console.error('[render_pilot_cloud_horse] failed:', err);
  process.exit(1);
});
