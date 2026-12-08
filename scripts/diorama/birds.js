'use strict';
const { blob, poly, tube, oval, dot, line, piece, eye, lidFor, shade, INK } = require('./paper');

const BASE = {
  rx: 38, ry: 26, tilt: -14, leg: 24, neck: 16, neckAngle: 62, neckW: 20, head: 16,
  beak: 'cone', beakLen: 16, tail: 'wedge', tailLen: 34, coat: '#8A6A4C', wing: null,
  belly: null, headColor: null, beakColor: '#E39A2D', legColor: '#C9742B', features: [],
};

function beak(o, x, y, h) {
  const L = o.beakLen;
  const c = o.beakColor;
  const low = shade(c, -0.22);
  const p = (name, mass, detail) => piece(name, mass, detail, { outline: 1.8 });
  switch (o.beak) {
    case 'long':
      return p('beak', poly([[x, y - h * 0.34], [x + L, y + h * 0.12], [x, y + h * 0.36]], c), [line([[x, y + h * 0.04], [x + L * 0.9, y + h * 0.13]], low, 1.5)]);
    case 'flat':
      return p('beak', blob([[x - 2, y - h * 0.34], [x + L * 0.55, y - h * 0.14], [x + L, y + h * 0.1], [x + L * 0.6, y + h * 0.4], [x - 2, y + h * 0.36]], c, 0.7), [line([[x, y + h * 0.1], [x + L * 0.85, y + h * 0.16]], low, 1.6), dot(x + L * 0.32, y - h * 0.06, 1.4, INK)]);
    case 'hook':
      return p('beak', blob([[x - 3, y - h * 0.5], [x + L * 0.7, y - h * 0.36], [x + L, y + h * 0.14], [x + L * 0.82, y + h * 0.62], [x + L * 0.62, y + h * 0.12], [x - 2, y + h * 0.3]], c, 0.6),
        [poly([[x - 2, y + h * 0.28], [x + L * 0.5, y + h * 0.3], [x, y + h * 0.62]], low)]);
    case 'chisel':
      return p('beak', poly([[x - 2, y - h * 0.22], [x + L, y - h * 0.02], [x - 2, y + h * 0.26]], c), []);
    default:
      return p('beak', poly([[x - 2, y - h * 0.36], [x + L, y + h * 0.1], [x - 2, y + h * 0.44]], c), [line([[x, y + h * 0.1], [x + L * 0.8, y + h * 0.12]], low, 1.4)]);
  }
}

function birdTail(o, x, y, dark) {
  const L = o.tailLen;
  const s = o.ry / 26;
  if (o.tail === 'train') {
    const feathers = [];
    const detail = [];
    for (let i = 0; i < 11; i++) {
      const a = (196 - i * 12) * (Math.PI / 180);
      const R = L * (i % 2 ? 0.86 : 1);
      const end = [x + 14 + Math.cos(a) * R, y - Math.sin(a) * R];
      feathers.push(tube([[x + 14, y], [(x + 14 + end[0]) / 2, (y + end[1]) / 2], end], [8, 20, 26], i % 2 ? '#2E7D5B' : '#1F6B63'));
      detail.push(dot(end[0], end[1], 9, '#D9A521'), dot(end[0], end[1], 5.8, '#1B4FA0'), dot(end[0], end[1], 2.6, '#0F2340'));
    }
    return piece('tail', feathers, detail, { pivot: [x, y], outline: 1.8 });
  }
  if (o.tail === 'long') {
    return piece('tail', [
      tube([[x + 10, y - 4], [x - L * 0.55, y + 14 * s], [x - L, y + 30 * s]], [16 * s, 12 * s, 3], dark),
      tube([[x + 10, y + 4], [x - L * 0.45, y + 22 * s], [x - L * 0.75, y + 40 * s]], [12 * s, 9 * s, 3], o.coat),
    ], [], { pivot: [x, y] });
  }
  if (o.tail === 'none') return null;
  const short = o.tail === 'short' ? 0.5 : 1;
  return piece('tail', blob([[x + 12, y - 12 * s], [x - L * short * 0.8, y - 4 * s], [x - L * short, y + 8 * s], [x - L * short * 0.82, y + 18 * s], [x + 12, y + 10 * s]], dark, 0.6),
    [line([[x + 4, y - 2], [x - L * short * 0.86, y + 6 * s]], shade(dark, 0.3), 1.6)], { pivot: [x, y] });
}

function bird(spec = {}, { mood = 'neutral', pose = 'stand' } = {}) {
  const o = { ...BASE, ...spec };
  const { rx, ry, head: h, coat } = o;
  const has = (f) => o.features.includes(f);
  const wingC = o.wing || shade(coat, -0.22);
  const belly = o.belly || shade(coat, 0.35);
  const flying = pose === 'fly';
  const cy = -(o.leg + ry) - (flying ? 40 : 0);
  const ang = ((flying ? 22 : o.neckAngle) * Math.PI) / 180;
  const base = [rx * 0.55, cy - ry * 0.25];
  const hx = base[0] + Math.cos(ang) * (o.neck + h * 0.7);
  const hy = base[1] - Math.sin(ang) * (o.neck + h * 0.7);
  const out = [];

  if (flying) {
    out.push(piece('wing-far', blob([[-rx * 0.1, cy - 6], [-rx * 0.75, cy - ry * 2.9], [-rx * 0.2, cy - ry * 2.2], [rx * 0.05, cy - ry * 2.7], [rx * 0.55, cy - 8]], shade(wingC, -0.2), 0.7)));
  }
  const t = birdTail(o, -rx * 0.8, cy, shade(coat, -0.3));
  if (t) out.push(t);

  const legPiece = (name, x, far) => {
    const c = far ? shade(o.legColor, -0.25) : o.legColor;
    const w = o.legW || 4.5;
    const knee = flying ? [x - 22, cy + ry + 8] : [x - o.leg * 0.14, -o.leg * 0.5];
    const foot = flying ? [x - 40, cy + ry + 10] : [x, -2];
    const toes = flying ? [] : [
      tube([foot, [x + 11, -1.5]], [w * 0.9, 2], c), tube([foot, [x + 7, 1]], [w * 0.8, 2], c), tube([foot, [x - 8, -0.5]], [w * 0.8, 2], c),
    ];
    return piece(name, [tube([[x, cy + ry * 0.5], knee, foot], [w * 1.2, w, w * 0.85], c), ...toes], [], { pivot: [x, cy + ry * 0.5], outline: 1.4 });
  };
  out.push(legPiece('leg-far', 9, true), legPiece('leg', -4, false));

  const neckMass = tube([base, [(base[0] + hx) / 2 + (o.curve || 0), (base[1] + hy) / 2], [hx, hy]], [o.neckW * 1.5, o.neckW, o.neckW * 1.05], o.neckColor || coat);
  out.push(piece('body', [oval(0, cy, rx, ry, coat, flying ? 0 : o.tilt), neckMass, oval(hx, hy, h, h * 0.94, o.headColor || coat)], [
    blob([[-rx * 0.45, cy + ry * 0.62], [rx * 0.4, cy + ry * 0.2], [rx * 0.9, cy - ry * 0.18], [rx * 0.72, cy + ry * 0.45], [rx * 0.1, cy + ry * 0.8]], belly),
    ...(has('speckle') ? [[-14, 6], [0, 12], [12, 4], [20, 14], [-4, -2], [28, -2], [8, 18]].map(([x, y]) => dot(x, cy + y, 2, '#F5E6C8')) : []),
    ...(has('bars') ? [0, 1, 2, 3].map((i) => line([[rx * 0.1 + i * 7, cy + ry * 0.15 + i], [rx * 0.2 + i * 7, cy + ry * 0.62 - i * 3]], shade(coat, -0.45), 2)) : []),
    ...(o.collar ? [tube([[hx - h * 0.9, hy + h * 0.55], [hx - h * 0.1, hy + h * 1.05], [hx + h * 0.55, hy + h * 0.8]], [4, 5, 4], o.collar)] : []),
  ], { pivot: [0, cy] }));

  if (has('crest')) {
    const cc = o.crestColor || coat;
    out.push(piece('crest', [-1, 0, 1].flatMap((i) => [tube([[hx - 3, hy - h * 0.75], [hx - 9 + i * 7, hy - h * 1.7 + Math.abs(i) * 4]], [2.6, 2.2], cc), dot(hx - 9 + i * 7, hy - h * 1.78 + Math.abs(i) * 4, 2.8, cc)]), [], { outline: 1.2 }));
  }
  if (has('redcap')) out.push(piece('cap', blob([[hx - h * 0.85, hy - h * 0.45], [hx - h * 0.65, hy - h * 1.15], [hx + h * 0.15, hy - h * 1.05], [hx + h * 0.65, hy - h * 0.65], [hx - h * 0.1, hy - h * 0.58]], '#C4332B', 0.7)));

  out.push(piece('face', [], [
    ...(o.mask ? [blob([[hx - h * 0.1, hy - h * 0.6], [hx + h * 0.9, hy - h * 0.3], [hx + h * 0.7, hy + h * 0.45], [hx, hy + h * 0.3]], o.mask)] : []),
    ...eye(hx + h * 0.28, hy - h * 0.16, h * 0.26, mood, { lid: lidFor(o.mask || o.headColor || coat) }),
  ]));
  out.push(beak(o, hx + h * 0.82, hy + h * 0.08, h));

  if (flying) {
    out.push(piece('wing', blob([[rx * 0.35, cy - 4], [-rx * 0.1, cy - ry * 2.6], [-rx * 0.45, cy - ry * 1.8], [-rx * 0.8, cy - ry * 2.2], [-rx * 0.75, cy - ry * 0.9], [-rx * 0.35, cy + 6]], wingC, 0.7),
      [0, 1, 2].map((i) => line([[rx * (0.05 - i * 0.18), cy - 6], [-rx * (0.18 + i * 0.2), cy - ry * (1.5 - i * 0.2)]], shade(wingC, 0.35), 2)), { pivot: [0, cy] }));
  } else {
    out.push(piece('wing', blob([[rx * 0.42, cy - ry * 0.35], [rx * 0.1, cy + ry * 0.45], [-rx * 0.72, cy + ry * 0.42], [-rx * 1.18, cy + ry * 0.2], [-rx * 0.5, cy - ry * 0.48]], wingC),
      [0, 1, 2].map((i) => line([[rx * 0.18 - i * 8, cy + ry * (0.02 + i * 0.12)], [-rx * 0.4, cy + ry * (0.2 + i * 0.06)], [-rx * (1.02 - i * 0.2), cy + ry * (0.2 + i * 0.09)]], shade(wingC, 0.35), 1.8)),
      { pivot: [rx * 0.35, cy - ry * 0.2] }));
  }
  return out;
}

module.exports = { bird };
