'use strict';
/*
 * Paper-cut drawing primitives.
 *
 * A puppet is a list of PIECES (one sheet of paper each), drawn back to front.
 * A piece has `mass` shapes (outlined as one union, so overlaps leave no seams)
 * and `detail` shapes (drawn on top without the union outline).
 * Coordinates: feet on y = 0, up is negative, the character faces right.
 * Only <path> output, so three.js SVGLoader reads it without surprises.
 */

const INK = '#3A2417';
const RIM = '#FFF9EE';

const r = (n) => Math.round(n * 10) / 10;
const pt = (p) => `${r(p[0])} ${r(p[1])}`;

/** Smooth closed outline through points (Catmull-Rom). tension 0 = straight. */
function blobD(points, tension = 1) {
  const n = points.length;
  let d = `M${pt(points[0])}`;
  for (let i = 0; i < n; i++) {
    const p0 = points[(i - 1 + n) % n];
    const p1 = points[i];
    const p2 = points[(i + 1) % n];
    const p3 = points[(i + 2) % n];
    const c1 = [p1[0] + ((p2[0] - p0[0]) / 6) * tension, p1[1] + ((p2[1] - p0[1]) / 6) * tension];
    const c2 = [p2[0] - ((p3[0] - p1[0]) / 6) * tension, p2[1] - ((p3[1] - p1[1]) / 6) * tension];
    d += `C${pt(c1)} ${pt(c2)} ${pt(p2)}`;
  }
  return d + 'Z';
}

/** Tapered, rounded tube along a centre line. widths[i] is the width at points[i]. */
function tubeD(points, widths) {
  const n = points.length;
  const left = [];
  const right = [];
  for (let i = 0; i < n; i++) {
    const a = points[Math.max(i - 1, 0)];
    const b = points[Math.min(i + 1, n - 1)];
    const len = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1;
    const nx = -(b[1] - a[1]) / len;
    const ny = (b[0] - a[0]) / len;
    const w = (widths[i] !== undefined ? widths[i] : widths[widths.length - 1]) / 2;
    left.push([points[i][0] + nx * w, points[i][1] + ny * w]);
    right.push([points[i][0] - nx * w, points[i][1] - ny * w]);
  }
  const cap = (centre, prev, width) => {
    const len = Math.hypot(centre[0] - prev[0], centre[1] - prev[1]) || 1;
    return [
      centre[0] + ((centre[0] - prev[0]) / len) * width * 0.45,
      centre[1] + ((centre[1] - prev[1]) / len) * width * 0.45,
    ];
  };
  const end = cap(points[n - 1], points[n - 2], widths[widths.length - 1]);
  const start = cap(points[0], points[1], widths[0]);
  return blobD([start, ...left, end, ...right.reverse()], 0.85);
}

function ellipseD(cx, cy, rx, ry, deg = 0) {
  const a = (deg * Math.PI) / 180;
  const k = 0.5523;
  const rot = (x, y) => [cx + x * Math.cos(a) - y * Math.sin(a), cy + x * Math.sin(a) + y * Math.cos(a)];
  const seg = (c1, c2, p) => `C${pt(rot(...c1))} ${pt(rot(...c2))} ${pt(rot(...p))}`;
  return (
    `M${pt(rot(rx, 0))}` +
    seg([rx, ry * k], [rx * k, ry], [0, ry]) +
    seg([-rx * k, ry], [-rx, ry * k], [-rx, 0]) +
    seg([-rx, -ry * k], [-rx * k, -ry], [0, -ry]) +
    seg([rx * k, -ry], [rx, -ry * k], [rx, 0]) +
    'Z'
  );
}

// ---- shape constructors -------------------------------------------------
const path = (d, fill) => ({ d, fill });
const blob = (points, fill, tension) => ({ d: blobD(points, tension), fill });
const poly = (points, fill) => ({ d: `M${points.map(pt).join('L')}Z`, fill });
const tube = (points, widths, fill) => ({ d: tubeD(points, widths), fill });
const oval = (cx, cy, rx, ry, fill, deg) => ({ d: ellipseD(cx, cy, rx, ry, deg), fill });
const dot = (cx, cy, rad, fill) => oval(cx, cy, rad, rad, fill);
/** Open stroked line (feather, fur, fold). */
const line = (points, color, width = 2) => {
  let d = `M${pt(points[0])}`;
  if (points.length === 3) d += `Q${pt(points[1])} ${pt(points[2])}`;
  else d += points.slice(1).map((p) => `L${pt(p)}`).join('');
  return { d, fill: 'none', stroke: color, width };
};

function piece(name, mass, detail = [], opts = {}) {
  return {
    name,
    mass: [].concat(mass).filter(Boolean),
    detail: [].concat(detail).filter(Boolean),
    pivot: opts.pivot || null,
    outline: opts.outline === undefined ? 2.4 : opts.outline,
  };
}

/** Darken (amt < 0) or lighten (amt > 0) a #rrggbb colour. */
function shade(hex, amt) {
  const n = parseInt(hex.slice(1), 16);
  const mix = (c) => Math.round(amt < 0 ? c * (1 + amt) : c + (255 - c) * amt);
  const out = (mix((n >> 16) & 255) << 16) | (mix((n >> 8) & 255) << 8) | mix(n & 255);
  return '#' + out.toString(16).padStart(6, '0');
}

const attrs = (s) =>
  `d="${s.d}" fill="${s.fill}"` +
  (s.stroke ? ` stroke="${s.stroke}" stroke-width="${s.width}" stroke-linecap="round" stroke-linejoin="round"` : '');

/** Serialise pieces to SVG groups. rim = the cream cut-paper edge around the whole puppet. */
function toSVG(pieces, { rim = true } = {}) {
  let out = '';
  if (rim) {
    out += '<g data-layer="rim">';
    for (const p of pieces) {
      for (const s of p.mass) {
        const t = p.transform ? ` transform="${p.transform}"` : '';
        out += `<path d="${s.d}" fill="${RIM}" stroke="${RIM}" stroke-width="11" stroke-linejoin="round"${t}/>`;
      }
    }
    out += '</g>';
  }
  for (const p of pieces) {
    out += `<g data-part="${p.name}"${p.pivot ? ` data-pivot="${pt(p.pivot)}"` : ''}${p.transform ? ` transform="${p.transform}"` : ''}>`;
    if (p.outline) {
      for (const s of p.mass) {
        out += `<path d="${s.d}" fill="${INK}" stroke="${INK}" stroke-width="${p.outline * 2}" stroke-linejoin="round"/>`;
      }
    }
    for (const s of p.mass) out += `<path ${attrs(s)}/>`;
    for (const s of p.detail) out += `<path ${attrs(s)}/>`;
    out += '</g>';
  }
  return out;
}

/** Eyelid and brow colour that stays visible on this coat. */
function lidFor(hex) {
  const n = parseInt(hex.slice(1), 16);
  const lum = 0.3 * ((n >> 16) & 255) + 0.59 * ((n >> 8) & 255) + 0.11 * (n & 255);
  return lum < 100 ? '#EFE6D4' : INK;
}

/** Expressive eye. mood: neutral | happy | scared | angry | sly | sad | closed */
function eye(x, y, size, mood = 'neutral', { iris = INK, lid = INK } = {}) {
  const s = size;
  if (mood === 'closed' || mood === 'happy') {
    const lift = mood === 'happy' ? -s : s * 0.7;
    return [line([[x - s, y], [x, y + lift], [x + s, y]], lid, Math.max(1.6, s * 0.45))];
  }
  const tall = mood === 'scared' ? 1.35 : 1;
  const out = [
    oval(x, y, s * 1.05, s * 1.15 * tall, '#FFFDF6'),
    dot(x + s * 0.22, y + (mood === 'sad' ? s * 0.25 : 0), s * (mood === 'scared' ? 0.42 : 0.68), iris),
    dot(x + s * 0.45, y - s * 0.3, s * 0.24, '#FFFFFF'),
    line([[x - s * 1.1, y - s * 0.2], [x, y - s * 1.7 * tall], [x + s * 1.1, y - s * 0.2]], lid, Math.max(1.2, s * 0.3)),
  ];
  const brow = (a, b) => line([[x - s * 1.3, y - s * a], [x + s * 1.3, y - s * b]], lid, Math.max(2, s * 0.5));
  if (mood === 'angry') out.push(brow(2.4, 1.2));
  if (mood === 'sad') out.push(brow(1.5, 2.4));
  if (mood === 'scared') out.push(brow(2.5, 2.9));
  if (mood === 'sly') out.push(brow(1.35, 1.35));
  return out;
}

module.exports = { INK, RIM, blob, blobD, poly, tube, oval, dot, line, path, piece, toSVG, eye, lidFor, shade, ellipseD };
