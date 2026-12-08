// Converts a raw PNG (from Puppeteer's canvas.toDataURL capture) into the exact
// variant set the existing pipeline produces: _full.webp, _full.jpg, _thumb.webp,
// and a 24x14 base64 LQIP - same conventions as make_lqip_data_uri() / main() in
// scripts/generate_jataka_scenes.py, so no client/schema changes are needed.
const fs = require('fs');
const path = require('path');
const sharp = require('sharp');

const THUMB_W = 480;
const THUMB_H = 270;
const LQIP_W = 24;
const LQIP_H = 14;

async function writeVariants(pngBuffer, imgName, outDir) {
  const fullWebpPath = path.join(outDir, `${imgName}_full.webp`);
  const fullJpgPath = path.join(outDir, `${imgName}_full.jpg`);
  const thumbWebpPath = path.join(outDir, `${imgName}_thumb.webp`);

  const meta = await sharp(pngBuffer).metadata();

  await sharp(pngBuffer).webp({ quality: 86 }).toFile(fullWebpPath);
  await sharp(pngBuffer).jpeg({ quality: 88, mozjpeg: true }).toFile(fullJpgPath);
  await sharp(pngBuffer).resize(THUMB_W, THUMB_H).webp({ quality: 82 }).toFile(thumbWebpPath);

  const lqipBuffer = await sharp(pngBuffer)
    .resize(LQIP_W, LQIP_H)
    .webp({ quality: 50 })
    .toBuffer();
  const lqip = `data:image/webp;base64,${lqipBuffer.toString('base64')}`;

  return {
    fullWebpPath,
    fullJpgPath,
    thumbWebpPath,
    lqip,
    dimensions: { width: meta.width, height: meta.height },
  };
}

function allVariantsExist(imgName, outDir) {
  return (
    fs.existsSync(path.join(outDir, `${imgName}_full.webp`)) &&
    fs.existsSync(path.join(outDir, `${imgName}_full.jpg`)) &&
    fs.existsSync(path.join(outDir, `${imgName}_thumb.webp`))
  );
}

module.exports = { writeVariants, allVariantsExist };
