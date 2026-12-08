'use strict';
/*
 * Draws every puppet into contact sheets (PNG) and exports one SVG + puppet.json each.
 *   node render-sheets.js                 all groups + export
 *   node render-sheets.js --only lion,crow   just these, large, with moods and poses
 */
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer');
const { CAST } = require('./cast');
const { toSVG } = require('./paper');

const OUT = path.join(__dirname, 'out');
const args = process.argv.slice(2);
const only = args.includes('--only') ? args[args.indexOf('--only') + 1].split(',') : null;

const MOODS = ['neutral', 'happy', 'scared', 'angry', 'sly', 'sad'];
const POSES = {
  mammals: ['stand', 'sit', 'bow', 'walk', 'run', 'howl'],
  birds: ['stand', 'fly'],
  people: ['stand', 'namaste', 'speak', 'bow', 'cheer', 'kneel'],
  'divine-supernatural': ['stand', 'namaste', 'speak', 'bow', 'cheer'],
};

const group = (pieces) => {
  const k = pieces.scale || 1;
  return `<g transform="scale(${k})">${toSVG(pieces)}</g>`;
};

function sheetHTML(title, cells, cols, cellW, cellH) {
  return `<!doctype html><meta charset="utf-8"><style>
  body{margin:0;background:#EFE4CF;font:14px/1.3 'Segoe UI',sans-serif;color:#2A1E14;width:${cols * cellW + 32}px}
  h1{margin:0;padding:16px 16px 4px;font:600 26px Georgia,serif}
  .g{display:grid;grid-template-columns:repeat(${cols},${cellW}px);padding:8px 16px 16px}
  .c{width:${cellW}px;height:${cellH}px;position:relative;text-align:center}
  .c b{position:absolute;left:4px;right:4px;bottom:20px;font-weight:600}
  .c i{position:absolute;left:4px;right:4px;bottom:4px;font-style:normal;font-size:12px;color:#7A6650}
  svg{position:absolute;left:0;top:0}
  </style><h1>${title}</h1><div class="g">${cells.join('')}</div>`;
}

const cell = (inner, label, sub) => `<div class="c">${inner}<b>${label}</b><i>${sub || ''}</i></div>`;

/** Place a puppet in a cell, scaled by its real bounding box (measured in the page). */
const slot = (markup, w, h) => `<svg class="fit" width="${w}" height="${h - 42}"><g>${markup}</g></svg>`;

async function fit(page) {
  await page.evaluate(() => {
    for (const svg of document.querySelectorAll('svg.fit')) {
      const g = svg.firstElementChild;
      const b = g.getBBox();
      const W = svg.width.baseVal.value;
      const H = svg.height.baseVal.value;
      // one shared scale keeps relative sizes honest, shrinking only what would overflow
      const k = Math.min(1, (W - 16) / b.width, (H - 12) / b.height);
      g.setAttribute('transform', `translate(${W / 2 - (b.x + b.width / 2) * k} ${H - 4 - (b.y + b.height) * k}) scale(${k})`);
    }
  });
}

async function shoot(page, file, html) {
  await page.setContent(html, { waitUntil: 'load' });
  await fit(page);
  const size = await page.evaluate(() => ({ w: document.body.scrollWidth, h: document.body.scrollHeight }));
  await page.setViewport({ width: size.w, height: size.h });
  await page.screenshot({ path: file });
  console.log('wrote', path.relative(__dirname, file));
}

async function exportPuppets(page) {
  const dir = path.join(OUT, 'puppets');
  fs.mkdirSync(dir, { recursive: true });
  const index = [];
  for (const c of CAST) {
    const pieces = c.build();
    await page.setContent(`<svg id="s" width="800" height="800"><g id="g">${group(pieces)}</g></svg>`);
    const box = await page.evaluate(() => {
      const b = document.getElementById('g').getBBox();
      return [Math.floor(b.x - 8), Math.floor(b.y - 8), Math.ceil(b.width + 16), Math.ceil(b.height + 16)];
    });
    const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${box.join(' ')}" width="${box[2]}" height="${box[3]}">${group(pieces)}</svg>`;
    fs.writeFileSync(path.join(dir, `${c.id}.svg`), svg);
    const json = {
      id: c.id,
      name: c.name,
      group: c.group,
      note: c.note || undefined,
      viewBox: box,
      scale: pieces.scale || 1,
      poses: POSES[c.group] || ['stand'],
      moods: MOODS,
      parts: pieces.map((p) => ({ name: p.name, pivot: p.pivot })),
    };
    fs.writeFileSync(path.join(dir, `${c.id}.puppet.json`), JSON.stringify(json, null, 2));
    index.push({ id: c.id, name: c.name, group: c.group });
  }
  fs.writeFileSync(path.join(dir, 'index.json'), JSON.stringify(index, null, 2));
  console.log(`exported ${CAST.length} puppets to out/puppets`);
}

(async () => {
  fs.mkdirSync(path.join(OUT, 'sheets'), { recursive: true });
  const browser = await puppeteer.launch({ headless: 'new' });
  const page = await browser.newPage();
  await page.setViewport({ width: 1400, height: 900 });
  try {
    if (only) {
      for (const c of CAST.filter((x) => only.includes(x.id))) {
        const cells = MOODS.map((mood) => cell(slot(group(c.build({ mood })), 340, 320), mood, c.name));
        for (const pose of (POSES[c.group] || []).slice(1)) cells.push(cell(slot(group(c.build({ pose })), 340, 320), pose, c.name));
        await shoot(page, path.join(OUT, 'sheets', `detail-${c.id}.png`), sheetHTML(c.name, cells, 4, 340, 320));
      }
      return;
    }
    const groups = [...new Set(CAST.map((c) => c.group))];
    for (const g of groups) {
      const list = CAST.filter((c) => c.group === g);
      const cells = list.map((c) => cell(slot(group(c.build()), 260, 290), c.name, c.note || c.id));
      await shoot(page, path.join(OUT, 'sheets', `${g}.png`), sheetHTML(`${g} (${list.length})`, cells, 6, 260, 290));
    }
    await exportPuppets(page);
  } finally {
    await browser.close();
  }
})();
