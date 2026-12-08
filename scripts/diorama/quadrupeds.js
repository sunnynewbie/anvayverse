'use strict';
const { blob, poly, tube, oval, dot, line, piece, eye, lidFor, shade, INK } = require('./paper');

/*
 * One rig for four-legged animals. A species is only numbers, colours and a few
 * feature names, so every animal shares joints and can take the same poses.
 */
const BASE = {
  len: 96, girth: 54, leg: 52, legW: 15, neck: 34, neckAngle: 45, head: 23,
  muzzle: 24, muzzleW: 20, drop: 8, ears: 'pointed', tail: 'brush', foot: 'paw',
  coat: '#C8873E', belly: '#F1DDB8', nose: INK, features: [],
};

function ears(kind, hx, hy, h, coat, inner, far) {
  const dx = far ? -h * 0.55 : 0;
  const c = far ? shade(coat, -0.18) : coat;
  const x = hx - h * 0.15 + dx;
  const top = hy - h * 0.75;
  switch (kind) {
    case 'pointed':
      return piece('ear', blob([[x - h * 0.42, top + h * 0.2], [x - h * 0.28, top - h * 0.8], [x + h * 0.38, top + h * 0.05]], c, 0.5),
        far ? [] : [blob([[x - h * 0.24, top + h * 0.05], [x - h * 0.2, top - h * 0.48], [x + h * 0.16, top]], inner, 0.5)]);
    case 'round':
      return piece('ear', dot(x - h * 0.1, top, h * 0.34, c), far ? [] : [dot(x - h * 0.08, top + h * 0.02, h * 0.17, shade(coat, -0.28))]);
    case 'long':
      return piece('ear', tube([[x, top + h * 0.2], [x - h * 0.25, top - h * 0.9], [x - h * 0.3, top - h * 1.7]], [h * 0.4, h * 0.55, h * 0.12], c),
        far ? [] : [tube([[x - h * 0.05, top - h * 0.1], [x - h * 0.24, top - h * 0.8], [x - h * 0.28, top - h * 1.35]], [h * 0.14, h * 0.22, h * 0.05], inner)]);
    case 'leaf':
      return piece('ear', blob([[x - h * 0.2, top + h * 0.35], [x - h * 1.15, top - h * 0.35], [x - h * 0.15, top - h * 0.05]], c),
        far ? [] : [blob([[x - h * 0.35, top + h * 0.2], [x - h * 0.85, top - h * 0.17], [x - h * 0.3, top]], inner)]);
    default:
      return null;
  }
}

function tail(kind, x, y, s, coat, dark) {
  const o = { pivot: [x, y] };
  switch (kind) {
    case 'brush':
      return piece('tail', tube([[x + 6, y], [x - 20 * s, y + 4 * s], [x - 42 * s, y + 24 * s], [x - 50 * s, y + 44 * s]], [10 * s, 24 * s, 22 * s, 4 * s], coat),
        [tube([[x - 44 * s, y + 29 * s], [x - 50 * s, y + 44 * s]], [14 * s, 3 * s], dark)], o);
    case 'tuft':
      return piece('tail', [tube([[x + 4, y], [x - 20 * s, y + 8 * s], [x - 24 * s, y + 38 * s]], [8 * s, 6 * s, 5 * s], coat),
        blob([[x - 30 * s, y + 34 * s], [x - 20 * s, y + 36 * s], [x - 18 * s, y + 52 * s], [x - 28 * s, y + 58 * s], [x - 34 * s, y + 46 * s]], dark)], [], o);
    case 'curl':
      return piece('tail', tube([[x + 6, y], [x - 28 * s, y - 4 * s], [x - 44 * s, y - 36 * s], [x - 26 * s, y - 58 * s], [x - 10 * s, y - 46 * s], [x - 20 * s, y - 36 * s]],
        [11 * s, 10 * s, 9 * s, 8 * s, 7 * s, 5 * s], coat), [], o);
    case 'long':
      return piece('tail', tube([[x + 4, y], [x - 24 * s, y + 14 * s], [x - 34 * s, y + 40 * s], [x - 52 * s, y + 46 * s]], [9 * s, 8 * s, 6 * s, 3 * s], coat), [], o);
    case 'flow':
      return piece('tail', blob([[x + 6, y - 6], [x - 24 * s, y - 2 * s], [x - 40 * s, y + 24 * s], [x - 42 * s, y + 62 * s], [x - 26 * s, y + 44 * s], [x - 20 * s, y + 64 * s], [x - 12 * s, y + 24 * s]], dark),
        [line([[x - 14 * s, y + 6 * s], [x - 32 * s, y + 24 * s], [x - 35 * s, y + 48 * s]], shade(dark, 0.3), 2)], o);
    case 'scut':
      return piece('tail', blob([[x + 6, y - 6], [x - 12 * s, y - 14 * s], [x - 14 * s, y + 2 * s], [x + 2, y + 8]], coat), [], o);
    case 'puff':
      return piece('tail', dot(x - 4 * s, y + 4 * s, 11 * s, '#FFF6E6'), [], o);
    case 'curly-bush':
      return piece('tail', tube([[x + 6, y], [x - 22 * s, y - 10 * s], [x - 20 * s, y - 40 * s], [x - 2 * s, y - 48 * s]], [10 * s, 18 * s, 16 * s, 5 * s], coat), [], o);
    default:
      return null;
  }
}

function leg(name, hipX, hipY, front, o, coat) {
  const w = o.legW;
  const L = -hipY;
  const knee = front ? [hipX + 2, hipY + L * 0.55] : [hipX - w * 0.55, hipY + L * 0.55];
  const ankle = [front ? hipX + 3 : hipX - 1, -w * 0.4];
  const mass = [tube([[hipX, hipY], knee, ankle], [w * (front ? 1.35 : 1.8), w * 0.82, w * 0.68], coat)];
  const detail = [];
  if (o.foot === 'hoof') {
    detail.push(poly([[ankle[0] - w * 0.42, -w * 0.62], [ankle[0] + w * 0.4, -w * 0.62], [ankle[0] + w * 0.56, 0], [ankle[0] - w * 0.5, 0]], o.hoof || INK));
  } else {
    mass.push(oval(ankle[0] + w * 0.25, -w * 0.28, w * 0.62, w * 0.36, coat));
    for (let i = 0; i < 2; i++) detail.push(line([[ankle[0] + w * (0.32 + i * 0.24), -w * 0.34], [ankle[0] + w * (0.34 + i * 0.24), -w * 0.04]], INK, 1.2));
  }
  return piece(name, mass, detail, { pivot: [hipX, hipY] });
}

// leg swing per pose, in degrees (negative swings the foot forward)
const GAIT = {
  walk: { 'leg-front': -22, 'leg-front-far': 18, 'leg-back': 18, 'leg-back-far': -18 },
  // a body laid out as a bridge: arms reaching ahead, legs behind
  stretch: { 'leg-front': -100, 'leg-front-far': -86, 'leg-back': 95, 'leg-back-far': 82 },
  run: { 'leg-front': -52, 'leg-front-far': -34, 'leg-back': 50, 'leg-back-far': 32 },
  // sitting with one paw held out, or with both paws brought together
  offer: { 'leg-front': -70 },
  plead: { 'leg-front': -68, 'leg-front-far': -86 },
  // on the ground: legs forward when resting, splayed and stiff when playing dead
  lie: { 'leg-front': -86, 'leg-front-far': -72, 'leg-back': -80, 'leg-back-far': -66 },
  limp: { 'leg-front': -78, 'leg-front-far': -58, 'leg-back': 74, 'leg-back-far': 56 },
};

function quadruped(spec = {}, { mood = 'neutral', pose = 'stand' } = {}) {
  const howl = pose === 'howl' || pose === 'bray'; // bray: head up, still standing
  const sitting = pose === 'sit' || pose === 'offer' || pose === 'plead' || pose === 'howl';
  const lying = pose === 'lie' || pose === 'limp';
  if (howl || pose === 'limp') mood = 'closed';
  const o = { ...BASE, ...spec };
  const { len: L, girth: H, leg: legH, head: h, coat, belly } = o;
  const has = (f) => o.features.includes(f);
  const dark = o.accent || shade(coat, -0.35);
  const far = shade(coat, -0.2);
  const inner = o.inner || shade(belly, -0.08);

  const sit = sitting;
  const bow = pose === 'bow';
  const cy = -(legH + H * 0.32);
  const rear = -L / 2;
  const fore = L / 2;
  const tilt = sit ? H * 0.5 : 0;
  const dip = bow ? legH * 0.45 : 0;
  const ry = cy + tilt;
  const fy = cy + dip;

  const lift = pose === 'offer' || pose === 'plead' ? 32 : pose === 'limp' ? -o.neckAngle - 12 : 0;
  const angle = ((o.neckAngle - (bow ? 55 : 0) + lift) * Math.PI) / 180;
  const neckBase = [fore - H * 0.05, fy - H * 0.12];
  const hx = neckBase[0] + Math.cos(angle) * o.neck;
  const hy = neckBase[1] - Math.sin(angle) * o.neck - h * 0.25;

  const out = [];
  const t = tail(o.tail, rear - H * 0.22, ry - H * 0.12, H / 54, coat, dark);
  if (t) out.push(t);

  out.push(leg('leg-back-far', rear + 16, ry + 6, false, o, far));
  out.push(leg('leg-front-far', fore + 2, fy + 8, true, o, far));

  if (has('antlers') || has('horns') || has('buffaloHorns')) out.push(...horns(o, hx, hy, h, true));
  const farEar = ears(o.ears, hx, hy, h, coat, inner, true);
  if (farEar) out.push(farEar);

  const hump = has('hump') ? H * 0.38 : 0;
  const body = blob([
    [rear - H * 0.3, ry - H * 0.12],
    [rear + L * 0.08, ry - H * 0.5],
    [rear + L * 0.55, cy - H * (0.4 - (o.sag || 0)) + (tilt + dip) / 2],
    [fore - L * 0.12, fy - H * 0.52 - hump],
    [fore + H * 0.3, fy - H * 0.18],
    [fore + H * 0.22, fy + H * 0.3],
    [fore - L * 0.18, fy + H * 0.45],
    [rear + L * 0.5, cy + H * 0.38 + (tilt + dip) / 2],
    [rear + L * 0.02, ry + H * 0.42],
    [rear - H * 0.34, ry + H * 0.18],
  ], coat);
  const bodyDetail = [
    blob([[rear + L * 0.12, ry + H * 0.3], [rear + L * 0.55, cy + H * 0.24 + (tilt + dip) / 2], [fore + H * 0.12, fy + H * 0.12], [fore + H * 0.14, fy + H * 0.3], [fore - L * 0.18, fy + H * 0.4], [rear + L * 0.5, cy + H * 0.33 + (tilt + dip) / 2]], belly),
    line([[rear + H * 0.3, ry - H * 0.28], [rear + H * 0.55, ry + H * 0.04], [rear + H * 0.2, ry + H * 0.34]], shade(coat, -0.18), 2.2),
  ];
  const drop = (x) => tilt * Math.max(0, Math.min(1, (fore - x) / L)) + dip * Math.max(0, Math.min(1, (x - rear) / L));
  if (has('stripes')) {
    for (let i = 0; i < 6; i++) {
      const x = rear + 4 + i * (L / 5.2);
      const y = cy + drop(x);
      bodyDetail.push(blob([[x - 3, y - H * 0.4], [x + 5, y - H * 0.4], [x + 1, y + H * (i % 2 ? 0.02 : 0.16)]], INK, 0.6));
    }
  }
  if (has('spots') || has('rosettes')) {
    const spots = [[0.1, -0.2], [0.28, -0.28], [0.46, -0.16], [0.62, -0.28], [0.78, -0.18], [0.2, 0.02], [0.4, 0.08], [0.58, 0], [0.74, 0.08], [0.9, -0.04]];
    for (const [u, v] of spots) {
      const x = rear + L * u;
      const y = cy + H * v + drop(x);
      if (has('spots')) bodyDetail.push(dot(x, y, 3.4, '#FFF3D6'));
      else bodyDetail.push(dot(x, y, 5, INK), dot(x + 1, y + 0.5, 2.4, shade(coat, -0.1)));
    }
  }
  if (has('shaggy')) {
    for (let i = 0; i < 9; i++) {
      const x = rear + (i * L) / 8;
      const y = cy + drop(x) + (i % 3) * 8;
      bodyDetail.push(line([[x, y - H * 0.1], [x - 6, y + 4], [x - 4, y + 12]], shade(coat, 0.18), 2));
    }
  }
  if (has('ribs')) {
    for (let i = 0; i < 4; i++) {
      const x = rear + L * (0.42 + i * 0.11);
      bodyDetail.push(line([[x, cy - H * 0.22], [x + 7, cy], [x - 2, cy + H * 0.22]], shade(coat, -0.35), 2.2));
    }
  }
  out.push(piece('body', body, bodyDetail, { pivot: [0, cy] }));

  if (has('saddle')) {
    out.push(piece('saddle', blob([[-L * 0.32, cy - H * 0.52], [L * 0.2, cy - H * 0.56], [L * 0.26, cy + H * 0.22], [-L * 0.36, cy + H * 0.24]], '#B4232C', 0.5),
      [line([[-L * 0.34, cy + H * 0.12], [L * 0.24, cy + H * 0.1]], '#E8B438', 5), dot(-L * 0.06, cy - H * 0.18, 7, '#E8B438'),
        ...[0, 1, 2, 3, 4].map((i) => dot(-L * 0.3 + i * L * 0.13, cy + H * 0.3, 3, '#E8B438'))]));
  }

  out.push(leg('leg-back', rear + 2, ry + 10, false, o, coat));
  out.push(leg('leg-front', fore - 16, fy + 12, true, o, coat));
  out.push(piece('joins', [], [oval(rear + 3, ry + 9, o.legW * 0.95, o.legW * 0.8, coat), oval(fore - 16, fy + 11, o.legW * 0.75, o.legW * 0.75, coat)], { outline: 0 }));
  if (sit) {
    out.push(piece('haunch', blob([[rear - H * 0.3, ry], [rear + H * 0.2, ry - H * 0.34], [rear + H * 0.62, ry + H * 0.12], [rear + H * 0.44, -o.legW * 0.4], [rear - H * 0.22, -o.legW * 0.3]], coat),
      [line([[rear - H * 0.02, ry + H * 0.02], [rear + H * 0.42, ry + H * 0.2], [rear + H * 0.2, -o.legW * 0.9]], shade(coat, -0.22), 2.4)]));
    out.push(piece('hind-paw', tube([[rear, -o.legW * 0.42], [rear + H * 0.42, -o.legW * 0.34], [rear + H * 0.66, -o.legW * 0.32]], [o.legW * 0.9, o.legW * 0.7, o.legW * 0.66], coat)));
  }

  if (has('mane')) {
    const m = o.maneColor || shade(coat, -0.4);
    const pts = [];
    for (let i = 0; i < 18; i++) {
      const a = (i / 18) * Math.PI * 2;
      const rad = h * (i % 2 ? 1.5 : 1.9);
      pts.push([hx - h * 0.35 + Math.cos(a) * rad, hy + h * 0.28 + Math.sin(a) * rad * 1.06]);
    }
    out.push(piece('mane', blob(pts, m, 0.75), [0, 1, 2, 3, 4].map((i) =>
      line([[hx - h * 1.55 + i * 6, hy - h * 0.4 + i * h * 0.42], [hx - h * 1.1 + i * 5, hy - h * 0.1 + i * h * 0.36]], shade(m, 0.25), 2.4))));
  }

  // head + neck + muzzle share one piece so there is no seam
  const mx = hx + h * 0.6 + o.muzzle;
  const my = hy + o.drop + h * 0.15;
  const headMass = [
    tube([neckBase, [(neckBase[0] + hx) / 2, (neckBase[1] + hy) / 2 + 2], [hx - 2, hy + 3]], [H * 0.72, h * 1.45, h * 1.35], coat),
    oval(hx, hy, h * 1.04, h * 0.98, coat),
  ];
  if (o.muzzle > 0) headMass.push(tube([[hx + h * 0.25, hy + h * 0.2], [(hx + h * 0.25 + mx) / 2, (hy + h * 0.2 + my) / 2], [mx, my]], [h * 1.25, o.muzzleW * 1.05, o.muzzleW * 0.72], coat));

  const headDetail = [];
  if (has('faceMask')) {
    headDetail.push(blob([[hx - h * 0.15, hy - h * 0.45], [hx + h * 0.45, hy - h * 0.7], [hx + h * 0.95, hy - h * 0.2], [mx + 2, my - 4], [mx - 4, my + o.muzzleW * 0.35], [hx + h * 0.15, hy + h * 0.65]], o.face || belly));
  } else {
    headDetail.push(blob([[hx + h * 0.05, hy + h * 0.45], [mx - o.muzzle * 0.35, my + o.muzzleW * 0.02], [mx + o.muzzleW * 0.22, my + o.muzzleW * 0.12], [mx - o.muzzle * 0.2, my + o.muzzleW * 0.38], [hx + h * 0.2, hy + h * 0.8]], belly));
  }
  headDetail.push(oval(mx + o.muzzleW * 0.2, my - o.muzzleW * 0.14, o.muzzleW * 0.23, o.muzzleW * 0.19, o.nose));
  const mouthY = my + o.muzzleW * 0.2;
  headDetail.push(line([[mx + o.muzzleW * 0.12, mouthY - 1], [mx - o.muzzle * 0.4, mouthY + (mood === 'happy' ? 7 : mood === 'sad' ? -2 : 3)], [hx + h * 0.55, mouthY + (mood === 'happy' || mood === 'sly' ? -4 : mood === 'sad' ? 6 : 1)]], INK, 2));
  if (mood === 'scared') headDetail.push(blob([[mx - o.muzzle * 0.1, mouthY], [mx - o.muzzle * 0.45, mouthY], [mx - o.muzzle * 0.75, mouthY + 2], [mx - o.muzzle * 0.45, mouthY + 6.5], [mx - o.muzzle * 0.12, mouthY + 3]], '#7A2E2A', 0.7));
  if (mood === 'angry') headDetail.push(poly([[mx - 8, mouthY + 1], [mx - 5, mouthY + 9], [mx - 2, mouthY + 1]], '#FFFDF6'));
  headDetail.push(...eye(hx + h * 0.36, hy - h * 0.2, h * 0.2, mood, { iris: o.iris || INK, lid: lidFor(has('faceMask') ? o.face || belly : coat) }));
  if (has('whiskers')) {
    for (const dy of [-4, 2, 8]) headDetail.push(line([[mx - 4, my + dy * 0.4], [mx + 10, my + dy - 2], [mx + 24, my + dy * 1.7]], '#FFF9EE', 1.4));
  }
  if (has('stripes')) {
    for (let i = 0; i < 3; i++) headDetail.push(blob([[hx - h * 0.5 + i * 9, hy - h * 0.92], [hx - h * 0.35 + i * 9, hy - h * 0.92], [hx - h * 0.3 + i * 8, hy - h * 0.45]], INK, 0.6));
  }
  if (has('tilak')) headDetail.push(blob([[hx + h * 0.18, hy - h * 0.82], [hx + h * 0.34, hy - h * 0.6], [hx + h * 0.2, hy - h * 0.42], [hx + h * 0.06, hy - h * 0.62]], '#B4232C'));
  if (has('stained')) headDetail.push(dot(mx - 2, my + o.muzzleW * 0.22, o.muzzleW * 0.2, '#B4232C'), dot(mx - o.muzzle * 0.35, my + o.muzzleW * 0.32, o.muzzleW * 0.14, '#B4232C'));
  if (has('goatee')) out.push(piece('goatee', blob([[mx - o.muzzle * 0.6, my + o.muzzleW * 0.3], [mx - o.muzzle * 0.25, my + o.muzzleW * 0.35], [mx - o.muzzle * 0.55, my + o.muzzleW * 1.35]], shade(coat, 0.25))));
  const headFrom = out.length;
  if (howl) {
    out.push(piece('jaw', tube([[hx + h * 0.2, hy + h * 0.45], [mx - o.muzzle * 0.45, my + o.muzzleW * 0.75], [mx - 3, my + o.muzzleW * 1.05]], [h * 0.8, o.muzzleW * 0.6, o.muzzleW * 0.3], coat),
      [tube([[hx + h * 0.7, hy + h * 0.5], [mx - 6, my + o.muzzleW * 0.7]], [4, o.muzzleW * 0.45], '#7A2E2A')]));
  }
  out.push(piece('head', headMass, headDetail, { pivot: neckBase }));
  if (!has('mane')) out.push(piece('neck-join', [], [oval(neckBase[0] - H * 0.07, neckBase[1] + H * 0.09, H * 0.37, H * 0.36, coat)], { outline: 0 }));
  if (has('horsemane')) {
    out.push(piece('mane', tube([[hx - h * 0.1, hy - h * 0.95], [hx - h * 0.95, hy - h * 0.35], [(neckBase[0] + hx) / 2 - h * 0.95, (neckBase[1] + hy) / 2 - 2], [neckBase[0] - H * 0.42, neckBase[1] - H * 0.12]], [8, 18, 20, 7], o.maneColor),
      [line([[hx - h * 0.7, hy - h * 0.4], [(neckBase[0] + hx) / 2 - h * 0.9, (neckBase[1] + hy) / 2], [neckBase[0] - H * 0.32, neckBase[1] - H * 0.14]], shade(o.maneColor, 0.3), 2)]));
    out.push(piece('forelock', blob([[hx - h * 0.3, hy - h * 0.95], [hx + h * 0.45, hy - h * 1.0], [hx + h * 0.8, hy - h * 0.4], [hx + h * 0.15, hy - h * 0.62]], o.maneColor)));
  }
  if (has('tusks')) out.push(piece('tusk', tube([[mx - o.muzzle * 0.35, my + o.muzzleW * 0.3], [mx - 2, my + o.muzzleW * 0.45], [mx + 5, my - o.muzzleW * 0.3]], [7, 5, 1.5], '#FFF4DA'), [], { outline: 1.6 }));
  if (has('bangle')) out.push(piece('bangle', tube([[fore - 24, -o.legW * 1.15], [fore - 13, -o.legW * 0.9], [fore - 3, -o.legW * 1.15]], [8, 9, 8], '#F4C531'), [dot(fore - 13, -o.legW * 0.9, 2.6, '#C4332B')], { outline: 1.8 }));

  if (has('antlers') || has('horns') || has('buffaloHorns')) out.push(...horns(o, hx, hy, h, false));
  const nearEar = ears(o.ears, hx, hy, h, coat, inner, false);
  if (nearEar) out.push(nearEar);

  if (has('stained')) out.push(piece('stains', [], [oval(fore - 11, -o.legW * 0.32, o.legW * 0.45, o.legW * 0.24, '#B4232C'), oval(rear + 5, -o.legW * 0.3, o.legW * 0.35, o.legW * 0.2, '#B4232C')], { outline: 0 }));
  if (has('crown')) {
    const cx = hx - h * 0.05;
    const cyy = hy - h * 0.82;
    out.push(piece('crown', poly([[cx - h * 0.55, cyy + 3], [cx - h * 0.68, cyy - h * 0.8], [cx - h * 0.28, cyy - h * 0.42], [cx, cyy - h * 1.05], [cx + h * 0.28, cyy - h * 0.42], [cx + h * 0.68, cyy - h * 0.8], [cx + h * 0.55, cyy + 3]], '#F0BC34'),
      [dot(cx, cyy - h * 0.2, h * 0.13, '#C4332B'), dot(cx - h * 0.32, cyy - h * 0.12, h * 0.08, '#2D8A66'), dot(cx + h * 0.32, cyy - h * 0.12, h * 0.08, '#2D8A66')], { outline: 1.8 }));
  }
  // howling swings the whole head up around the base of the neck
  if (howl) for (const p of out.slice(headFrom)) p.transform = `rotate(-48 ${neckBase[0]} ${neckBase[1]})`;
  for (const p of out) {
    const swing = GAIT[pose] && GAIT[pose][p.name];
    if (swing) p.transform = `rotate(${swing} ${p.pivot[0]} ${p.pivot[1]})`;
  }
  if (has('garland')) out.push(garland([neckBase[0] - 4, neckBase[1] - H * 0.22], [neckBase[0] + H * 0.2, neckBase[1] + H * 0.4]));
  // a raised paw is drawn over the chest, or it would vanish behind it
  if (pose === 'offer' || pose === 'plead') {
    const raised = out.filter((p) => GAIT[pose][p.name]);
    out.splice(0, out.length, ...out.filter((p) => !raised.includes(p)), ...raised);
  }
  if (lying) for (const p of out) p.transform = `translate(0 ${legH - H * 0.08}) ${p.transform || ''}`.trim();
  return out;
}

function horns(o, hx, hy, h, far) {
  const c = o.hornColor || '#E9DBBE';
  const col = far ? shade(c, -0.2) : c;
  const x = hx + (far ? -h * 0.15 : h * 0.3);
  const top = hy - h * 0.8;
  const w = h * 0.24;
  if (o.features.includes('antlers')) {
    return [piece('antler', [
      tube([[x, top + 4], [x - h * 0.35, top - h * 0.8], [x - h * 0.15, top - h * 1.7], [x + h * 0.3, top - h * 2.15]], [w, w * 0.9, w * 0.7, w * 0.3], col),
      tube([[x - h * 0.3, top - h * 0.75], [x + h * 0.35, top - h * 1.1], [x + h * 0.5, top - h * 1.45]], [w * 0.8, w * 0.55, w * 0.25], col),
      tube([[x - h * 0.2, top - h * 1.55], [x - h * 0.75, top - h * 1.95]], [w * 0.7, w * 0.25], col),
    ], [], { outline: 1.8 })];
  }
  if (o.features.includes('buffaloHorns')) {
    return [piece('horn', tube([[x + 2, top + 4], [x - h * 0.75, top - h * 0.35], [x - h * 1.55, top + h * 0.1], [x - h * 1.75, top - h * 0.6]], [w * 1.7, w * 1.45, w, w * 0.2], col),
      far ? [] : [line([[x - h * 0.55, top - h * 0.34], [x - h * 0.5, top - h * 0.06]], shade(c, -0.3), 1.6)])];
  }
  return [piece('horn', tube([[x, top + 4], [x - h * 0.12, top - h * 0.6], [x - h * 0.6, top - h * 0.85]], [w * 1.3, w * 0.85, w * 0.2], col))];
}

function garland(a, b) {
  const beads = [];
  for (let i = 0; i <= 8; i++) {
    const t = i / 8;
    beads.push(dot(a[0] + (b[0] - a[0]) * t + Math.sin(t * Math.PI) * 14, a[1] + (b[1] - a[1]) * t + Math.sin(t * Math.PI) * 8, 6, i % 2 ? '#F2A51A' : '#E4572E'));
  }
  return piece('garland', beads, [], { outline: 1.2 });
}

module.exports = { quadruped, garland, ears, tail, leg };
