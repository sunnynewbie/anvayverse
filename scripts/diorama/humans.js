'use strict';
/*
 * One rig for people and divine beings, three-quarter view facing right.
 * A role is costume + hair + headgear + one held item.
 */
const { blob, poly, tube, oval, dot, line, piece, eye, shade, INK } = require('./paper');

const GOLD = '#E8B438';
const SKIN = { warm: '#C98A57', deep: '#A8693F', fair: '#DDA672' };
const WHITE = '#F7EFDF';

const BASE = {
  build: 'adult', dress: 'dhoti', skin: SKIN.warm, top: null, bottom: WHITE, drape: null,
  trim: GOLD, hair: 'short', hairColor: '#221710', head: 'none', headColor: '#B4232C',
  beard: null, beardColor: null, item: null, jewels: false, features: [],
};

const SIZE = { child: 0.66, adult: 1, old: 0.93, big: 1.22 };

function heldItem(kind, x, y) {
  const wood = '#7A4E2A';
  const p = (mass, detail = [], outline = 1.8) => piece('item', mass, detail, { outline });
  switch (kind) {
    case 'staff': return p(tube([[x + 8, y - 66], [x + 2, y], [x - 2, 0 + y + 66]], [8, 8, 7], wood));
    case 'stick': return p(tube([[x - 4, y - 12], [x + 14, y + 40], [x + 22, y + 66]], [8, 7, 6], wood));
    case 'spear': return p([tube([[x, y - 96], [x, y + 66]], [6, 6], wood), blob([[x, y - 128], [x + 11, y - 100], [x, y - 90], [x - 11, y - 100]], '#C9CDD2', 0.5)]);
    case 'trident': return p([tube([[x, y - 96], [x, y + 66]], [7, 7], GOLD), tube([[x - 20, y - 126], [x - 17, y - 102], [x, y - 94], [x + 17, y - 102], [x + 20, y - 126]], [3, 7, 8, 7, 3], GOLD), tube([[x, y - 96], [x, y - 134]], [7, 3], GOLD)]);
    case 'sword': return p([blob([[x - 2, y - 8], [x + 6, y - 78], [x + 24, y - 100], [x + 20, y - 66], [x + 10, y - 8]], '#D5D9DE', 0.6), tube([[x - 12, y - 8], [x + 18, y - 4]], [7, 7], GOLD), tube([[x + 2, y - 4], [x - 1, y + 14]], [8, 8], wood)]);
    case 'bow': return p([tube([[x - 4, y - 70], [x + 24, y - 34], [x + 20, y], [x + 24, y + 34], [x - 4, y + 58]], [4, 8, 10, 8, 4], wood)], [line([[x - 4, y - 70], [x - 4, y + 58]], '#EFE3CB', 1.8)]);
    case 'net': return p(blob([[x, y - 6], [x + 34, y + 16], [x + 40, y + 52], [x + 12, y + 64], [x - 8, y + 34]], '#CDB98C'), [0, 1, 2, 3].flatMap((i) => [line([[x - 2 + i * 10, y + 6 + i * 3], [x - 4 + i * 11, y + 56 + i * 2]], wood, 1.4), line([[x - 4, y + 14 + i * 13], [x + 36, y + 22 + i * 11]], wood, 1.4)]));
    case 'pot': return p([blob([[x - 12, y - 6], [x + 14, y - 6], [x + 12, y + 2], [x + 24, y + 20], [x + 12, y + 40], [x - 10, y + 40], [x - 22, y + 20], [x - 10, y + 2]], '#B4653A')], [line([[x - 19, y + 18], [x + 1, y + 24], [x + 21, y + 18]], '#F2D9A8', 2.4)]);
    case 'sack': return p(blob([[x - 6, y - 6], [x + 6, y - 6], [x + 24, y + 26], [x + 16, y + 46], [x - 18, y + 46], [x - 24, y + 24]], '#B99A62'), [line([[x - 8, y], [x + 8, y]], wood, 3), line([[x - 8, y + 22], [x + 2, y + 34], [x - 4, y + 42]], shade('#B99A62', -0.3), 2)]);
    case 'bowl': return p(blob([[x - 20, y - 8], [x + 22, y - 8], [x + 14, y + 10], [x - 12, y + 10]], GOLD, 0.7), [line([[x - 17, y - 4], [x + 19, y - 4]], '#B8851E', 2)]);
    case 'axe': return p([tube([[x - 4, y + 24], [x + 12, y - 46]], [8, 7], wood), blob([[x + 6, y - 52], [x + 34, y - 60], [x + 34, y - 28], [x + 12, y - 38]], '#B9BEC4', 0.5)]);
    case 'lotus': return p([-2, -1, 0, 1, 2].map((i) => blob([[x, y], [x + i * 11 - 5, y - 18 + Math.abs(i) * 4], [x + i * 14, y - 30 + Math.abs(i) * 8], [x + i * 9 + 5, y - 14]], i % 2 ? '#E68AA6' : '#D6618A')), [dot(x, y - 4, 5, GOLD)]);
    case 'veena': return p([tube([[x - 34, y + 30], [x + 30, y - 40]], [9, 7], wood), dot(x - 32, y + 28, 17, '#9C5A2C'), dot(x + 28, y - 38, 10, '#9C5A2C')], [line([[x - 30, y + 24], [x + 28, y - 40]], '#F2D9A8', 1.4)]);
    case 'vajra': return p([tube([[x - 2, y - 20], [x + 2, y + 14]], [9, 9], GOLD), ...[[-1, -20], [1, 14]].flatMap(([_, dy]) => [-12, 0, 12].map((dx) => tube([[x, y + dy], [x + dx, y + dy + (dy < 0 ? -22 : 22)]], [6, 2], GOLD)))], []);
    case 'mala': return p([...Array(12)].map((_, i) => dot(x + Math.cos((i / 12) * 6.283) * 13, y + 18 + Math.sin((i / 12) * 6.283) * 18, 4.2, '#8A4B2A')), [], 1);
    case 'cloth': return p(blob([[x - 12, y - 4], [x + 22, y - 2], [x + 18, y + 18], [x + 28, y + 40], [x - 6, y + 34], [x - 16, y + 16]], '#3D6FB4', 0.8), [line([[x - 8, y + 10], [x + 8, y + 18], [x + 18, y + 12]], '#9DBBE0', 2)]);
    case 'scroll': return p([tube([[x - 14, y - 4], [x + 22, y + 6]], [18, 18], '#F2E2BC')], [dot(x + 22, y + 6, 6, '#B4232C')]);
    case 'herbs': return p([-1, 0, 1].map((i) => blob([[x, y], [x + i * 16 - 6, y - 22], [x + i * 18, y - 34], [x + i * 12 + 6, y - 18]], i ? '#4E8044' : '#6C9B4A')), [line([[x - 6, y + 2], [x + 6, y + 2]], '#B4232C', 4)]);
    case 'flute': return p(tube([[x - 22, y - 2], [x + 38, y - 14]], [7, 7], '#C99A4A'), [0, 1, 2].map((i) => dot(x + 6 + i * 9, y - 7 - i * 1.8, 1.8, INK)));
    default: return null;
  }
}

function headgear(o, hx, hy) {
  const c = o.headColor;
  const out = [];
  const p = (mass, detail = [], outline = 2) => out.push(piece('headgear', mass, detail, { outline }));
  switch (o.head) {
    case 'crown':
      p(poly([[hx - 27, hy - 18], [hx - 30, hy - 50], [hx - 15, hy - 38], [hx - 3, hy - 62], [hx + 10, hy - 39], [hx + 26, hy - 52], [hx + 26, hy - 18]], GOLD),
        [line([[hx - 27, hy - 25], [hx + 26, hy - 25]], '#B8851E', 4), dot(hx - 2, hy - 34, 4.5, '#C4332B'), dot(hx - 18, hy - 28, 3, '#2D8A66'), dot(hx + 15, hy - 28, 3, '#2D8A66'), dot(hx - 3, hy - 60, 3.4, '#FFF3C4')]);
      break;
    case 'mukut':
      p(blob([[hx - 26, hy - 18], [hx - 22, hy - 44], [hx - 10, hy - 54], [hx - 2, hy - 76], [hx + 7, hy - 54], [hx + 20, hy - 44], [hx + 25, hy - 18]], GOLD, 0.5),
        [line([[hx - 25, hy - 26], [hx + 24, hy - 26]], '#B8851E', 4), line([[hx - 20, hy - 42], [hx + 18, hy - 42]], '#B8851E', 3), dot(hx - 2, hy - 33, 5, '#C4332B'), dot(hx - 2, hy - 55, 3.5, '#2D8A66')]);
      break;
    case 'turban':
      p(blob([[hx - 30, hy - 14], [hx - 26, hy - 40], [hx - 2, hy - 52], [hx + 24, hy - 40], [hx + 29, hy - 18], [hx + 4, hy - 22]], c),
        [line([[hx - 24, hy - 22], [hx - 4, hy - 38], [hx + 20, hy - 42]], shade(c, 0.3), 3), line([[hx - 20, hy - 36], [hx + 4, hy - 30], [hx + 26, hy - 28]], shade(c, -0.25), 3), ...(o.jewels ? [dot(hx + 12, hy - 30, 5, GOLD), blob([[hx + 10, hy - 36], [hx + 14, hy - 62], [hx + 20, hy - 38]], WHITE)] : [])]);
      break;
    case 'wrap':
      p(blob([[hx - 29, hy - 8], [hx - 26, hy - 34], [hx - 2, hy - 42], [hx + 24, hy - 32], [hx + 26, hy - 18], [hx, hy - 24]], c), [line([[hx - 22, hy - 28], [hx - 2, hy - 34], [hx + 22, hy - 26]], shade(c, -0.25), 2.4)]);
      p(tube([[hx - 26, hy - 14], [hx - 38, hy + 4], [hx - 36, hy + 20]], [11, 9, 3], c));
      break;
    case 'helmet':
      p(blob([[hx - 29, hy - 8], [hx - 24, hy - 38], [hx - 2, hy - 48], [hx + 22, hy - 38], [hx + 27, hy - 16], [hx, hy - 22]], '#A9AFB6'), [line([[hx - 27, hy - 17], [hx, hy - 27], [hx + 26, hy - 20]], GOLD, 4)]);
      p(tube([[hx - 2, hy - 46], [hx - 6, hy - 62]], [7, 3], c));
      break;
    case 'flowers':
      p([[-24, -16], [-16, -27], [-4, -32], [9, -31], [20, -23]].map(([x, y], i) => dot(hx + x, hy + y, 7, i % 2 ? '#F2A51A' : '#FFF3D6')), [[-24, -16], [-4, -32], [20, -23]].map(([x, y]) => dot(hx + x, hy + y, 2.4, '#C4332B')), 1.4);
      break;
    case 'jata':
      p([dot(hx - 4, hy - 40, 17, o.hairColor), dot(hx - 5, hy - 58, 11, o.hairColor)], [line([[hx - 18, hy - 36], [hx - 4, hy - 30], [hx + 10, hy - 38]], '#C9A36A', 3), line([[hx - 14, hy - 56], [hx - 5, hy - 52], [hx + 4, hy - 58]], '#C9A36A', 2)]);
      break;
    default:
      break;
  }
  return out;
}

function hairBack(o, hx, hy) {
  const c = o.hairColor;
  switch (o.hair) {
    case 'long':
      return piece('hair-back', blob([[hx - 24, hy - 20], [hx + 6, hy - 28], [hx - 6, hy + 8], [hx - 16, hy + 52], [hx - 34, hy + 62], [hx - 38, hy + 14]], c), [line([[hx - 28, hy], [hx - 30, hy + 26], [hx - 24, hy + 48]], shade(c, 0.2), 2)]);
    case 'bun':
      return piece('hair-back', dot(hx - 28, hy + 6, 16, c), [dot(hx - 30, hy + 2, 4, o.features.includes('noflower') ? c : '#F2A51A')]);
    case 'matted':
      return piece('hair-back', [[-22, -4, -34, 46], [-14, 0, -20, 58], [-26, -14, -44, 24]].map(([a, b, d, e]) => tube([[hx + a, hy + b], [hx + (a + d) / 2 - 7, hy + (b + e) / 2], [hx + d, hy + e]], [13, 10, 3], c)));
    case 'wild':
      return piece('hair-back', blob([[hx - 10, hy - 40], [hx + 14, hy - 30], [hx - 4, hy - 14], [hx - 14, hy + 34], [hx - 26, hy + 8], [hx - 38, hy + 60], [hx - 38, hy + 14], [hx - 60, hy + 34], [hx - 40, hy - 6], [hx - 56, hy - 22], [hx - 30, hy - 22], [hx - 32, hy - 44]], c, 0.6));
    default:
      return null;
  }
}

function human(spec = {}, { mood = 'neutral', pose = 'stand' } = {}) {
  const o = { ...BASE, ...spec };
  const has = (f) => o.features.includes(f);
  const skin = o.skin;
  const farSkin = shade(skin, -0.2);
  const top = o.top || skin;
  const female = o.dress === 'sari';
  const hairC = o.hairColor;
  const stoop = o.build === 'old' ? 10 : 0;
  const bow = pose === 'bow' || pose === 'namaste-bow';
  const run = pose === 'run';
  const lean = stoop + (bow ? 34 : 0) + (run ? 18 : 0);

  const sx = lean; // shoulder shift
  const shY = -146 + (bow ? 18 : stoop * 0.5);
  const hx = sx + 6 + (bow ? 14 : 0);
  const hy = shY - 40 + (bow ? 12 : 0);
  const out = [];

  // wings, extra arms and hood sit behind everything
  if (has('wings')) {
    const w = (side) => piece('wing', blob([[side * 6, -138], [side * 62, -210], [side * 104, -222], [side * 92, -194], [side * 110, -180], [side * 88, -164], [side * 100, -142], [side * 70, -132], [side * 74, -108], [side * 24, -108]], '#B9561F', 0.55),
      [0, 1, 2].map((i) => line([[side * 18, -128 + i * 6], [side * (56 + i * 6), -170 + i * 20], [side * (88 + i * 2), -200 + i * 30]], GOLD, 3)), { pivot: [side * 6, -130] });
    out.push(w(-1), w(1));
  }
  if (has('halo')) out.push(piece('halo', dot(hx - 4, hy - 8, 52, '#F8DC8A'), [dot(hx - 4, hy - 8, 41, '#FCEFC4')], { outline: 1.2 }));
  if (has('nagaHood')) {
    out.push(piece('hood', blob([[hx, hy - 76], [hx + 46, hy - 40], [hx + 36, hy + 14], [hx, hy + 30], [hx - 40, hy + 14], [hx - 50, hy - 40]], '#3F7F63'),
      [-36, -2, 32].map((dx, i) => dot(hx + dx, hy - 40 - (i === 1 ? 20 : 0), 6, '#F2D36B'))));
  }
  const arm = (name, from, elbow, hand, c, sleeve) => {
    const mass = [tube([from, elbow, hand], [19, 13, 10], c), dot(hand[0], hand[1], 8.5, c)];
    const detail = [];
    if (sleeve) detail.push(tube([from, [(from[0] + elbow[0]) / 2, (from[1] + elbow[1]) / 2]], [20, 17], sleeve));
    if (o.jewels) detail.push(dot(hand[0] - (hand[0] - elbow[0]) * 0.2, hand[1] - (hand[1] - elbow[1]) * 0.2, 5.5, GOLD));
    return piece(name, mass, detail, { pivot: from });
  };
  const sleeve = o.top && o.dress !== 'sari' ? o.top : o.dress === 'sari' ? o.drape || o.bottom : null;
  if (has('fourArms')) {
    out.push(arm('arm-extra-far', [sx - 12, shY + 8], [sx - 52, shY + 4], [sx - 58, shY - 34], farSkin, sleeve));
    out.push(arm('arm-extra', [sx + 18, shY + 8], [sx + 58, shY + 2], [sx + 62, shY - 36], farSkin, sleeve));
    out.push(heldItem('lotus', sx - 58, shY - 40), heldItem('lotus', sx + 62, shY - 42));
  }
  const hb = hairBack(o, hx, hy);
  if (hb) out.push(hb);

  // far arm
  if (pose === 'namaste' || pose === 'namaste-bow') out.push(arm('arm-far', [sx - 10, shY + 8], [sx + 2, shY + 46], [sx + 30, shY + 24], farSkin, sleeve));
  else if (run) out.push(arm('arm-far', [sx - 12, shY + 8], [sx - 44, shY + 28], [sx - 66, shY + 8], farSkin, sleeve));
  else out.push(arm('arm-far', [sx - 12, shY + 8], [sx - 26, shY + 44], [sx - 24, shY + 74], farSkin, sleeve));

  // legs + lower garment
  const foot = (name, x, c) => piece(name, [tube([[x - 2, -76], [x, -40], [x + 1, -9]], [20, 14, 11], c), blob([[x - 9, -11], [x + 8, -12], [x + 22, -4], [x + 18, 0], [x - 8, 0]], c, 0.7)],
    o.jewels ? [line([[x - 5, -12], [x + 7, -12]], GOLD, 4)] : [], { pivot: [x - 2, -76] });

  if (o.dress === 'smoke') {
    out.push(piece('tail-smoke', blob([[-18, -84], [20, -84], [10, -52], [30, -30], [6, -26], [-6, -6], [-34, -2], [-16, -22], [-30, -40]], skin), [line([[0, -66], [-12, -40], [-2, -22]], shade(skin, 0.3), 3)]));
  } else if (o.dress === 'coil') {
    out.push(piece('coil', tube([[0, -86], [-6, -48], [26, -20], [-8, -8], [-52, -18], [-72, -40], [-56, -52]], [40, 34, 30, 24, 18, 11, 3], '#3F7F63'),
      [[-4, -60], [10, -32], [8, -13], [-30, -13], [-60, -30]].map(([x, y]) => dot(x, y, 5, '#8FC1A0'))));
  } else {
    out.push(foot('leg-far', -12, farSkin), foot('leg', 12, skin));
    if (o.dress === 'sari') {
      out.push(piece('skirt', blob([[-20, -90], [22, -90], [30, -52], [36, -8], [6, -4], [-30, -8], [-26, -52]], o.bottom, 0.6),
        [line([[-30, -14], [2, -10], [36, -14]], o.trim, 7), line([[6, -84], [10, -48], [14, -10]], shade(o.bottom, -0.22), 2.4), line([[-8, -84], [-10, -48], [-14, -10]], shade(o.bottom, -0.22), 2.4), ...[-18, -2, 14, 26].map((x) => dot(x, -26, 2.6, o.trim))]));
    } else if (o.dress === 'jama') {
      out.push(piece('coat-skirt', blob([[-20, -92], [22, -92], [34, -36], [2, -32], [-32, -36]], o.bottom, 0.5),
        [line([[-30, -41], [2, -37], [32, -41]], o.trim, 6), line([[6, -90], [12, -38]], o.trim, 3)]));
    } else if (o.dress === 'skirt-short') {
      out.push(piece('wrap', blob([[-20, -88], [22, -88], [26, -54], [8, -50], [2, -60], [-10, -48], [-24, -56]], o.bottom, 0.4),
        [[-12, -72], [2, -64], [14, -74], [-4, -82], [16, -58]].map(([x, y]) => dot(x, y, 3, has('tigerSkin') ? INK : shade(o.bottom, -0.3)))));
    } else {
      out.push(piece('dhoti', blob([[-22, -90], [22, -90], [32, -58], [22, -34], [6, -40], [0, -60], [-8, -40], [-24, -34], [-30, -58]], o.bottom, 0.7),
        [line([[-6, -86], [-16, -60], [-14, -40]], shade(o.bottom, -0.2), 2.4), line([[8, -86], [16, -60], [14, -40]], shade(o.bottom, -0.2), 2.4), line([[-24, -38], [-16, -42], [-9, -42]], o.trim, 4), line([[7, -42], [14, -41], [21, -37]], o.trim, 4)]));
    }
  }

  // torso
  const waist = female ? 15 : o.build === 'big' ? 25 : 19;
  const chest = female ? 21 : o.build === 'big' ? 34 : 25;
  const torso = blob([[sx - chest + 3, shY + 2], [sx, shY - 6], [sx + chest, shY + 4], [sx * 0.6 + chest - 3, shY + 28], [waist, -88], [0, -84], [-waist, -88], [sx * 0.6 - chest + 6, shY + 28]], top, 0.8);
  const torsoDetail = [];
  if (!o.top) torsoDetail.push(line([[sx - 8, shY + 20], [sx + 3, shY + 27], [sx + 16, shY + 20]], farSkin, 2));
  torsoDetail.push(line([[-waist, -89], [0, -85], [waist, -89]], o.dress === 'coil' ? GOLD : o.trim, 7));
  if (o.dress === 'jama') torsoDetail.push(line([[sx - 6, shY - 2], [sx + 8, shY + 26], [6, -88]], o.trim, 3.4));
  if (has('sacredThread')) torsoDetail.push(line([[sx - 18, shY + 4], [sx + 8, shY + 30], [14, -90]], '#FFF9EE', 3));
  if (has('bones')) torsoDetail.push(...[0, 1, 2].map((i) => line([[sx - 12, shY + 24 + i * 11], [sx + 2, shY + 28 + i * 11], [sx + 17, shY + 22 + i * 11]], '#E8F0EC', 3)));
  if (has('apron')) torsoDetail.push(blob([[-14, -88], [16, -88], [20, -48], [-16, -46]], '#8A6A45', 0.4));
  out.push(piece('torso', torso, torsoDetail, { pivot: [0, -88] }));
  if (o.drape) {
    out.push(piece('drape', tube([[sx - 18, shY - 2], [sx + 6, shY + 24], [14, -90], [22, -64]], [15, 16, 18, 8], o.drape),
      [line([[sx - 12, shY + 2], [sx + 8, shY + 27], [16, -87]], o.trim, 2.4)]));
  }
  if (o.jewels || has('garland')) {
    const n = has('garland') ? '#F2A51A' : GOLD;
    out.push(piece('necklace', [...Array(7)].map((_, i) => dot(sx - 15 + i * 6, shY + 4 + Math.sin((i / 6) * Math.PI) * (has('garland') ? 34 : 13), has('garland') ? 5.5 : 3.6, i % 2 && has('garland') ? '#E4572E' : n)), [], { outline: 1 }));
  }
  if (has('skulls')) out.push(piece('skulls', [-14, 0, 14].map((x, i) => dot(sx + x + 2, shY + 22 + (i === 1 ? 10 : 0), 7, '#EFE9D8')), [-14, 0, 14].map((x, i) => dot(sx + x + 2, shY + 21 + (i === 1 ? 10 : 0), 1.8, INK)), { outline: 1.2 }));

  // neck + head
  const headMass = [tube([[sx + 2, shY + 2], [hx, hy + 20]], [18, 17], skin), blob([[hx - 25, hy - 6], [hx - 14, hy - 26], [hx + 10, hy - 28], [hx + 26, hy - 12], [hx + 27, hy + 3], [hx + 31, hy + 10], [hx + 26, hy + 14], [hx + 20, hy + 25], [hx + 2, hy + 29], [hx - 18, hy + 18]], skin, 0.85)];
  const face = [
    ...eye(hx + 2, hy - 1, o.build === 'child' ? 5.2 : 4.4, mood, { iris: has('glowEyes') ? '#C4332B' : INK }),
    ...eye(hx + 19, hy - 1, o.build === 'child' ? 4.4 : 3.7, mood, { iris: has('glowEyes') ? '#C4332B' : INK }),
    line([[hx + 6, hy + 17], [hx + 14, hy + (mood === 'happy' ? 24 : mood === 'sad' || mood === 'scared' ? 14 : mood === 'sly' ? 18 : 20)], [hx + 22, hy + (mood === 'sad' ? 18 : mood === 'sly' ? 13 : 16)]], '#6E2A22', 2.6),
  ];
  if (has('tilak')) face.push(line([[hx + 11, hy - 20], [hx + 11, hy - 11]], '#C4332B', 4));
  if (has('thirdEye')) face.push(oval(hx + 11, hy - 15, 2.6, 5.4, '#C4332B'));
  if (has('bindi')) face.push(dot(hx + 11, hy - 11, 3, '#C4332B'));
  if (female) face.push(line([[hx - 4, hy - 4], [hx - 9, hy - 8]], INK, 1.8), dot(hx + 2, hy + 12, 4.5, '#D9826E'));
  if (has('wrinkles')) face.push(line([[hx - 8, hy + 8], [hx - 4, hy + 13]], farSkin, 2), line([[hx, hy - 17], [hx + 10, hy - 19], [hx + 18, hy - 16]], farSkin, 1.8));
  if (has('fangs')) face.push(poly([[hx + 7, hy + 17], [hx + 10, hy + 28], [hx + 13, hy + 18]], '#FFFDF2'), poly([[hx + 17, hy + 18], [hx + 20, hy + 28], [hx + 22, hy + 16]], '#FFFDF2'));
  out.push(piece('head', headMass, face, { pivot: [sx + 2, shY] }));

  if (has('horns')) out.push(piece('horns', [tube([[hx - 12, hy - 22], [hx - 24, hy - 40], [hx - 18, hy - 54]], [13, 8, 2], '#E5D3AC'), tube([[hx + 12, hy - 24], [hx + 24, hy - 42], [hx + 18, hy - 56]], [13, 8, 2], '#E5D3AC')]));
  if (has('beak')) out.push(piece('beak', blob([[hx + 12, hy + 3], [hx + 32, hy + 1], [hx + 50, hy + 12], [hx + 48, hy + 33], [hx + 39, hy + 19], [hx + 30, hy + 22], [hx + 12, hy + 20]], '#F2B62E', 0.6), [line([[hx + 16, hy + 14], [hx + 30, hy + 13], [hx + 41, hy + 18]], '#9A6412', 2)]));

  // ear, hair front, beard
  out.push(piece('ear', oval(hx - 15, hy + 6, 4.6, 7, skin, -12), [line([[hx - 14, hy + 2], [hx - 18, hy + 6], [hx - 14, hy + 9]], farSkin, 1.6), ...(o.jewels || female ? [dot(hx - 15, hy + 15, 3.8, GOLD)] : [])], { outline: 1.1 }));
  if (o.hair !== 'bald' && o.hair !== 'none') {
    out.push(piece('hair', blob([[hx - 27, hy + (o.hair === 'short' ? 8 : 2)], [hx - 27, hy - 16], [hx - 10, hy - 33], [hx + 14, hy - 32], [hx + 28, hy - 15], [hx + 14, hy - 20], [hx - 2, hy - 16], [hx - 17, hy - 6]], hairC, 0.8),
      female ? [line([[hx + 11, hy - 31], [hx + 12, hy - 20]], o.features.includes('married') ? '#C4332B' : shade(hairC, 0.25), 2.4)] : [line([[hx - 18, hy - 20], [hx - 2, hy - 28], [hx + 14, hy - 27]], shade(hairC, 0.22), 2)]));
  }
  if (has('scar')) {
    out.push(piece('scar', [], [line([[hx + 2, hy - 23], [hx + 13, hy - 16], [hx + 24, hy - 9]], '#F6C8B4', 5), line([[hx + 2, hy - 23], [hx + 13, hy - 16], [hx + 24, hy - 9]], '#9A2E2A', 1.8),
      ...[[7, -20], [14, -15.5], [20, -12]].map(([x, y]) => line([[hx + x + 3, hy + y - 4], [hx + x - 3, hy + y + 4]], '#9A2E2A', 1.8))], { outline: 0 }));
  }
  const bc = o.beardColor || hairC;
  if (o.beard === 'long') out.push(piece('beard', blob([[hx - 8, hy + 14], [hx + 10, hy + 18], [hx + 28, hy + 14], [hx + 24, hy + 40], [hx + 12, hy + 62], [hx, hy + 40]], bc), [line([[hx + 6, hy + 28], [hx + 12, hy + 44], [hx + 12, hy + 54]], shade(bc, -0.2), 1.8), line([[hx + 2, hy + 14], [hx + 14, hy + 10], [hx + 28, hy + 15]], shade(bc, -0.12), 4)]));
  if (o.beard === 'short') out.push(piece('beard', blob([[hx - 8, hy + 12], [hx + 6, hy + 24], [hx + 24, hy + 18], [hx + 18, hy + 32], [hx + 2, hy + 33]], bc), [], { outline: 1.4 }));
  if (o.beard === 'moustache' || has('moustache')) out.push(piece('moustache', tube([[hx + 3, hy + 17], [hx + 14, hy + 12], [hx + 28, hy + 16]], [3, 7, 3], bc), [], { outline: 0 }));
  if (has('veil')) {
    out.push(piece('veil', blob([[hx - 22, hy - 26], [hx + 2, hy - 38], [hx + 24, hy - 24], [hx + 6, hy - 28], [hx - 14, hy - 12], [hx - 20, hy + 20], [hx - 30, hy + 58], [hx - 44, hy + 40], [hx - 38, hy - 2]], o.drape || o.bottom, 0.8),
      [line([[hx - 14, hy - 12], [hx - 20, hy + 20], [hx - 30, hy + 56]], o.trim, 3)]));
  }
  out.push(...headgear(o, hx, hy));
  if (has('crescent')) out.push(piece('crescent', blob([[hx + 2, hy - 66], [hx + 14, hy - 56], [hx + 30, hy - 60], [hx + 22, hy - 44], [hx + 6, hy - 48]], '#FFF6D8'), [], { outline: 1.2 }));

  // near arm + item
  let hand = [sx + 34, shY + 66];
  if (pose === 'namaste' || pose === 'namaste-bow') hand = [sx + 34, shY + 26];
  else if (pose === 'speak') hand = [sx + 52, shY + 22];
  else if (pose === 'cheer' || run) hand = [sx + 62, shY - 40];
  else if (o.item) hand = [sx + 40, shY + 52];
  const elbow = pose === 'cheer' || run ? [sx + 56, shY + 4] : [sx + 24, shY + 44];
  const item = o.item && pose === 'stand' ? heldItem(o.item, hand[0], hand[1]) : null;
  if (item) out.push(item);
  out.push(arm('arm', [sx + 18, shY + 8], elbow, hand, skin, sleeve));

  if (pose === 'kneel') {
    // fold the legs under: drop the upper body and replace legs and skirt with a pooled hem
    const drop = 48;
    const gone = ['leg', 'leg-far', 'skirt', 'dhoti', 'wrap', 'coat-skirt'];
    const at = out.findIndex((p) => gone.includes(p.name));
    const kept = out.filter((p) => !gone.includes(p.name));
    for (const p of kept) p.transform = `translate(0 ${drop})`;
    kept.splice(Math.max(at, 0), 0, piece('lap', blob([[-20, -44], [22, -44], [50, -20], [60, 0], [4, 4], [-48, 0], [-40, -20]], o.bottom, 0.6),
      [line([[-44, -5], [4, -1], [56, -5]], o.trim, 6), line([[-4, -38], [12, -20], [40, -8]], shade(o.bottom, -0.22), 2.4)]));
    kept.scale = SIZE[o.build] || 1;
    return kept;
  }
  if (run) {
    for (const p of out) {
      if (p.name === 'leg') p.transform = `rotate(-34 ${p.pivot[0]} ${p.pivot[1]})`;
      if (p.name === 'leg-far') p.transform = `rotate(38 ${p.pivot[0]} ${p.pivot[1]})`;
    }
  }
  const k = SIZE[o.build] || 1;
  out.scale = k;
  return out;
}

module.exports = { human, SKIN, heldItem };
