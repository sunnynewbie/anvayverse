'use strict';
/* Animals that don't fit the quadruped or bird rigs. */
const { blob, poly, tube, oval, dot, line, piece, eye, lidFor, shade, INK } = require('./paper');

function snake({ coat = '#5C7A32', belly = '#E4D08A', hood = false, gem = false, limp = false } = {}, { mood = 'neutral' } = {}) {
  const dark = shade(coat, -0.28);
  const out = [];
  out.push(piece('coil', tube([[-118, -10], [-96, -26], [-62, -10], [-26, -28], [6, -14], [40, -22]], [3, 14, 22, 26, 28, 28], coat),
    [[-84, -18], [-52, -18], [-22, -22], [8, -16]].map(([x, y]) => blob([[x - 7, y - 4], [x, y - 12], [x + 7, y - 4], [x, y + 3]], dark))));
  const neck = limp ? [[34, -22], [62, -15], [88, -11], [110, -10]] : hood ? [[34, -22], [58, -38], [50, -76], [52, -112]] : [[34, -22], [62, -30], [66, -58], [80, -72]];
  const hx = neck[3][0] + 6;
  const hy = neck[3][1] - 6;
  if (hood) {
    out.push(piece('hood', blob([[hx - 4, hy - 26], [hx + 32, hy - 4], [hx + 20, hy + 36], [hx - 4, hy + 56], [hx - 30, hy + 34], [hx - 42, hy - 6]], coat),
      [blob([[hx - 4, hy - 12], [hx + 18, hy + 4], [hx + 8, hy + 36], [hx - 4, hy + 48], [hx - 18, hy + 30], [hx - 22, hy + 2]], belly),
        ...[0, 1, 2, 3].map((i) => line([[hx - 15 + i, hy + 8 + i * 9], [hx - 3, hy + 12 + i * 9], [hx + 9 - i, hy + 8 + i * 9]], shade(belly, -0.3), 1.8)),
        line([[hx - 33, hy + 8], [hx - 27, hy + 20], [hx - 19, hy + 24]], belly, 3), line([[hx + 26, hy + 8], [hx + 20, hy + 22], [hx + 13, hy + 28]], belly, 3)]));
  }
  out.push(piece('head', [tube(neck, [28, 22, 18, 17], coat), blob([[hx - 12, hy - 11], [hx + 8, hy - 14], [hx + 30, hy - 3], [hx + 28, hy + 7], [hx + 2, hy + 12], [hx - 12, hy + 6]], coat)],
    [...eye(hx + 8, hy - 4, 4.4, mood, { iris: '#8A1F12', lid: lidFor(coat) }), line([[hx + 6, hy + 5], [hx + 20, hy + 5], [hx + 28, hy + 1]], INK, 1.8), dot(hx + 25, hy - 4, 1.4, INK),
      ...(gem ? [dot(hx - 2, hy - 15, 6, '#C4332B'), dot(hx - 4, hy - 17, 2, '#FFE2DA')] : [])], { pivot: [34, -22] }));
  if (!limp) out.push(piece('tongue', [], [line([[hx + 29, hy + 3], [hx + 40, hy + 6], [hx + 48, hy + 1]], '#B4232C', 2.4), line([[hx + 40, hy + 6], [hx + 47, hy + 10]], '#B4232C', 2.4)]));
  return out;
}

function crocodile({ coat = '#5E7438' } = {}, { mood = 'sly' } = {}) {
  const dark = shade(coat, -0.28);
  const foot = (name, x, c) => piece(name, [tube([[x, -30], [x + 10, -18], [x + 4, -6]], [20, 13, 11], c), blob([[x - 4, -10], [x + 20, -6], [x + 18, 0], [x - 6, 0]], c, 0.6)], [], { pivot: [x, -30] });
  const scutes = [];
  for (let i = 0; i < 11; i++) {
    const x = -118 + i * 17;
    const y = -40 - Math.sin((i / 11) * Math.PI) * 20;
    scutes.push(poly([[x - 7, y + 4], [x + 3, y - 12], [x + 10, y + 4]], dark));
  }
  return [
    foot('leg-back-far', -44, dark), foot('leg-front-far', 52, dark),
    piece('scutes', scutes, [], { outline: 1.6 }),
    piece('tail', tube([[-60, -34], [-110, -30], [-150, -16], [-186, -20], [-204, -38]], [36, 28, 18, 10, 2], coat), [], { pivot: [-60, -34] }),
    piece('body', blob([[-78, -48], [-24, -62], [44, -58], [78, -44], [70, -22], [12, -12], [-58, -18]], coat),
      [blob([[-52, -24], [10, -22], [66, -30], [58, -20], [10, -14], [-50, -17]], '#D8C98C'), ...[0, 1, 2, 3, 4, 5].map((i) => dot(-52 + i * 20, -42 + (i % 2) * 7, 3.4, dark))]),
    foot('leg-back', -58, coat), foot('leg-front', 40, coat),
    piece('jaw-lower', tube([[66, -30], [110, -22], [168, -22]], [24, 15, 10], shade(coat, 0.12)), [], { pivot: [66, -32] }),
    piece('head', [blob([[56, -56], [78, -68], [96, -60], [112, -46], [150, -40], [178, -46], [184, -34], [150, -30], [96, -28], [62, -32]], coat), dot(86, -62, 10, coat), dot(172, -44, 7, coat)],
      [...[0, 1, 2, 3, 4, 5, 6].map((i) => poly([[100 + i * 11, -31], [104 + i * 11, -22], [108 + i * 11, -31]], '#FFFDF2')), line([[78, -34], [110, -31], [180, -34]], INK, 2), ...eye(87, -62, 5, mood), dot(175, -45, 2, INK)], { pivot: [66, -36] }),
  ];
}

function tortoise({ coat = '#7C8C4A', shell = '#8A5A2E' } = {}, { mood = 'neutral' } = {}) {
  const foot = (name, x, c) => piece(name, [tube([[x, -34], [x + 4, -16], [x + 4, -7]], [24, 20, 18], c)], [0, 1, 2].map((i) => dot(x - 2 + i * 6, -2, 2.4, '#E9DBBE')), { pivot: [x, -34] });
  const plate = (x, y, s) => blob([[x - 13 * s, y], [x - 6 * s, y - 12 * s], [x + 6 * s, y - 12 * s], [x + 13 * s, y], [x + 6 * s, y + 11 * s], [x - 6 * s, y + 11 * s]], shade(shell, 0.18), 0.3);
  return [
    foot('leg-back-far', -38, shade(coat, -0.2)), foot('leg-front-far', 36, shade(coat, -0.2)),
    piece('head', tube([[30, -36], [64, -46], [84, -62]], [24, 18, 28], coat), [...eye(90, -67, 4.6, mood), ...(mood === 'scared' || mood === 'angry' ? [blob([[88, -57], [101, -60], [97, -47], [88, -49]], '#7A2E2A', 0.7)] : [line([[84, -53], [94, -52], [100, -58]], INK, 1.8)]), dot(99, -65, 1.2, INK)], { pivot: [34, -36] }),
    piece('tail', tube([[-50, -28], [-72, -20]], [14, 3], coat)),
    foot('leg-back', -48, coat), foot('leg-front', 22, coat),
    piece('shell', blob([[-68, -30], [-54, -74], [-8, -96], [38, -76], [54, -34], [30, -24], [-40, -24]], shell),
      [plate(-8, -76, 1.15), plate(-36, -54, 1), plate(20, -55, 1), plate(-8, -48, 0.9), tube([[-66, -32], [-8, -24], [52, -33]], [8, 9, 8], shade(shell, -0.22))]),
  ];
}

function frog({ coat = '#6E9B35', crown = false } = {}, { mood = 'neutral' } = {}) {
  const dark = shade(coat, -0.25);
  const out = [
    piece('leg-far', [tube([[8, -28], [-26, -24], [-4, -5]], [20, 14, 8], dark), tube([[-4, -5], [18, -3]], [8, 5], dark)]),
    piece('body', [blob([[-40, -20], [-30, -48], [0, -66], [30, -78], [52, -66], [56, -46], [40, -24], [6, -10], [-24, -8]], coat), dot(26, -76, 13, coat), dot(48, -72, 11, coat)],
      [blob([[52, -50], [40, -28], [10, -12], [-4, -16], [22, -36]], '#E8E2A0'), ...[[-18, -34], [-4, -48], [8, -38]].map(([x, y]) => dot(x, y, 4, dark)),
        ...eye(27, -77, 7, mood), ...eye(50, -73, 5.5, mood), line([[24, -52], [42, -46], [58, -56]], INK, 2.2)]),
    piece('leg', [tube([[-22, -30], [-50, -34], [-26, -8]], [26, 17, 10], coat), tube([[-26, -8], [4, -4]], [10, 6], coat)], [0, 1, 2].map((i) => dot(6 + i * 3, -7 + i * 3, 2.6, coat))),
    piece('arm', [tube([[28, -34], [36, -14], [40, -4]], [13, 9, 8], coat), tube([[40, -4], [54, -3]], [8, 4], coat)]),
  ];
  if (crown) out.push(piece('crown', poly([[24, -88], [22, -108], [31, -98], [38, -112], [45, -98], [54, -108], [52, -86]], '#E8B438'), [dot(38, -95, 3, '#C4332B')]));
  return out;
}

function crab({ coat = '#C94E34' } = {}, { mood = 'neutral', pose = 'stand' } = {}) {
  const dark = shade(coat, -0.25);
  const legs = [];
  for (const side of [-1, 1]) {
    for (let i = 0; i < 3; i++) {
      legs.push(tube([[side * (28 + i * 6), -34 + i * 5], [side * (56 + i * 10), -42 + i * 12], [side * (64 + i * 11), -4 + i]], [10, 7, 2], dark));
    }
  }
  const claw = (s) => piece(s < 0 ? 'claw-left' : 'claw-right', [
    tube([[s * 34, -42], [s * 62, -60], [s * 66, -80]], [13, 11, 11], coat),
    blob([[s * 52, -82], [s * 58, -110], [s * 76, -120], [s * 74, -102], [s * 70, -96], [s * 90, -106], [s * 88, -86], [s * 70, -74]], coat, 0.7),
  ], [line([[s * 60, -92], [s * 66, -108]], shade(coat, 0.3), 2.5)], { pivot: [s * 34, -42] });
  const grip = (s) => {
    const c = claw(s);
    if (pose === 'grip') c.transform = `rotate(${-s * 50} ${s * 34} -42)`;
    return c;
  };
  return [
    piece('legs', legs, [], { outline: 1.8 }),
    grip(-1), grip(1),
    piece('stalks', [tube([[-10, -56], [-14, -76]], [6, 5], coat), tube([[10, -56], [14, -76]], [6, 5], coat)], [], { outline: 1.6 }),
    piece('body', blob([[-46, -38], [-30, -60], [0, -64], [30, -60], [46, -38], [30, -18], [0, -14], [-30, -18]], coat),
      [blob([[-26, -26], [0, -22], [26, -26], [0, -17]], shade(coat, 0.35)), dot(-22, -46, 3.5, dark), dot(22, -46, 3.5, dark), dot(0, -52, 3, dark), line([[-9, -34], [0, mood === 'happy' ? -29 : -33], [9, -34]], INK, 2)]),
    piece('eyes', [], [...eye(-14, -79, 5.5, mood), ...eye(14, -79, 5.5, mood)]),
  ];
}

function fish({ coat = '#4E8FB0', belly = '#E6F0EA', fin = null } = {}, { mood = 'neutral' } = {}) {
  const f = fin || shade(coat, -0.2);
  const scales = [];
  for (let i = 0; i < 4; i++) for (let j = 0; j < 3 - (i % 2); j++) scales.push(line([[-22 + i * 14, -52 + j * 12 + (i % 2) * 6], [-14 + i * 14, -46 + j * 12 + (i % 2) * 6], [-22 + i * 14, -40 + j * 12 + (i % 2) * 6]], shade(coat, 0.3), 1.6));
  return [
    piece('tail', blob([[-44, -40], [-82, -70], [-70, -40], [-82, -10]], f, 0.5), [line([[-50, -40], [-72, -58]], shade(f, 0.3), 1.6), line([[-50, -40], [-72, -22]], shade(f, 0.3), 1.6)], { pivot: [-44, -40] }),
    piece('fins', [blob([[-18, -62], [8, -86], [28, -62]], f, 0.6), blob([[-6, -20], [2, 2], [20, -18]], f, 0.6)]),
    piece('body', blob([[-52, -40], [-24, -62], [18, -68], [48, -54], [62, -40], [48, -26], [14, -14], [-24, -20]], coat),
      [blob([[-34, -28], [10, -28], [56, -38], [44, -26], [14, -17], [-20, -22]], belly), ...scales, line([[28, -60], [20, -40], [28, -22]], shade(coat, -0.3), 2.4), ...eye(40, -47, 6.5, mood), line([[62, -39], [52, -34], [46, -36]], INK, 2)]),
  ];
}

function bee() {
  return [
    piece('wing-far', oval(-6, -76, 11, 22, '#D9ECF2', -30), [], { outline: 1.4 }),
    piece('body', [oval(-12, -46, 26, 18, '#EBB02E'), dot(18, -54, 15, '#3A2417')], [[-24, 8], [-10, 11], [4, 8]].map(([x, h]) => tube([[x, -46 - h - 3], [x, -46 + h + 3]], [5, 5], INK))),
    piece('sting', poly([[-37, -50], [-50, -42], [-36, -40]], INK)),
    piece('face', [], [...eye(23, -57, 4.6, 'neutral'), line([[18, -68], [22, -82], [32, -84]], INK, 2), line([[26, -66], [36, -74], [44, -72]], INK, 2)]),
    piece('wing', oval(6, -78, 12, 24, '#EFF8FA', 22), [line([[2, -62], [9, -92]], '#9BC4D2', 1.4)], { outline: 1.4 }),
  ];
}

function ant() {
  const c = '#6B2D1C';
  return [
    piece('legs', [-14, 0, 14].flatMap((x) => [tube([[x, -26], [x - 12, -20], [x - 18, -1]], [5, 4, 3], c), tube([[x, -26], [x + 12, -22], [x + 16, -1]], [5, 4, 3], c)]), [], { outline: 1 }),
    piece('body', [oval(-30, -34, 22, 16, c), oval(-2, -32, 13, 10, c), oval(22, -42, 16, 15, c)], [dot(-36, -40, 4, shade(c, 0.35))]),
    piece('face', [], [...eye(27, -45, 4.6, 'neutral'), line([[24, -56], [34, -72], [48, -70]], INK, 2.4), line([[32, -52], [46, -60], [56, -54]], INK, 2.4)]),
  ];
}

module.exports = { snake, crocodile, tortoise, frog, crab, fish, bee, ant };
