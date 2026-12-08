'use strict';
/* Renders proof scenes from small scene specs.  node render-scenes.js */
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer');
const esbuild = require('esbuild');
const sharp = require('sharp');
const { CAST } = require('./cast');
const { toSVG } = require('./paper');
const S = require('./sets');
const { writeVariants } = require('./variants');
// node render-scenes.js [specs.json]   default: the proof scenes in scenes.js
const specs = process.argv[2] ? path.resolve(process.argv[2]) : './scenes';
const SCENES = require(specs);

const OUT = path.join(__dirname, 'out', 'scenes');

const puppet = (id, opts, { parts, silhouette, rim } = {}) => {
  const c = CAST.find((x) => x.id === id);
  if (!c) throw new Error(`unknown character: ${id}`); // never drop an actor silently
  let pieces = c.build(opts);
  const scale = pieces.scale || 1;
  if (parts) pieces = pieces.filter((p) => parts.includes(p.name));
  let markup = toSVG(pieces, { rim: !silhouette && rim !== false });
  if (silhouette) markup = markup.replace(/(fill|stroke)="#[0-9A-Fa-f]{6}"/g, `$1="${silhouette}"`);
  return { markup, scale };
};
const setPiece = ([name, ...args]) => {
  if (!S[name]) throw new Error(`unknown set piece: ${name}`);
  return { markup: S.svg(S[name](...args)), scale: 1 };
};

(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const bundle = await esbuild.build({
    entryPoints: [path.join(__dirname, 'diorama-page.js')], bundle: true, write: false, format: 'iife',
    nodePaths: (process.env.NODE_PATH || '').split(path.delimiter).filter(Boolean),
  });
  const lqips = {};
  const browser = await puppeteer.launch({ headless: 'new', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const page = await browser.newPage();
  page.on('pageerror', (e) => console.error('page error:', e.message));
  try {
    await page.setContent('<!doctype html><meta charset="utf-8"><body></body>');
    await page.addScriptTag({ content: bundle.outputFiles[0].text });
    for (const scene of SCENES) {
      const items = [];
      for (const it of scene.items) {
        const made = it.who ? puppet(it.who, { mood: it.mood, pose: it.pose }, it) : setPiece(it.set);
        const box = await page.evaluate((markup) => {
          const ns = 'http://www.w3.org/2000/svg';
          const svg = document.createElementNS(ns, 'svg');
          const g = document.createElementNS(ns, 'g');
          g.innerHTML = markup;
          svg.appendChild(g);
          document.body.appendChild(svg);
          const b = g.getBBox();
          svg.remove();
          return [Math.floor(b.x - 10), Math.floor(b.y - 10), Math.ceil(b.width + 20), Math.ceil(b.height + 20)];
        }, made.markup);
        items.push({ ...it, markup: made.markup, box, scale: (it.scale || 1) * made.scale });
      }
      const { png, report } = await page.evaluate((spec) => window.renderScene(spec), { ...scene, items });
      const buffer = Buffer.from(png.split(',')[1], 'base64');
      for (const a of report) {
        if (a.left < 0 || a.right > 1 || a.top < 0 || a.bottom > 1) console.warn(`  check ${scene.id}: ${a.who} runs out of the frame`);
        if (a.main) console.log(`  ${scene.id}: main character ${a.who} is ${Math.round((a.bottom - a.top) * 100)}% of frame height`);
      }
      if (scene.asset) {
        const v = await writeVariants(buffer, scene.asset, OUT);
        const kb = Math.round(fs.statSync(v.fullWebpPath).size / 1024);
        lqips[scene.asset] = v.lqip;
        console.log(`wrote ${scene.asset} (full webp ${kb} KB)`);
      } else {
        const file = path.join(OUT, `${scene.id}.jpg`);
        await sharp(buffer).jpeg({ quality: 90 }).toFile(file);
        console.log('wrote', path.relative(__dirname, file));
      }
    }
    if (Object.keys(lqips).length) fs.writeFileSync(path.join(OUT, `lqip-${path.basename(specs, '.json')}.json`), JSON.stringify(lqips, null, 2));
  } finally {
    await browser.close();
  }
})();
