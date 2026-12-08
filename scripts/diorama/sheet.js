// node scripts/diorama/sheet.js story.json... (from the repo root) -> out/scenes/batch-sheet.jpg, one row per story
const sharp = require('sharp');
const fs = require('fs');
(async () => {
  const files = process.argv.slice(2), W = 640, H = 360, layers = [];
  const cols = Math.max(...files.map((f) => JSON.parse(fs.readFileSync(f)).length));
  for (let r = 0; r < files.length; r++) {
    const scenes = JSON.parse(fs.readFileSync(files[r]));
    for (let c = 0; c < scenes.length; c++) layers.push({ input: await sharp(`scripts/diorama/out/scenes/${scenes[c].asset}_full.jpg`).resize(W, H).toBuffer(), left: c * (W + 8), top: r * (H + 8) });
  }
  await sharp({ create: { width: cols * (W + 8) - 8, height: files.length * (H + 8) - 8, channels: 3, background: '#F6EEE1' } }).composite(layers).jpeg({ quality: 90 }).toFile('scripts/diorama/out/scenes/batch-sheet.jpg');
})();
