'use strict';
/* Paper set pieces, drawn with the same primitives as the puppets. Ground is y = 0. */
const { blob, poly, tube, oval, dot, line, path, piece, toSVG, shade, eye } = require('./paper');

const hills = (color, peaks, base = 40) => [piece('hill', blob([[-900, base], ...peaks, [900, base]], color, 0.7), [], { outline: 0 })];

function tree({ leaf = '#3F6B3A', trunk = '#6B4426', h = 320 } = {}) {
  const crown = [[0, -h, 95], [-80, -h * 0.82, 70], [82, -h * 0.84, 74], [-34, -h * 0.76, 68], [40, -h * 0.74, 66]];
  return [
    piece('trunk', [tube([[0, 10], [-6, -h * 0.4], [2, -h * 0.74]], [46, 30, 22], trunk), tube([[-4, -h * 0.5], [-52, -h * 0.74]], [18, 8], trunk), tube([[-2, -h * 0.56], [50, -h * 0.76]], [17, 8], trunk)]),
    piece('crown', crown.map(([x, y, r]) => dot(x, y, r, leaf)), crown.map(([x, y, r]) => oval(x - r * 0.2, y - r * 0.3, r * 0.55, r * 0.34, shade(leaf, 0.16), -20))),
  ];
}

const bush = (color = '#4E8044') => [piece('bush', [dot(-34, -20, 30, color), dot(0, -34, 40, color), dot(36, -20, 30, color)], [oval(-6, -52, 20, 10, shade(color, 0.18), -15)])];

const grass = (color = '#5C8A3A') => [piece('grass', [-36, -18, 0, 18, 36].map((x, i) => tube([[x * 0.5, 6], [x, -22 - (i % 2) * 18], [x * 1.4, -36 - (i % 2) * 22]], [16, 9, 2], color)), [], { outline: 1.6 })];

function deadTree() {
  const c = '#241A2E';
  return [piece('deadtree', [
    tube([[0, 10], [-14, -150], [6, -300]], [60, 34, 18], c),
    tube([[-8, -170], [-90, -250], [-150, -258], [-196, -300]], [28, 17, 10, 3], c),
    tube([[0, -220], [90, -292], [172, -300], [214, -330]], [22, 14, 8, 3], c),
    tube([[6, -296], [-34, -372], [-20, -420]], [14, 8, 3], c),
    tube([[130, -298], [150, -256]], [8, 2], c),
  ])];
}

const moon = () => [piece('moon', dot(0, 0, 70, '#FDF1C4'), [dot(-22, -12, 13, '#EEDDA2'), dot(20, 20, 9, '#EEDDA2'), dot(18, -24, 6, '#EEDDA2')], { outline: 0 })];

function pyre() {
  return [
    piece('logs', [tube([[-44, -6], [40, -22]], [16, 16], '#4A2E1C'), tube([[-38, -24], [44, -6]], [16, 16], '#5E3A22')]),
    piece('flame', blob([[-30, -16], [-26, -58], [-10, -46], [-2, -96], [14, -52], [28, -66], [30, -16]], '#E8642A', 0.7), [blob([[-14, -16], [-8, -46], [2, -36], [8, -60], [16, -16]], '#F9C440', 0.7)]),
  ];
}

function palace() {
  const stone = '#D9B98A';
  const pillar = (x) => [piece('pillar', [poly([[x - 26, 6], [x + 26, 6], [x + 18, -300], [x - 18, -300]], stone), poly([[x - 40, -300], [x + 40, -300], [x + 30, -330], [x - 30, -330]], stone)],
    [line([[x - 22, -40], [x + 22, -40]], '#B4813E', 8), line([[x - 17, -270], [x + 17, -270]], '#B4813E', 8), line([[x, -258], [x, -52]], shade(stone, -0.15), 5)])];
  const arch = (a, b) => [piece('arch', tube([[a, -322], [a + (b - a) * 0.25, -392], [(a + b) / 2, -424], [a + (b - a) * 0.75, -392], [b, -322]], [30, 26, 30, 26, 30], '#B4532E'),
    [dot((a + b) / 2, -424, 12, '#E8B438')])];
  return [...[-480, -240, 0, 240].flatMap((x) => arch(x, x + 240)), ...[-480, -240, 0, 240, 480].flatMap(pillar),
    piece('frieze', poly([[-560, -430], [560, -430], [560, -486], [-560, -486]], '#1F6B63'), [...Array(22)].map((_, i) => dot(-525 + i * 50, -458, 11, '#E8B438')))];
}

function throne() {
  return [piece('throne', [blob([[-78, 0], [-86, -170], [-52, -226], [0, -250], [52, -226], [86, -170], [78, 0]], '#B8861E', 0.4)],
    [blob([[-56, -20], [-62, -164], [0, -222], [62, -164], [56, -20]], '#8E2A36', 0.4), dot(0, -236, 10, '#C4332B')])];
}

/* ---- Blue Jackal pilot ---- */
function dyeHouse() {
  const wall = '#B9774C';
  const open = '#2A1A22';
  return [
    piece('wall', poly([[-190, 10], [-190, -300], [190, -300], [190, 10]], wall),
      [...[[-150, -250], [-96, -118], [120, -262], [150, -96], [-20, -276], [40, -60]].map(([x, y]) => line([[x - 18, y], [x + 18, y]], shade(wall, -0.2), 5)),
        poly([[-60, -92], [-60, -204], [48, -204], [48, -92]], '#F2B450'), poly([[-48, -104], [-48, -192], [36, -192], [36, -104]], open)]),
    piece('shutters', [poly([[-60, -204], [-104, -218], [-104, -78], [-60, -92]], '#6B4426'), poly([[48, -204], [92, -218], [92, -78], [48, -92]], '#6B4426')],
      [line([[-82, -206], [-82, -88]], '#4A2E1C', 3), line([[70, -206], [70, -88]], '#4A2E1C', 3)]),
    piece('sill', poly([[-74, -92], [62, -92], [58, -76], [-70, -76]], '#8A5230')),
    piece('roof', blob([[-228, -290], [-160, -362], [0, -392], [160, -362], [228, -290], [0, -310]], '#8A6A34', 0.5),
      [...Array(15)].map((_, i) => line([[-196 + i * 28, -300 - (i % 2) * 4], [-172 + i * 25, -356 + Math.abs(i - 7) * 4]], '#B9964E', 4))),
  ];
}

function clothLine() {
  const cloth = (x, c, h) => piece('cloth', blob([[x - 34, -214], [x + 34, -214], [x + 30, -214 + h], [x + 4, -202 + h], [x - 30, -214 + h]], c, 0.35),
    [line([[x - 12, -206], [x - 14, -226 + h]], shade(c, -0.22), 3), line([[x + 14, -206], [x + 12, -222 + h]], shade(c, -0.22), 3)]);
  return [
    piece('posts', [tube([[-136, 6], [-136, -232]], [14, 12], '#5E3A22'), tube([[136, 6], [136, -232]], [14, 12], '#5E3A22')]),
    cloth(-80, '#2E4FA8', 130), cloth(0, '#B4306A', 112), cloth(80, '#E8A62A', 124),
    piece('rope', tube([[-136, -222], [0, -208], [136, -222]], [5, 5, 5], '#D9C08A')),
  ];
}

const dyePot = (dye = '#B4306A') => [piece('pot', blob([[-26, -56], [26, -56], [22, -46], [40, -26], [24, 0], [-24, 0], [-40, -26], [-22, -46]], '#9A5630'),
  [oval(0, -55, 25, 7, dye), line([[-36, -26], [0, -18], [36, -26]], '#E8C48A', 4)])];

const INDIGO = '#24408E';
const vatBack = () => [piece('vat-back', oval(0, -90, 96, 22, '#7A4A28'), [oval(0, -90, 86, 17, INDIGO)])];
function vatFront() {
  const wood = '#8A5630';
  const lower = 'M-92 -90C-92 -77 -51 -66 0 -66C51 -66 92 -77 92 -90C70 -96 52 -84 30 -89C10 -94 -10 -83 -34 -89C-56 -94 -72 -85 -92 -90';
  return [
    piece('vat-liquid', [], [path(`${lower}Z`, INDIGO), line([[-62, -86], [-40, -82], [-18, -84]], '#6E90D8', 3), line([[24, -80], [44, -84], [66, -83]], '#6E90D8', 3)], { outline: 0 }),
    piece('vat-body', path('M-96 -90C-96 -77.8 -53 -68 0 -68C53 -68 96 -77.8 96 -90L86 -8C60 6 -60 6 -86 -8Z', wood),
      [...[-54, -18, 18, 54].map((x) => line([[x, -66], [x * 0.9, -2]], shade(wood, -0.25), 3)), line([[-92, -56], [0, -34], [92, -56]], '#4A3020', 8), line([[-87, -22], [0, -2], [87, -22]], '#4A3020', 8),
        blob([[-70, -76], [-52, -74], [-54, -40], [-62, -30], [-70, -42]], INDIGO), blob([[34, -70], [52, -72], [48, -52], [42, -44], [36, -54]], INDIGO)]),
  ];
}

const drops = (color = '#2E4FA8') => [piece('drops', [[-92, -22, 7], [-76, -52, 5], [74, -50, 6], [96, -20, 8], [60, -74, 4]].map(([x, y, r]) =>
  blob([[x, y - r * 1.7], [x + r, y], [x, y + r], [x - r, y]], color, 0.8)), [], { outline: 1.6 })];

const lowWall = () => {
  const c = '#9A5E3E';
  return [piece('lowwall', blob([[-170, 8], [-170, -62], [-110, -72], [-40, -64], [40, -74], [110, -64], [170, -70], [170, 8]], c, 0.3),
    [...[[-128, -42], [-62, -22], [4, -46], [70, -20], [128, -44]].map(([x, y]) => line([[x - 22, y], [x + 22, y]], shade(c, -0.25), 5))])];
};

function rock() {
  const c = '#9A8E7C';
  return [piece('rock', blob([[-128, 8], [-112, -44], [-82, -80], [-20, -90], [58, -88], [104, -62], [130, 8]], c, 0.55),
    [blob([[-80, -80], [-20, -88], [56, -86], [88, -70], [10, -72], [-60, -66]], shade(c, 0.25)), line([[-60, -50], [-44, -26], [-58, -4]], shade(c, -0.25), 4), line([[52, -56], [74, -34], [68, -8]], shade(c, -0.25), 4),
      blob([[-126, 6], [-104, -26], [-78, -6], [-52, -16], [-34, 6]], '#5C8A3A')])];
}

/* offering on a leaf plate: a haunch for the "choicest game" */
const offering = () => [
  piece('leaf', blob([[-58, -4], [-20, -18], [34, -16], [62, -4], [20, 8], [-30, 7]], '#5C8A3A', 0.8), [line([[-52, -3], [0, -5], [56, -4]], '#8FBF5E', 3)]),
  piece('meat', [oval(-6, -22, 30, 19, '#B4523A', -12), tube([[16, -28], [44, -38]], [11, 9], '#F2E6CC'), dot(46, -44, 7, '#F2E6CC'), dot(50, -34, 7, '#F2E6CC')], [oval(-14, -29, 13, 6, '#D9806A', -12)]),
];

/* rings of sound coming from a howl */
const howlLines = (color = '#FFF1C8') => [piece('howl', [0, 1, 2].map((i) => {
  const r = 26 + i * 22;
  return tube([[r * 0.5, -r * 0.87], [r * 0.87, -r * 0.5], [r, 0]], [5, 9 - i, 5], color);
}), [], { outline: 1.4 })];

/* ---- caves, water, village ---- */
function den() {
  const c = '#8A7260';
  return [
    piece('mound', blob([[-230, 10], [-220, -110], [-170, -220], [-70, -270], [40, -262], [140, -200], [206, -100], [220, 10]], c, 0.6),
      [blob([[-170, -220], [-70, -268], [30, -260], [-40, -232], [-120, -204]], shade(c, 0.22)), line([[-180, -80], [-150, -130], [-160, -170]], shade(c, -0.25), 5), line([[150, -60], [172, -104], [150, -150]], shade(c, -0.25), 5)]),
    piece('mouth', blob([[-110, 10], [-104, -110], [-56, -176], [20, -184], [88, -128], [108, 10]], '#231620', 0.55), [], { outline: 4 }),
    piece('moss', [dot(-204, -26, 30, '#4E7A3A'), dot(-168, -10, 24, '#4E7A3A'), dot(196, -18, 28, '#4E7A3A')]),
  ];
}

const STONE = '#A89880';
const WELL_WATER = '#1F4A6E';
const wellBack = () => [piece('well-back', oval(0, -96, 150, 46, STONE), [oval(0, -96, 128, 36, WELL_WATER), line([[-92, -108], [-40, -122], [30, -124]], '#5E8AB4', 4)])];
function wellFront() {
  const bricks = [];
  for (let row = 0; row < 3; row++) {
    for (let i = 0; i < 6; i++) {
      const x = -120 + i * 46 + (row % 2) * 22;
      const y = -38 + row * 18 - Math.abs(x) * -0.02;
      bricks.push(line([[x - 15, y], [x + 15, y]], shade(STONE, -0.3), 4));
    }
  }
  return [
    piece('well-wall', path('M-150 -96C-150 -70.6 -83 -50 0 -50C83 -50 150 -70.6 150 -96L142 -6C100 14 -100 14 -142 -6Z', STONE), bricks),
    piece('well-rim', path('M-150 -96C-150 -70.6 -83 -50 0 -50C83 -50 150 -70.6 150 -96L128 -96C128 -76 71 -60 0 -60C-71 -60 -128 -76 -128 -96Z', shade(STONE, 0.18))),
  ];
}

/* rose-apple (jamun) tree with a sitting branch at height `perch`, reaching right */
function jamunTree({ perch = 190, red = false } = {}) {
  const wood = '#6B4426';
  const leaf = '#3F6B3A';
  const crown = [[-30, -330, 100], [-120, -280, 72], [70, -320, 80], [150, -300, 56], [-80, -350, 70]];
  const fruit = [[-120, -256], [-64, -292], [-6, -260], [44, -296], [96, -272], [156, -270], [-40, -372], [60, -352], [-130, -312]];
  return [
    piece('trunk', [tube([[-30, 10], [-44, -130], [-30, -280]], [62, 42, 30], wood), tube([[-40, -perch + 20], [40, -perch + 4], [120, -perch + 8], [186, -perch - 12]], [30, 22, 18, 9], wood)]),
    piece('crown', crown.map(([x, y, r]) => dot(x, y, r, leaf)), crown.map(([x, y, r]) => oval(x - r * 0.2, y - r * 0.3, r * 0.5, r * 0.3, shade(leaf, 0.16), -20))),
    piece('jamun', fruit.flatMap(([x, y]) => [oval(x, y, 9, 12, red ? '#C4332B' : '#5A2A72'), oval(x + 15, y + 8, 8, 11, red ? '#E4572E' : '#7A3A8E')]), fruit.map(([x, y]) => dot(x - 3, y - 4, 2.6, red ? '#FFC4B4' : '#D8B4E8')), { outline: 1.4 }),
  ];
}

const fruit = () => [piece('fruit', [oval(-16, -10, 10, 13, '#5A2A72', -14), oval(8, -9, 9, 12, '#7A3A8E', 16), oval(30, -8, 8, 11, '#5A2A72')], [dot(-19, -15, 2.8, '#D8B4E8'), dot(5, -14, 2.6, '#D8B4E8')], { outline: 1.6 })];

/* a strip of water with wave lines; its bottom hides whatever stands in it */
function waves(color = '#3E86B0', height = 40) {
  const top = [];
  for (let i = 0; i <= 28; i++) top.push([-700 + i * 50, -height - (i % 2 ? 9 : 0)]);
  const crest = [];
  for (let i = 0; i < 17; i++) {
    const x = -660 + i * 80 + (i % 2) * 22;
    const y = -height * (i % 2 ? 0.62 : 0.28);
    crest.push(line([[x - 22, y], [x, y - 8], [x + 22, y]], shade(color, 0.4), 4));
  }
  return [piece('water', blob([[-700, 14], ...top, [700, 14]], color, 0.9), crest, { outline: 2 })];
}

/* cracked mud, drawn from above and laid flat on the ground */
function cracks(color = '#6E4A2C') {
  const seg = [];
  for (let i = 0; i < 26; i++) {
    const x = -460 + ((i * 137) % 920);
    const y = -240 + ((i * 89) % 480);
    seg.push(tube([[x, y], [x + 34, y + 22], [x + 48, y + 70]], [7, 6, 2], color), tube([[x + 34, y + 22], [x + 82, y + 6]], [5, 2], color));
  }
  return [piece('cracks', seg, [], { outline: 0 })];
}

const reeds = (color = '#B9954A') => [
  piece('reeds', [-44, -22, 0, 20, 42].map((x, i) => tube([[x * 0.4, 6], [x * 0.8, -50 - (i % 2) * 26], [x * 1.3, -84 - (i % 3) * 20]], [9, 6, 3], color)), [], { outline: 1.6 }),
  piece('heads', [[-29, -76], [26, -102]].map(([x, y]) => oval(x, y, 7, 18, '#7A4E2A', x < 0 ? -12 : 12)), [], { outline: 1.4 }),
];

const puddle = () => [piece('puddle', blob([[-130, -10], [-60, -34], [40, -26], [128, -4], [70, 24], [-50, 20]], '#6E8A8A', 0.9), [line([[-80, -4], [-30, -12], [20, -8]], '#B4CCC4', 4)])];

function hut(wall = '#C9945E') {
  return [
    piece('hut', poly([[-58, 6], [-54, -78], [54, -78], [58, 6]], wall), [poly([[-16, 4], [-14, -46], [14, -46], [16, 4]], '#5E3A22')]),
    piece('thatch', blob([[-84, -70], [-40, -122], [0, -142], [40, -122], [84, -70], [0, -84]], '#B9964E', 0.45), [-44, -22, 0, 22, 44].map((x) => line([[x, -80], [x * 0.5, -122]], '#8A6A34', 3))),
  ];
}

/* the stick the geese carry, centred, `length` wide */
const stick = (length = 340) => [piece('stick', tube([[-length / 2, 0], [0, 3], [length / 2, 0]], [11, 13, 11], '#8A5A32'), [line([[-length / 4, -1], [length / 5, 1]], '#C4905A', 3)])];

const sun = () => [piece('glow', dot(0, 0, 92, '#FFE9A0'), [], { outline: 0 }), piece('sun', dot(0, 0, 62, '#FFF8D8'), [], { outline: 0 })];

const fallLines = (color = '#7E93A4') => [piece('speed', [[-46, 70, -3], [0, 104, 0], [48, 62, 3]].map(([x, len, lean]) => tube([[x, -len], [x + lean, -len / 2], [x + lean * 2, 0]], [1, 4, 2], color)), [], { outline: 0 })];

/* ---- battlefield ---- */
const IRON = '#8E949C';
const shield = () => [piece('shield', oval(0, -34, 44, 40, '#8A5A32', -14), [oval(0, -34, 30, 27, '#B4532E', -14), dot(0, -34, 11, '#E8B438'), line([[18, -66], [6, -50], [16, -40]], '#3A2417', 3)])];
const brokenSpear = () => [
  piece('shaft', [tube([[-30, 4], [20, -104]], [9, 8], '#6B4426'), tube([[34, -2], [96, -14]], [8, 8], '#6B4426')]),
  piece('tip', blob([[22, -132], [34, -106], [20, -96], [10, -108]], IRON, 0.5)),
];
const fallenHelmet = () => [piece('helmet', blob([[-34, 2], [-30, -30], [0, -48], [30, -30], [34, 2], [0, -8]], IRON, 0.6), [line([[-32, -6], [0, -16], [32, -6]], '#C99A2A', 5), line([[0, -46], [8, -62]], '#B4232C', 6)])];
function wheel() {
  const spokes = [0, 1, 2, 3, 4].map((i) => {
    const a = (i / 8) * Math.PI * 2 + Math.PI * 0.95;
    return tube([[0, -4], [Math.cos(a) * 76, -4 + Math.sin(a) * 76]], [9, 7], '#7A4E2A');
  });
  const rimPts = [...Array(9)].map((_, i) => {
    const a = Math.PI * (0.92 + i * 0.145);
    return [Math.cos(a) * 80, -4 + Math.sin(a) * 80];
  });
  return [piece('wheel', [...spokes, tube(rimPts, rimPts.map(() => 14), '#7A4E2A'), dot(0, -6, 18, '#5E3A22')])];
}
const thornBush = () => {
  const c = '#7A5A34';
  return [piece('thorns', [[-60, -50], [-30, -86], [4, -64], [34, -92], [62, -46]].flatMap(([x, y]) => [tube([[x * 0.2, 6], [x * 0.7, y * 0.6], [x, y]], [9, 6, 2], c), tube([[x * 0.7, y * 0.6], [x * 0.7 + (x < 0 ? -22 : 22), y * 0.72]], [5, 1], c)]), [], { outline: 1.4 })];
};
const dryLeaves = () => [piece('leaves', [[-90, -6, 20], [-44, -2, -30], [6, -8, 40], [52, -3, -14], [96, -6, 28]].map(([x, y, a]) => oval(x, y, 14, 7, x % 4 ? '#C4782E' : '#A85A24', a)), [], { outline: 1.4 })];

/* war drum lying on its side; torn = hide split open on an empty inside */
function drum({ torn = false } = {}) {
  const wood = '#9A3A28';
  const face = '#E8D3A8';
  const out = [
    piece('barrel', blob([[-6, -4], [-96, -14], [-124, -92], [-96, -170], [-6, -186], [24, -96]], wood, 0.6),
      [...[-146, -104, -62, -30].map((y, i) => line([[-108 + (i % 2) * 8, y], [-50, y + 22], [8, y]], '#E8B438', 4)), line([[-88, -170], [-104, -92], [-88, -16]], '#5E2418', 7)]),
    piece('hide', oval(0, -96, 66, 92, face), [oval(0, -96, 52, 76, shade(face, -0.08)), ...[...Array(12)].map((_, i) => dot(Math.cos((i / 12) * 6.283) * 60, -96 + Math.sin((i / 12) * 6.283) * 85, 5, '#6B4426'))]),
  ];
  if (torn) {
    out.push(piece('hole', poly([[-6, -150], [4, -138], [16, -142], [18, -126], [32, -116], [24, -102], [34, -86], [22, -76], [26, -58], [10, -58], [4, -44], [-8, -54], [-22, -48], [-24, -66], [-36, -76], [-28, -90], [-36, -106], [-22, -114], [-24, -132], [-10, -134]], '#2A1710'), [], { outline: 2.4 }));
    out.push(piece('flaps', [poly([[-24, -132], [-4, -120], [-22, -114]], face), poly([[34, -86], [12, -88], [22, -76]], face), poly([[-22, -48], [-12, -68], [-8, -54]], face)], [], { outline: 1.8 }));
  }
  return out;
}
const creeper = () => [
  piece('vine', [tube([[110, -330], [60, -270], [20, -230], [-4, -176]], [12, 9, 7, 3], '#4E6B2E'), tube([[70, -282], [72, -216], [46, -160]], [8, 6, 3], '#4E6B2E')]),
  piece('vineleaves', [[96, -322, 30], [62, -280, -40], [34, -242, 25], [4, -196, -30], [72, -228, 60], [54, -176, -20]].map(([x, y, a]) => oval(x, y, 17, 9, '#6E9B3F', a)), [], { outline: 1.4 }),
];

/* ---- home ---- */
function room({ night = false } = {}) {
  const wall = '#D9A86C';
  const sky = night ? '#1B2250' : '#BFE0E4';
  return [
    piece('wall', poly([[-620, 10], [-620, -520], [620, -520], [620, 10]], wall), [poly([[-620, 10], [-620, -66], [620, -66], [620, 10]], '#A8643C'), line([[-620, -66], [620, -66]], '#E8B438', 6)], { outline: 0 }),
    piece('window', poly([[110, -170], [110, -296], [150, -330], [230, -330], [270, -296], [270, -170]], '#6B4426'), [poly([[124, -184], [124, -290], [156, -316], [224, -316], [256, -290], [256, -184]], sky), ...(night ? [dot(160, -282, 14, '#FDF1C4'), dot(224, -292, 3, '#FFFDF2'), dot(212, -216, 3, '#FFFDF2')] : []), line([[190, -314], [190, -186]], '#6B4426', 7), line([[126, -250], [254, -250]], '#6B4426', 7)]),
    piece('niche', poly([[-250, -190], [-250, -262], [-218, -290], [-186, -262], [-186, -190]], '#8A5230'), [oval(-218, -204, 20, 8, '#B4653A'), blob([[-224, -212], [-218, -240], [-210, -212]], '#F9C440')]),
    piece('toran', [...Array(23)].map((_, i) => dot(-528 + i * 48, -386 + (i % 2) * 14, 11, i % 2 ? '#E4572E' : '#F2A51A')), [], { outline: 1.4 }),
  ];
}
function cradle() {
  const wood = '#8A5230';
  const skin = '#D9A06C';
  return [
    piece('posts', [tube([[-76, 4], [-70, -104]], [12, 10], wood), tube([[76, 4], [70, -104]], [12, 10], wood)]),
    piece('baby', [dot(-34, -74, 22, skin), blob([[-18, -78], [20, -82], [52, -70], [40, -56], [-16, -58]], '#E86A8A', 0.7)],
      [line([[-44, -76], [-39, -72], [-34, -76]], '#3A2417', 2.4), line([[-28, -76], [-23, -72], [-18, -76]], '#3A2417', 2.4), dot(-24, -66, 4.5, '#D9826E'), line([[-52, -88], [-40, -98], [-28, -94]], '#3A2417', 3)]),
    piece('bed', blob([[-82, -68], [-60, -34], [0, -26], [60, -34], [82, -68], [0, -56]], wood, 0.6), [line([[-66, -48], [0, -38], [66, -48]], '#E8B438', 4)]),
    piece('rockers', tube([[-96, -6], [-50, 6], [0, 9], [50, 6], [96, -6]], [8, 9, 10, 9, 8], wood)),
  ];
}
const waterPot = () => dyePot('#5AA0C4');
const tears = () => [piece('tears', [[0, 0, 6], [-8, 20, 5], [4, 40, 4]].map(([x, y, r]) => blob([[x, y - r * 1.8], [x + r, y], [x, y + r], [x - r, y]], '#8FD0F2', 0.8)), [], { outline: 1.2 })];

/* ---- lake ---- */
function lilyPads() {
  return [
    piece('pads', [[-80, 0, 36], [4, -4, 28], [80, 2, 32]].map(([x, y, r]) => oval(x, y, r, r * 0.32, '#4E8A3A')), [], { outline: 1.6 }),
    piece('lotus', [-1, 0, 1].map((i) => blob([[4, -6], [4 + i * 12 - 7, -24], [4 + i * 17, -36 + Math.abs(i) * 8], [4 + i * 10 + 7, -18]], i ? '#E68AA6' : '#D6618A')), [], { outline: 1.4 }),
  ];
}
/* drag-net: mesh hanging from a rope of floats, spanning width x height below y = 0 */
function net(width = 300, height = 150) {
  const mesh = [];
  const w = width / 2;
  for (let i = -5; i <= 5; i++) {
    const x = (i / 5) * w;
    mesh.push(line([[x, 0], [x * 0.9, height * 0.6], [x * 0.7, height]], '#E8D3A8', 2.6));
  }
  for (let j = 1; j <= 5; j++) {
    const y = (j / 5) * height;
    const half = w * (1 - (j / 5) * 0.3);
    mesh.push(line([[-half, y - 6], [0, y + 8], [half, y - 6]], '#E8D3A8', 2.6));
  }
  return [piece('net', tube([[-w, 0], [0, 10], [w, 0]], [7, 7, 7], '#8A6A45'), [...mesh, ...[-1, -0.5, 0, 0.5, 1].map((k) => dot(k * w, 8 - Math.abs(k) * 8, 11, '#B4653A'))], { outline: 1.6 })];
}

/* a narrow channel running from the pond back toward the river */
const channel = (color = '#2C5A8C') => [piece('channel', blob([[-70, 10], [-34, -40], [-52, -84], [-30, -116], [-8, -112], [-18, -84], [12, -38], [64, 10]], color, 0.8),
  [line([[-20, -8], [0, -16], [22, -10]], shade(color, 0.4), 3), line([[-30, -58], [-20, -64], [-8, -60]], shade(color, 0.4), 3)])];

/* ---- jungle magic ---- */
function lionSkeleton() {
  const bone = '#F1E9D2';
  const ribs = [-34, -14, 6, 26].map((x) => tube([[x, -92], [x + 12, -70], [x + 4, -46]], [8, 7, 3], bone));
  const leg = (x, bend) => [tube([[x, -78], [x + bend, -42], [x + 2, -6]], [11, 8, 8], bone), tube([[x + 2, -6], [x + 18, -4]], [8, 6], bone), dot(x + bend, -42, 7, bone)];
  return [
    piece('far-legs', [...leg(-46, -16), ...leg(40, 4)].map((x) => ({ ...x, fill: '#CFC6AC' })), [], { outline: 1.8 }),
    piece('spine', [tube([[-56, -86], [-10, -96], [40, -92], [66, -108]], [13, 11, 11, 13], bone), tube([[-56, -86], [-92, -74], [-100, -44], [-120, -34]], [10, 7, 6, 4], bone), ...ribs, oval(-56, -80, 17, 14, bone)], [], { outline: 1.8 }),
    piece('legs', [...leg(-62, -18), ...leg(54, 2)], [], { outline: 1.8 }),
    piece('skull', [blob([[60, -128], [88, -142], [114, -130], [136, -112], [132, -100], [106, -102], [84, -96], [64, -104]], bone, 0.7), tube([[78, -90], [104, -86], [128, -92]], [10, 9, 7], bone)],
      [oval(92, -122, 9, 8, '#3A2417'), dot(128, -111, 3.4, '#3A2417'), ...[0, 1, 2].map((i) => poly([[104 + i * 9, -102], [108 + i * 9, -92], [112 + i * 9, -102]], '#FFFDF2'))]),
  ];
}
const bonePile = () => [piece('bones', [[-60, -8, 30, -14], [-20, -4, 34, -18], [18, -14, 60, -2], [-44, -20, 6, -2]].flatMap(([a, b, c, d]) => [tube([[a, b], [c, d]], [8, 8], '#F1E9D2'), dot(a, b, 6.5, '#F1E9D2'), dot(c, d, 6.5, '#F1E9D2')]), [], { outline: 1.6 })];
const sparkles = (color = '#FFE27A') => [piece('sparkles', [[0, 0, 20], [38, -34, 13], [-34, -26, 10], [22, 30, 9], [64, 4, 8], [-14, -56, 8]].map(([x, y, r]) =>
  poly([[x, y - r], [x + r * 0.25, y - r * 0.25], [x + r, y], [x + r * 0.25, y + r * 0.25], [x, y + r], [x - r * 0.25, y + r * 0.25], [x - r, y], [x - r * 0.25, y - r * 0.25]], color)), [], { outline: 1.4 })];

/* banyan with aerial roots and a sitting branch at height `perch`, reaching left */
function banyan({ perch = 200 } = {}) {
  const wood = '#7A5A3A';
  const leaf = '#2F5A3C';
  const crown = [[0, -350, 110], [-110, -310, 80], [110, -320, 86], [-190, -300, 52], [60, -380, 80]];
  return [
    piece('roots', [-96, 74, 120].map((x) => tube([[x, -290], [x + 6, -150], [x - 2, 6]], [9, 6, 8], '#8A6A48')), [], { outline: 1.4 }),
    piece('trunk', [tube([[10, 10], [0, -140], [8, -300]], [86, 58, 40], wood), tube([[0, -perch + 16], [-80, -perch + 2], [-170, -perch + 8]], [34, 24, 13], wood)],
      [line([[-14, -20], [-18, -130], [-10, -250]], shade(wood, -0.25), 5), line([[24, -30], [18, -120], [26, -220]], shade(wood, -0.25), 5)]),
    piece('crown', crown.map(([x, y, r]) => dot(x, y, r, leaf)), crown.map(([x, y, r]) => oval(x - r * 0.2, y - r * 0.3, r * 0.5, r * 0.3, shade(leaf, 0.16), -20))),
  ];
}

/* ---- the dreaming Brahmin ---- */
function cot() {
  const wood = '#8A5230';
  return [
    piece('cot-legs', [-150, 150].map((x) => tube([[x, -52], [x, 6]], [18, 14], wood))),
    piece('cot-bed', poly([[-170, -66], [170, -66], [170, -42], [-170, -42]], '#E8D3A8'), [...[...Array(15)].map((_, i) => line([[-158 + i * 22, -62], [-146 + i * 22, -46]], '#B4864A', 3)), line([[-170, -42], [170, -42]], wood, 7)]),
    piece('pillow', blob([[-166, -68], [-160, -90], [-112, -92], [-104, -68]], '#B4306A', 0.6)),
  ];
}
function potShape(x, y) {
  return blob([[x - 24, y - 34], [x + 24, y - 34], [x + 20, y - 24], [x + 42, y], [x + 26, y + 30], [x - 26, y + 30], [x - 42, y], [x - 20, y - 24]], '#B4653A');
}
const hangingPot = (rope = 100) => [
  piece('peg', [tube([[-26, -rope - 34], [14, -rope - 34]], [12, 12], '#5E3A22'), tube([[0, -rope - 34], [-22, -30]], [4, 4], '#D9C08A'), tube([[0, -rope - 34], [22, -30]], [4, 4], '#D9C08A')], [], { outline: 1.6 }),
  piece('pot', potShape(0, 0), [oval(0, -33, 22, 8, '#F5ECD2'), line([[-38, 2], [0, 10], [38, 2]], '#E8C48A', 4)]),
];
const brokenPot = () => [piece('shards', [
  blob([[-76, -4], [-62, -34], [-30, -46], [-40, -28], [-24, -18], [-42, -16], [-52, 8]], '#B4653A', 0.45),
  blob([[-12, -54], [6, -62], [30, -44], [14, -40], [16, -22], [4, -36]], '#B4653A', 0.45),
  blob([[34, -10], [52, -30], [72, -28], [78, 6], [60, 16], [64, -4], [52, -10]], '#B4653A', 0.45),
  blob([[-26, 22], [-2, 8], [20, 28], [2, 30], [-6, 20]], '#B4653A', 0.45)],
  [line([[-66, -16], [-48, -30]], '#E8C48A', 4), line([[56, -18], [70, -6]], '#E8C48A', 4)])];
const torn = () => [piece('rope', [tube([[-26, -96], [14, -96]], [12, 12], '#5E3A22'), tube([[0, -96], [-12, -50], [-6, -22]], [4, 4, 4], '#D9C08A'), tube([[0, -96], [16, -60], [30, -44]], [4, 4, 4], '#D9C08A')], [], { outline: 1.6 })];
const barley = () => [piece('barley', [...Array(70)].map((_, i) => {
  const x = ((i * 53) % 190) - 95;
  const y = ((i * 97) % 200) - 40 + Math.abs(x) * 0.3;
  return oval(x, y, 5.2, 3.2, '#FFF3D0', (i * 41) % 180);
}), [], { outline: 0.9 })];

/* thought cloud; its tail points down-left to the sleeper */
function dreamCloud() {
  const c = '#FFF9EE';
  const bumps = [[-190, -10, 78], [-110, -66, 92], [10, -88, 100], [130, -64, 94], [196, -6, 76], [120, 40, 80], [0, 52, 90], [-110, 42, 82]];
  return [
    piece('cloud', [oval(0, -14, 220, 100, c), ...bumps.map(([x, y, r]) => dot(x, y, r, c))], []),
    piece('puffs', [dot(-216, 112, 26, c), dot(-244, 152, 15, c), dot(-262, 180, 9, c)]),
  ];
}
function mansion() {
  const wall = '#E8C48A';
  const floors = [0, 1, 2, 3].map((i) => piece('floor', poly([[-52 + i * 5, -i * 34], [52 - i * 5, -i * 34], [52 - i * 5, -i * 34 - 34], [-52 + i * 5, -i * 34 - 34]], wall),
    [-30, 0, 30].map((x) => poly([[x - 7, -i * 34 - 5], [x - 7, -i * 34 - 21], [x, -i * 34 - 28], [x + 7, -i * 34 - 21], [x + 7, -i * 34 - 5]], '#8E2A36'))));
  return [...floors, piece('dome', blob([[-36, -136], [-26, -164], [0, -184], [26, -164], [36, -136]], '#2D8A66', 0.8), [dot(0, -188, 6, '#E8B438')])];
}

/* ---- the crane's rock ---- */
function boneRock() {
  const c = '#34303A';
  return [piece('crag', poly([[-200, 10], [-170, -60], [-130, -52], [-96, -116], [-52, -96], [-18, -150], [34, -128], [72, -144], [112, -84], [150, -96], [196, 10]], c),
    [line([[-96, -116], [-80, -60], [-104, -10]], shade(c, 0.25), 4), line([[34, -128], [20, -66], [44, -16]], shade(c, 0.25), 4), line([[112, -84], [130, -40]], shade(c, 0.25), 4)])];
}
function fishBones() {
  const b = '#F4EEDC';
  const fish = (x, y, a) => {
    const cos = Math.cos(a);
    const sin = Math.sin(a);
    const at = (u, v) => [x + u * cos - v * sin, y + u * sin + v * cos];
    return [
      tube([at(-26, 0), at(20, 0)], [4, 4], b),
      ...[-14, -2, 10].map((u) => tube([at(u + 3, -11), at(u, 0), at(u + 3, 11)], [2, 4, 2], b)),
      poly([at(18, -9), at(36, 0), at(18, 9)], b), poly([at(-24, 0), at(-36, -10), at(-36, 10)], b),
    ];
  };
  return [piece('fishbones', [[-64, -6, 0.1], [-14, -22, -0.3], [40, -4, 0.2], [8, 12, -0.05], [-36, 18, 0.35], [70, 16, -0.25]].flatMap(([x, y, a]) => fish(x, y, a)), [], { outline: 1.2 })];
}

/* ---- the temple building site ---- */
function templeSite() {
  const stone = '#D9C4A0';
  const pillar = (x, h, cap) => [
    piece('pillar', poly([[x - 28, 8], [x + 28, 8], [x + 22, -h], [x - 22, -h]], stone), [line([[x - 25, -34], [x + 25, -34]], '#B48A5E', 8), line([[x, -48], [x, -h + 14]], shade(stone, -0.14), 5)]),
    ...(cap ? [piece('cap', poly([[x - 42, -h], [x + 42, -h], [x + 32, -h - 28], [x - 32, -h - 28]], stone))] : []),
  ];
  return [
    ...pillar(-250, 290, true), ...pillar(-90, 290, true),
    piece('lintel', poly([[-296, -318], [-44, -318], [-44, -352], [-296, -352]], '#C9AE86'), [...Array(8)].map((_, i) => dot(-272 + i * 30, -335, 7, '#B48A5E'))),
    ...pillar(90, 220, false), ...pillar(250, 130, false),
    piece('scaffold', [tube([[150, 8], [150, -270]], [11, 10], '#A87A42'), tube([[316, 8], [316, -270]], [11, 10], '#A87A42'), tube([[136, -168], [330, -168]], [10, 10], '#A87A42'), tube([[150, -170], [316, -262]], [7, 7], '#A87A42')], [], { outline: 1.6 }),
    piece('blocks', [poly([[-190, 8], [-190, -34], [-130, -34], [-130, 8]], stone), poly([[-168, -34], [-168, -70], [-112, -70], [-112, -34]], '#C9AE86')]),
  ];
}
/* half-sawn timber lying down; `gap` is the half-width of the saw slit in its top */
function log(gap = 34) {
  const bark = '#6E4A30';
  const cut = '#D9A86C';
  return [
    piece('log', poly([[-230, 6], [-236, -84], [-gap, -86], [-3, -16], [3, -16], [gap, -86], [222, -84], [228, 6]], bark),
      [...[[-180, -60], [-120, -26], [-70, -50], [80, -30], [140, -62], [190, -24]].map(([x, y]) => line([[x - 26, y], [x, y + 4], [x + 26, y]], shade(bark, -0.25), 5)),
        line([[-gap, -86], [-3, -16], [3, -16], [gap, -86]], cut, 9)]),
    piece('end', oval(228, -39, 24, 45, cut), [oval(228, -39, 15, 30, shade(cut, -0.1)), oval(228, -39, 7, 14, cut)]),
  ];
}
const wedge = () => [piece('wedge', poly([[-9, 0], [9, 0], [28, -88], [-28, -88]], '#E8B45E'), [line([[-18, -74], [18, -74]], '#B47A32', 5), line([[-2, -66], [0, -12]], '#B47A32', 4)])];
const chips = () => [piece('chips', [[-110, -6, 24], [-70, -2, -36], [-24, -10, 62], [30, -3, -18], [76, -9, 40], [118, -4, -52]].map(([x, y, a]) => oval(x, y, 15, 6, '#E8C48A', a)), [], { outline: 1.4 })];

/* ---- the cucumber field ---- */
function cucumbers() {
  const leaf = '#4E7A3A';
  const gourd = (x, y, a) => [piece('cucumber', oval(x, y, 34, 12, '#8FBF4E', a), [oval(x - 6, y - 4, 18, 3.4, '#C4E08A', a)], { outline: 2 })];
  return [
    piece('vines', [tube([[-130, -4], [-66, -26], [0, -8], [64, -30], [130, -6]], [7, 6, 6, 6, 4], '#3F5E2A')], [], { outline: 1.2 }),
    piece('leaves', [[-110, -30, 24], [-56, -44, -20], [6, -34, 14], [62, -50, -26], [114, -28, 18]].map(([x, y, r]) => dot(x, y, Math.abs(r) + 6, leaf)),
      [[-110, -30], [-56, -44], [6, -34], [62, -50], [114, -28]].map(([x, y]) => line([[x - 14, y + 6], [x, y - 2], [x + 14, y - 10]], shade(leaf, 0.3), 3)), { outline: 1.6 }),
    ...gourd(-86, -8, 14), ...gourd(-6, -4, -10), ...gourd(80, -10, 20),
    piece('flowers', [dot(-30, -56, 8, '#F9C440'), dot(40, -26, 7, '#F9C440')], [], { outline: 1.4 }),
  ];
}
function fence(width = 300) {
  const c = '#9A7240';
  const n = Math.max(3, Math.round(width / 70));
  const posts = [...Array(n + 1)].map((_, i) => -width / 2 + (i * width) / n);
  return [piece('fence', [...posts.map((x, i) => tube([[x, 8], [x + (i % 2 ? 3 : -3), -96 - (i % 3) * 8]], [13, 9], c)), tube([[-width / 2 - 12, -34], [width / 2 + 12, -40]], [9, 9], c), tube([[-width / 2 - 12, -72], [width / 2 + 12, -68]], [9, 9], c)])];
}
/* wooden mortar on a rope; the rope runs up to (nx, ny), the animal's neck */
function mortar(nx = -40, ny = -140) {
  const wood = '#8A5230';
  return [
    piece('tie', [tube([[0, -78], [nx * 0.5 - 8, (ny - 78) / 2 + 14], [nx, ny]], [6, 6, 6], '#E8D3A8')], [], { outline: 1.8 }),
    piece('mortar', blob([[-38, -80], [38, -80], [30, -54], [16, -40], [28, -20], [40, 4], [-40, 4], [-28, -20], [-16, -40], [-30, -54]], wood, 0.35),
      [oval(0, -78, 30, 8, '#4A2E1C'), line([[-28, -58], [28, -58]], '#E8B438', 4), line([[-30, -12], [30, -12]], '#E8B438', 4)]),
  ];
}

/* ---- the crows' banyan ---- */
const hollow = () => [piece('hollow', oval(0, -50, 46, 58, '#5E3A22'), [oval(0, -48, 34, 46, '#1E120C')])];
function nest(chicks = true) {
  const twig = '#B4864A';
  const chick = (x, y) => [piece('chick', dot(x, y, 15, '#7A747E'), [dot(x - 4, y - 4, 3.6, '#1E120C'), poly([[x + 8, y - 8], [x + 24, y - 12], [x + 12, y]], '#F2A51A'), poly([[x + 9, y + 2], [x + 22, y + 6], [x + 10, y + 8]], '#F2A51A')], { outline: 1.6 })];
  return [...(chicks ? [...chick(-22, -34), ...chick(4, -42), ...chick(28, -32)] : []),
    piece('nest', blob([[-52, -30], [0, -22], [52, -30], [36, -2], [0, 6], [-36, -2]], twig, 0.7), [-30, -8, 16].map((x) => line([[x - 18, -14], [x + 20, -8]], '#7A5A32', 4)))];
}
const necklace = () => [piece('necklace', [
  ...[...Array(15)].map((_, i) => dot(Math.cos((i / 14) * Math.PI) * 30, -34 + Math.sin((i / 14) * Math.PI) * 32, 6, '#F2C12E')),
  poly([[-10, -2], [0, -14], [10, -2], [0, 16]], '#D9382A')], [dot(0, -3, 3, '#FFE9A0')], { outline: 1.6 })];

/* ---- Jataka: the golden bowl ---- */
/* gold = 0 sooty, 0.5 scratched to show gold, 1 fully clean */
function bowl(gold = 0) {
  const body = gold === 1 ? '#F2B82E' : '#5A4A40';
  const shine = [];
  if (gold === 1) shine.push(oval(-20, -20, 12, 5, '#FFF0B0', -18), line([[-38, -12], [0, -4], [38, -12]], '#B8851E', 4));
  else {
    shine.push(oval(-18, -14, 9, 6, '#3A2E28'), oval(22, -20, 7, 5, '#7A685A'), oval(6, -8, 8, 4, '#3A2E28'));
    if (gold) shine.push(line([[-14, -26], [2, -14], [18, -24]], '#FFD24A', 7), line([[-6, -12], [12, -16]], '#FFD24A', 5));
  }
  return [piece('bowl', blob([[-48, -34], [48, -34], [34, -4], [16, 4], [-16, 4], [-34, -4]], body, 0.6), [oval(0, -34, 46, 9, gold === 1 ? '#C98F18' : '#2E241E'), ...shine])];
}
const brassware = () => [
  piece('brass-tall', blob([[18, -86], [52, -86], [46, -66], [66, -34], [52, 2], [18, 2], [4, -34], [24, -66]], '#D9A22E'), [line([[10, -32], [35, -24], [60, -32]], '#8E6414', 4), oval(35, -85, 16, 5, '#8E6414')]),
  piece('brass-round', blob([[-62, -52], [-26, -52], [-30, -42], [-12, -22], [-26, 4], [-62, 4], [-76, -22], [-58, -42]], '#C4862A'), [line([[-72, -20], [-44, -14], [-16, -20]], '#F2CF6A', 4)]),
  piece('plate', oval(2, 6, 30, 9, '#E8B438'), [oval(2, 5, 18, 4, '#FFE08A')], { outline: 1.6 }),
];
const coins = () => {
  const at = [[-34, -6], [-10, -4], [16, -7], [40, -5], [-22, -18], [4, -20], [28, -18], [-8, -32]];
  return [...at.map(([x, y]) => piece('coin', oval(x, y, 15, 9, '#AEB8C4'), [oval(x, y - 1, 9, 5, '#E8EEF4')], { outline: 1.8 }))];
};
/* flat ferry boat, hull from x -150 to 150, deck at y -30 */
function boat() {
  const wood = '#8A5230';
  return [
    piece('mast', [tube([[40, -24], [40, -190]], [9, 7], '#5E3A22')]),
    piece('sail', blob([[44, -184], [112, -130], [96, -80], [44, -66]], '#F4E6C4', 0.4), [line([[48, -150], [90, -120]], '#C9B48A', 3), line([[48, -112], [92, -96]], '#C9B48A', 3)]),
    piece('hull', blob([[-170, -52], [-120, -30], [120, -30], [172, -56], [128, 6], [-124, 6]], wood, 0.25), [line([[-134, -18], [132, -18]], '#5E3418', 5), line([[-128, -4], [124, -4]], '#E8B438', 4)]),
  ];
}
/* the executioner's block and a dropped cleaver */
const block = () => [piece('block', poly([[-46, 6], [-52, -58], [52, -58], [46, 6]], '#7A4E2A'), [line([[-20, -50], [-24, -4]], '#4A2E1C', 4), line([[18, -50], [22, -4]], '#4A2E1C', 4)]),
  piece('top', oval(0, -58, 52, 13, '#D9A86C'), [oval(0, -58, 32, 7, '#C4905A'), oval(0, -58, 12, 3, '#D9A86C')])];
const cleaver = () => [piece('cleaver', [poly([[-10, -34], [46, -22], [42, 4], [-14, -6]], '#BFC6CE'), tube([[-10, -22], [-46, -30]], [13, 11], '#6B4426')], [line([[-6, -12], [38, -2]], '#E8EEF4', 3)], { outline: 2 })];
/* snow mountains for a Himalayan lake */
function peaks() {
  const rockC = '#7E8FAE';
  const tops = [[-430, -250], [-150, -330], [150, -270], [430, -310]];
  return [
    piece('range', poly([[-760, 20], ...[[-600, -60], tops[0], [-290, -120], tops[1], [0, -140], tops[2], [290, -130], tops[3], [600, -70]], [760, 20]], rockC),
      tops.map(([x, y]) => poly([[x, y], [x + 62, y + 62], [x + 28, y + 52], [x + 4, y + 74], [x - 26, y + 50], [x - 60, y + 60]], '#F4F8FF')), { outline: 0 }),
  ];
}

/* ---- Jataka: barley field, torches, the lion skin ---- */
const barleyStalks = () => {
  const stem = '#B99A3A';
  const at = [[-46, -62], [-28, -80], [-10, -66], [8, -88], [26, -70], [44, -78]];
  return [
    piece('stems', at.map(([x, y], i) => tube([[x * 0.6, 6], [x * 0.85, y * 0.55], [x + (i % 2 ? 5 : -5), y]], [6, 4, 3], stem)), [], { outline: 1.2 }),
    piece('ears', at.map(([x, y], i) => oval(x + (i % 2 ? 7 : -7), y - 10, 7, 17, '#E8C04A', i % 2 ? 22 : -22)),
      at.map(([x, y], i) => line([[x + (i % 2 ? 10 : -10), y - 22], [x + (i % 2 ? 19 : -19), y - 40]], '#F6DE8A', 2)), { outline: 1.4 }),
  ];
};
/* a torch, held at (0, 0) */
const torch = () => [
  piece('handle', tube([[0, 24], [0, -34]], [8, 10], '#6B4426'), [line([[-5, -24], [5, -24]], '#E8B438', 4)], { outline: 1.8 }),
  piece('flame', blob([[-14, -36], [-12, -60], [-4, -52], [2, -82], [9, -58], [16, -66], [14, -36], [0, -30]], '#F07A2A', 0.7), [blob([[-6, -38], [-2, -54], [3, -48], [6, -60], [8, -38]], '#FFD24A', 0.7)], { outline: 1.6 }),
];
/* a lion pelt hanging from the point it is gripped, (0, 0) */
function lionPelt() {
  const coat = '#D9A04A';
  const mane = '#9A4F20';
  const ruff = [...Array(16)].map((_, i) => {
    const a = (i / 16) * Math.PI * 2;
    const rad = i % 2 ? 28 : 37;
    return [Math.cos(a) * rad, 22 + Math.sin(a) * rad];
  });
  return [
    piece('hide', [blob([[-20, 40], [20, 40], [50, 62], [46, 74], [24, 70], [28, 112], [48, 134], [38, 142], [12, 128], [0, 132], [-12, 128], [-38, 142], [-48, 134], [-28, 112], [-24, 70], [-46, 74], [-50, 62]], coat, 0.5),
      tube([[0, 126], [8, 150], [24, 160]], [8, 7, 6], coat), dot(26, 161, 9, mane)], [line([[0, 62], [0, 118]], shade(coat, -0.2), 3)]),
    piece('mane', blob(ruff, mane, 0.75)),
    piece('mask', [dot(0, 24, 20, coat), dot(-15, 6, 7, coat), dot(15, 6, 7, coat)],
      [oval(-8, 20, 5, 3.4, '#3A2417', 16), oval(8, 20, 5, 3.4, '#3A2417', -16), poly([[-5, 30], [5, 30], [0, 36]], '#6B3A18')]),
  ];
}

/* ---- Jataka: the monkey king's mango tree and gorge ---- */
/* sitting branches: `perch` high reaching right, and a higher one reaching left */
function mangoTree({ perch = 170, bloom = false } = {}) {
  const wood = '#6B4426';
  const leaf = bloom ? '#5A7A4A' : '#2F6B3A';
  const crown = [[-30, -350, 104], [-128, -300, 76], [76, -340, 84], [150, -312, 56], [-84, -376, 72], [30, -392, 64]];
  const at = [[-150, -272], [-100, -318], [-62, -276], [-8, -316], [40, -284], [92, -318], [158, -288], [-36, -386], [66, -376], [-132, -336], [14, -268]];
  const extra = bloom
    ? piece('blossom', at.flatMap(([x, y]) => [-9, 0, 9].map((d, i) => dot(x + d, y + (i === 1 ? -8 : 0), 6.5, '#FFF6DC'))), at.map(([x, y]) => dot(x, y - 3, 3, '#E8A82A')), { outline: 1.2 })
    : piece('mango', at.map(([x, y], i) => blob([[x, y - 13], [x + 12, y - 5], [x + 9, y + 11], [x - 3, y + 15], [x - 11, y + 3]], i % 3 ? '#F2A51A' : '#F9C440', 0.9)), at.map(([x, y]) => dot(x - 4, y - 4, 3, '#FFE9A0')), { outline: 1.6 });
  return [
    piece('trunk', [tube([[-30, 10], [-46, -130], [-30, -290]], [70, 46, 32], wood),
      tube([[-40, -perch + 26], [36, -perch + 4], [112, -perch + 6], [186, -perch - 12]], [34, 24, 19, 10], wood),
      tube([[-42, -perch - 40], [-110, -perch - 66], [-180, -perch - 66]], [24, 17, 8], wood)],
      [line([[-52, -20], [-58, -110], [-46, -220]], shade(wood, -0.25), 5)]),
    piece('crown', crown.map(([x, y, r]) => dot(x, y, r, leaf)), crown.map(([x, y, r]) => oval(x - r * 0.2, y - r * 0.3, r * 0.5, r * 0.3, shade(leaf, 0.16), -20))),
    extra,
  ];
}
/* a flat-topped rock bank, `h` high, centred */
function cliff(h = 100, w = 260) {
  const c = '#7A6A5A';
  const x = w / 2;
  return [
    piece('rockface', poly([[-x - 14, 14], [-x + 6, -h * 0.4], [-x - 6, -h * 0.72], [-x + 2, -h], [x - 2, -h], [x + 6, -h * 0.72], [x - 6, -h * 0.4], [x + 14, 14]], c),
      [line([[-x * 0.55, -h * 0.82], [-x * 0.4, -h * 0.45], [-x * 0.6, -h * 0.1]], shade(c, -0.28), 5), line([[x * 0.5, -h * 0.7], [x * 0.34, -h * 0.4], [x * 0.56, -h * 0.08]], shade(c, -0.28), 5), line([[-x * 0.1, -h * 0.6], [x * 0.06, -h * 0.2]], shade(c, 0.22), 4)]),
    piece('turf', blob([[-x - 8, -h + 4], [-x * 0.5, -h - 8], [0, -h - 3], [x * 0.5, -h - 9], [x + 8, -h + 4], [x * 0.4, -h + 14], [-x * 0.4, -h + 13]], '#5C8A3A', 0.7)),
  ];
}
function bamboo() {
  const c = '#8FA84A';
  const stems = [[-34, -230, -8], [0, -270, 4], [32, -200, 12]];
  return [
    piece('culms', stems.map(([x, y, lean]) => tube([[x, 8], [x + lean * 0.5, y * 0.5], [x + lean, y]], [18, 15, 11], c)),
      stems.flatMap(([x, y, lean]) => [0.22, 0.46, 0.7].map((k) => line([[x + lean * k - 9, y * k], [x + lean * k + 9, y * k]], shade(c, -0.35), 3.4)))),
    piece('blades', stems.flatMap(([x, y, lean]) => [-1, 1].flatMap((s) => [oval(x + lean + s * 24, y + 6, 27, 7, '#5C8A3A', s * 22), oval(x + lean + s * 18, y + 40, 22, 6, '#6E9B3F', s * 36)])), [], { outline: 1.4 }),
  ];
}
/* a creeper rope between two points, given as heights above the ground, sagging a little */
const vineRope = (x1, y1, x2, y2, sag = 14) => {
  const mid = [(x1 + x2) / 2, -(y1 + y2) / 2 + sag];
  return [
    piece('rope', tube([[x1, -y1], mid, [x2, -y2]], [8, 8, 8], '#6E8A34'), [], { outline: 2 }),
    piece('ropeleaves', [0.3, 0.62].map((k, i) => oval(x1 + (x2 - x1) * k, -(y1 + (y2 - y1) * k) + sag * 0.8 + 9, 11, 6, '#6E9B3F', i ? -35 : 35)), [], { outline: 1.2 }),
  ];
};
const silk = () => [
  piece('sheet', blob([[-150, -4], [-118, -30], [0, -38], [118, -30], [150, -4], [104, 12], [0, 16], [-104, 12]], '#B4306A', 0.6),
    [blob([[-112, -8], [-90, -24], [0, -30], [90, -24], [112, -8], [0, 2]], '#D9558A', 0.6), line([[-142, -3], [0, 12], [142, -3]], '#E8B438', 5), ...[-110, -55, 0, 55, 110].map((x) => dot(x, 12 - Math.abs(x) * 0.06, 5, '#E8B438'))]),
];

/* a shrinking mud pond: draw 'back', then the fish, then 'front' */
function mudPool(part = 'back') {
  const mud = '#8A6238';
  if (part === 'front') {
    return [piece('lip', path('M-230 -34C-170 -6 -90 4 0 4C90 4 170 -6 230 -34C236 -6 200 16 130 24C40 34 -60 32 -140 22C-200 14 -236 -6 -230 -34Z', mud),
      [line([[-170, 6], [-150, 14], [-156, 22]], shade(mud, -0.3), 4), line([[40, 14], [64, 18], [76, 28]], shade(mud, -0.3), 4), line([[160, -2], [180, 6]], shade(mud, -0.3), 4)])];
  }
  return [piece('pool', oval(0, -34, 230, 44, mud), [oval(0, -28, 192, 32, '#5E8A86'), line([[-120, -34], [-80, -42], [-40, -38]], '#9AC0B8', 4), line([[70, -22], [104, -30], [140, -26]], '#9AC0B8', 4)])];
}

/* a crab's pincer closed round a neck at (0, 0); the arm starts at (ax, ay), below it */
const pincer = (ax = 0, ay = 66, coat = '#C94E34') => [piece('pincer', [
  tube([[ax, ay], [ax * 0.4 - 6, ay * 0.62], [0, 27]], [14, 13, 13], coat),
  tube([[0, 28], [-23, 12], [-22, -18], [-4, -27]], [15, 15, 12, 4], coat),
  tube([[0, 28], [22, 13], [22, -14], [7, -24]], [15, 13, 10, 3], coat),
], [line([[-23, 8], [-24, -12], [-12, -23]], shade(coat, 0.3), 3)])];

/* ---- Jataka: the lion's bone, the moon, the sandy road ---- */
/* a sharp bone splinter, centred, wedged between jaws */
const splinter = () => [piece('splinter', [tube([[-5, 34], [0, 0], [6, -34]], [9, 8, 7], '#F6F0DC'), dot(-9, 34, 7, '#F6F0DC'), dot(0, 37, 7, '#F6F0DC'), poly([[1, -32], [13, -34], [10, -52]], '#F6F0DC')], [], { outline: 2 })];
const mangoes = () => [
  piece('leaf', blob([[-54, -4], [-18, -16], [30, -14], [58, -3], [18, 8], [-28, 7]], '#4E8A3A', 0.8), [], { outline: 1.6 }),
  ...[[-26, -16], [2, -20], [30, -15], [-10, -36], [18, -34]].map(([x, y], i) => piece('mango', blob([[x, y - 15], [x + 14, y - 6], [x + 11, y + 11], [x - 3, y + 15], [x - 13, y + 3]], i % 2 ? '#F2A51A' : '#F9C440', 0.9), [dot(x - 5, y - 5, 3.4, '#FFE9A0')], { outline: 1.8 })),
];
/* a painter's brush; the grip is at (0, 0) and the tip points up and right */
const paintBrush = () => [piece('brush', [tube([[-12, 12], [40, -40]], [8, 7], '#8A5230'), blob([[38, -46], [60, -62], [52, -38], [44, -34]], '#E8B438', 0.7)], [line([[34, -34], [44, -44]], '#F0D070', 6)], { outline: 1.8 })];
/* covered bullock cart, facing right: bed at y -62, shaft reaching to the yoke */
function cart() {
  const wood = '#8A5230';
  const wheel = (x) => piece('wheel', dot(x, -38, 40, '#5E3A22'), [dot(x, -38, 29, '#C4905A'), ...[0, 1, 2, 3].map((i) => line([[x - Math.cos(i * 0.785) * 28, -38 - Math.sin(i * 0.785) * 28], [x + Math.cos(i * 0.785) * 28, -38 + Math.sin(i * 0.785) * 28]], '#5E3A22', 5)), dot(x, -38, 8, '#5E3A22')]);
  return [
    piece('shaft', tube([[60, -62], [120, -66], [176, -82]], [10, 9, 8], wood)),
    piece('canopy', blob([[-92, -68], [-86, -140], [-40, -170], [22, -168], [62, -134], [68, -68]], '#E8D3A8', 0.6), [-56, -16, 26].map((x) => line([[x - 8, -72], [x - 2, -126], [x + 4, -164]], '#B99A62', 4))),
    piece('bed', poly([[-104, -76], [84, -76], [76, -50], [-96, -50]], wood), [line([[-98, -64], [78, -64]], '#E8B438', 4)]),
    wheel(-24),
  ];
}
const stars = (color = '#FFF6D0') => [piece('stars', [...Array(34)].map((_, i) => {
  const rnd = (k) => Math.abs(Math.sin(i * k + k) * 43758.5453) % 1;
  const x = rnd(12.9898) * 940 - 470;
  const y = -rnd(78.233) * 190;
  const r = i % 7 === 0 ? 8 : i % 3 === 0 ? 4.6 : 3;
  return poly([[x, y - r], [x + r * 0.3, y - r * 0.3], [x + r, y], [x + r * 0.3, y + r * 0.3], [x, y + r], [x - r * 0.3, y + r * 0.3], [x - r, y], [x - r * 0.3, y - r * 0.3]], color);
}), [], { outline: 0 })];
const ashes = () => [
  piece('ash', blob([[-60, 2], [-30, -18], [10, -22], [48, -12], [66, 2], [0, 8]], '#8E8A86', 0.8), [dot(-20, -8, 5, '#B9B4AE'), dot(22, -10, 4, '#5E5A58')]),
  piece('burnt', [tube([[-36, -8], [24, -24]], [10, 9], '#2E2420'), tube([[-12, -24], [40, -6]], [9, 8], '#3A2C24')]),
];
const spade = () => [piece('spade', [tube([[0, -110], [0, -26]], [8, 9], '#8A5230'), tube([[-12, -112], [12, -112]], [7, 7], '#8A5230'), blob([[-20, -32], [20, -32], [16, 2], [0, 14], [-16, 2]], '#9AA0A8', 0.4)], [line([[0, -24], [0, 4]], '#C9CDD2', 3)])];
/* a sledgehammer; the grip is at (0, 0), the head up */
const hammer = () => [piece('hammer', [tube([[-4, 30], [6, -62]], [9, 9], '#8A5230'), poly([[-24, -88], [36, -82], [32, -52], [-28, -58]], '#7E848C')], [line([[-20, -80], [30, -75]], '#B9BEC4', 4)])];
/* water bursting upward from (0, 0), about `h` high */
function geyser(h = 300) {
  const water = '#4EA8D8';
  const light = '#BFE8F8';
  const arcs = [[-1, 112, 0.44], [1, 118, 0.4], [-1, 70, 0.6], [1, 66, 0.64]];
  const drop = ([x, k, r]) => blob([[x, -h * k - r * 1.7], [x + r, -h * k], [x, -h * k + r], [x - r, -h * k]], light, 0.8);
  return [
    piece('arcs', arcs.map(([side, w, k]) => tube([[0, -h * 0.82], [side * w * 0.45, -h * (k + 0.4)], [side * w * 0.82, -h * (k + 0.22)], [side * w, -h * k]], [26, 20, 13, 4], water))),
    piece('column', [tube([[0, 4], [-7, -h * 0.34], [5, -h * 0.62], [0, -h * 0.86]], [66, 42, 34, 38], water), dot(0, -h * 0.9, 27, water), dot(-24, -h * 0.85, 18, water), dot(25, -h * 0.86, 20, water), dot(8, -h * 0.97, 16, water)],
      [line([[-12, -20], [-18, -h * 0.36], [-4, -h * 0.6]], light, 8), line([[12, -h * 0.18], [6, -h * 0.46], [16, -h * 0.74]], light, 5), dot(-10, -h * 0.94, 9, light), dot(18, -h * 0.89, 6, light)]),
    piece('foam', [dot(-40, -4, 20, light), dot(-14, -14, 24, light), dot(18, -12, 22, light), dot(42, -3, 17, light)]),
    piece('spray', [[-124, 0.36, 8], [-96, 0.7, 6], [128, 0.32, 8], [100, 0.68, 6], [-46, 1.07, 7], [52, 1.06, 8], [4, 1.14, 6], [-134, 0.58, 5], [140, 0.55, 5], [-60, 0.3, 6], [64, 0.34, 6]].map(drop), [], { outline: 1.4 }),
  ];
}

/* a lion sitting face-on with its jaws wide open; the mouth spans y -206 to -114 */
function lionFront(mood = 'sad') {
  const coat = '#D9A04A';
  const light = '#F6E3B8';
  const mane = '#9A4F20';
  const ruff = [...Array(22)].map((_, i) => {
    const a = (i / 22) * Math.PI * 2;
    const rad = i % 2 ? 112 : 138;
    return [Math.cos(a) * rad, -188 + Math.sin(a) * rad];
  });
  const fang = (x, y, d, w = 8) => poly([[x - w, y], [x + w, y], [x, y + d]], '#FFFDF2');
  return [
    piece('tail', [tube([[70, -14], [130, -10], [152, -46], [140, -82]], [18, 14, 12, 10], coat), dot(139, -90, 17, mane)]),
    piece('haunches', [oval(-72, -40, 46, 44, coat), oval(72, -40, 46, 44, coat)]),
    piece('chest', blob([[-70, -140], [70, -140], [80, -40], [40, -6], [-40, -6], [-80, -40]], coat, 0.6), [oval(0, -66, 36, 46, light)]),
    piece('paws', [tube([[-44, -100], [-46, -14]], [34, 30], coat), tube([[44, -100], [46, -14]], [34, 30], coat), oval(-50, -10, 28, 15, coat), oval(50, -10, 28, 15, coat)],
      [-62, -50, -38, 38, 50, 62].map((x) => line([[x, -12], [x, 0]], '#3A2417', 2))),
    piece('mane', blob(ruff, mane, 0.75)),
    piece('ears', [dot(-74, -272, 27, coat), dot(74, -272, 27, coat)], [dot(-74, -270, 13, shade(coat, -0.28)), dot(74, -270, 13, shade(coat, -0.28))]),
    piece('face', blob([[-76, -256], [0, -286], [76, -256], [84, -184], [58, -112], [0, -94], [-58, -112], [-84, -184]], coat, 0.8), [
      ...eye(-34, -244, 10, mood), ...eye(34, -244, 10, mood),
      oval(-24, -213, 30, 20, light), oval(24, -213, 30, 20, light), poly([[-15, -228], [15, -228], [0, -210]], '#3A2417'),
      blob([[-48, -200], [0, -208], [48, -200], [56, -158], [36, -120], [0, -110], [-36, -120], [-56, -158]], '#7A2430', 0.8),
      oval(0, -127, 30, 14, '#D9707A'), fang(-30, -202, 24), fang(30, -202, 24), fang(0, -207, 10, 5), fang(-25, -117, -19, 7), fang(25, -117, -19, 7),
      ...[-1, 1].flatMap((d) => [-6, 6].map((dy) => line([[d * 46, -214 + dy], [d * 74, -216 + dy * 1.4], [d * 100, -212 + dy * 2.4]], '#FFF9EE', 2.2))),
    ]),
  ];
}

/* ---- Jataka: golden feathers, the falling fruit, the desert strangers ---- */
const feather = (color = '#F2B82E') => [piece('feather', blob([[-34, 16], [-18, -6], [8, -24], [38, -32], [24, -8], [0, 8], [-20, 16]], color, 0.8),
  [line([[-44, 22], [-6, 0], [30, -26]], shade(color, -0.35), 3), line([[-10, -4], [0, -18]], shade(color, 0.45), 3), line([[4, 0], [18, -8]], shade(color, 0.45), 3)], { outline: 1.8 })];
/* wicker basket heaped with coarse white quills */
const quillBasket = () => [
  piece('quills', [[-34, -46, -62], [-14, -58, -80], [8, -52, -96], [30, -48, -114], [-2, -40, -70]].map(([x, y, a]) => oval(x, y, 30, 8, '#F4F1EA', a)), [[-34, -46], [-14, -58], [8, -52], [30, -48]].map(([x, y]) => line([[x * 0.6, -26], [x * 1.15, y - 16]], '#A9A296', 2)), { outline: 1.6 }),
  piece('basket', blob([[-54, -36], [54, -36], [42, 2], [0, 8], [-42, 2]], '#B4813E', 0.45), [line([[-50, -26], [0, -20], [50, -26]], '#7A5224', 4), line([[-46, -12], [0, -6], [46, -12]], '#7A5224', 4), ...[-30, -10, 10, 30].map((x) => line([[x, -34], [x * 0.9, 0]], '#7A5224', 3))]),
];
/* a coil of cord with a loose noose */
const cords = () => [piece('cords', [
  tube([[-24, 0], [-30, -16], [-6, -24], [20, -16], [14, -2], [-6, -4], [-14, -14], [4, -18]], [7, 7, 7, 7, 7, 6, 6, 5], '#D9C08A'),
  tube([[14, -2], [34, 6], [54, -8], [48, -26], [34, -18], [40, -2]], [6, 6, 6, 6, 5, 4], '#D9C08A'),
], [], { outline: 2 })];
function palm({ h = 300 } = {}) {
  const wood = '#8A6A45';
  const top = [26, -h];
  const frond = (dx, dy, bend) => tube([top, [26 + dx * 0.55, -h + dy * 0.2 - bend], [26 + dx, -h + dy]], [22, 30, 4], '#3F7F3A');
  return [
    piece('trunk', tube([[0, 10], [-4, -h * 0.4], [8, -h * 0.74], top], [40, 30, 24, 20], wood), [0.14, 0.28, 0.42, 0.56, 0.7, 0.84].map((k) => line([[-16 + k * 28, -h * k], [4 + k * 28, -h * k - 6], [16 + k * 26, -h * k]], shade(wood, -0.3), 4))),
    piece('fronds', [frond(-150, 56, 54), frond(-120, -34, 40), frond(-34, -86, 6), frond(70, -78, 14), frond(146, -8, 52), frond(122, 76, 56)]),
    piece('nuts', [dot(10, -h + 20, 15, '#B4813E'), dot(40, -h + 22, 14, '#C4944A')]),
  ];
}
/* a broad fallen palm leaf, lying on the ground */
const palmLeaf = () => [piece('leaf', blob([[-96, -4], [-50, -24], [10, -28], [70, -18], [104, -2], [50, 10], [-30, 12]], '#6E9B3F', 0.8),
  [line([[-90, -3], [0, -8], [98, -2]], '#B9D87A', 4), ...[-54, -18, 18, 54].map((x) => line([[x, -7], [x + 22, -22]], '#B9D87A', 2.6)), ...[-40, -4, 32, 66].map((x) => line([[x, -6], [x + 20, 6]], '#B9D87A', 2.6))])];
/* vilva (bael) fruit, centred */
const vilva = () => [piece('fruit', dot(0, 0, 27, '#B9C24A'), [oval(-9, -10, 10, 7, '#E0E88A', -30), dot(10, 8, 2.4, '#7A8A2A'), dot(2, 14, 2, '#7A8A2A'), dot(14, -4, 2, '#7A8A2A')]),
  piece('stalk', tube([[0, -26], [5, -38]], [8, 6], '#6B4426'), [], { outline: 1.4 })];
const mudSplash = () => [piece('mud', [[-70, -12, 15], [-44, -30, 8], [-14, -10, 12], [22, -26, 7], [46, -8, 14], [70, -34, 6]].map(([x, y, r]) => blob([[x - r, y], [x - r * 0.3, y - r * 0.9], [x + r * 0.8, y - r * 0.5], [x + r, y + r * 0.5], [x, y + r], [x - r * 0.6, y + r * 0.7]], '#5E4630', 0.7)), [], { outline: 1.2 })];

/* water pouring from (0, 0) down to (dx, drop) */
const pour = (dx = 40, drop = 80) => [piece('stream', [tube([[0, 0], [dx * 0.7, drop * 0.3], [dx, drop]], [14, 16, 24], '#4EA8D8')], [line([[2, 2], [dx * 0.72, drop * 0.34], [dx * 0.95, drop * 0.86]], '#BFE8F8', 5)], { outline: 2 })];

/* ---- Jataka: the elephant's stable and rice ---- */
function stable() {
  const wood = '#7A4E2A';
  return [
    piece('posts', [-300, -100, 100, 300].map((x) => tube([[x, 10], [x, -300]], [22, 18], wood))),
    piece('beam', tube([[-330, -286], [0, -292], [330, -286]], [18, 18, 18], '#5E3A22')),
    piece('roof', blob([[-372, -290], [-280, -356], [0, -382], [280, -356], [372, -290], [0, -310]], '#B9964E', 0.4), [...Array(23)].map((_, i) => line([[-330 + i * 30, -300], [-308 + i * 28, -358 + Math.abs(i - 11) * 3]], '#8A6A34', 4))),
  ];
}
const rice = () => [
  piece('leaf', blob([[-66, -3], [-24, -16], [34, -14], [70, -2], [24, 10], [-34, 9]], '#4E8A3A', 0.8), [], { outline: 1.6 }),
  piece('rice', blob([[-46, -4], [-30, -30], [-4, -42], [24, -32], [48, -5], [0, 2]], '#FBF3DC', 0.7), [...Array(18)].map((_, i) => oval(-28 + ((i * 37) % 56), -8 - ((i * 23) % 24), 3.4, 2, '#E4D2A4', (i * 41) % 180))),
];

/* ---- Jataka: the leather snare and the red rose-apples ---- */
/* a noose round an ankle at (0, 0), its strap tied to a stake `dx` along and `dy` up */
const snare = (dx = 110, dy = 90) => [
  piece('stake', tube([[dx + 4, 10], [dx, -dy - 18]], [20, 14], '#6B4426'), [line([[dx - 8, -dy - 2], [dx + 8, -dy + 2]], '#4A2E1C', 4)]),
  piece('strap', [tube([[10, -10], [dx * 0.5, -dy * 0.46], [dx, -dy]], [9, 9, 9], '#8A4A24'), tube([[-13, -10], [0, -4], [13, -10]], [8, 9, 8], '#8A4A24'), tube([[-12, -20], [0, -14], [12, -20]], [7, 8, 7], '#8A4A24'), dot(13, -13, 7, '#8A4A24')], [line([[16, -15], [dx * 0.5, -dy * 0.48], [dx - 4, -dy + 2]], '#C4804A', 2.6)], { outline: 2 }),
];
const roseApples = () => {
  const at = [[-18, -13], [8, -11], [33, -13], [-4, -33], [20, -32]];
  return [
    piece('apples', at.map(([x, y]) => dot(x, y, 12.5, '#D9382A')), at.flatMap(([x, y]) => [dot(x - 4, y - 4, 3.4, '#FFC4B4'), line([[x, y - 12], [x + 3, y - 18]], '#6B4426', 3)]), { outline: 1.8 }),
    piece('leaf', oval(30, -46, 15, 7, '#4E8A3A', -30), [], { outline: 1.4 }),
  ];
};

/* ---- Jataka: the appraiser's balance and measure, the shipwreck, clouds ---- */
const scales = () => {
  const brass = '#D9A22E';
  const pan = (x, y) => [line([[x, -128 + (x < 0 ? -6 : 6)], [x - 30, y]], '#8E6414', 3), line([[x, -128 + (x < 0 ? -6 : 6)], [x + 30, y]], '#8E6414', 3), blob([[x - 36, y], [x + 36, y], [x + 18, y + 14], [x - 18, y + 14]], brass, 0.5)];
  return [
    piece('post', [tube([[0, 2], [0, -130]], [10, 7], '#8A5230'), oval(0, 0, 30, 9, '#6B4426'), dot(0, -134, 9, brass)]),
    piece('beam', tube([[-68, -134], [68, -122]], [8, 8], brass)),
    piece('pans', [...pan(-66, -62).filter((p) => p), ...pan(66, -46)]),
  ];
};
/* one wooden measure heaped with rice */
const grainMeasure = () => [
  piece('heap', blob([[-40, -62], [-26, -88], [0, -102], [28, -86], [40, -62]], '#FBF3DC', 0.7), [...Array(20)].map((_, i) => oval(-26 + ((i * 37) % 52), -68 - ((i * 23) % 24), 3.6, 2.2, '#DCC896', (i * 41) % 180))),
  piece('box', blob([[-44, -64], [44, -64], [34, 4], [-34, 4]], '#9A5A2E', 0.25), [line([[-40, -48], [40, -48]], '#E8B438', 6), line([[-35, -12], [35, -12]], '#E8B438', 6)]),
];
const cloud = (color = '#FFFFFF') => [piece('cloud', blob([[-120, 0], [-108, -30], [-70, -34], [-48, -62], [0, -70], [34, -46], [78, -54], [100, -28], [124, -4], [70, 14], [0, 8], [-66, 16]], color, 1), [line([[-70, -8], [-34, -20], [4, -10]], '#C8DCF0', 5), line([[30, -14], [62, -24], [90, -10]], '#C8DCF0', 5)], { outline: 1.4 })];
/* a broken ship run aground */
const wreck = () => [
  piece('mast', [tube([[30, -40], [92, -170]], [11, 7], '#5E3A22')]),
  piece('sail', poly([[80, -146], [136, -110], [112, -98], [128, -74], [96, -80], [90, -52], [56, -84]], '#E8DABA'), [line([[82, -118], [112, -100]], '#B9A67E', 3)]),
  piece('hull', poly([[-170, -76], [-118, -48], [-30, -58], [-12, -22], [10, -62], [104, -50], [146, -84], [112, 8], [-120, 8]], '#7A4A2A'), [line([[-128, -30], [-36, -34]], '#4A2A14', 5), line([[16, -30], [112, -34]], '#4A2A14', 5), line([[-118, -8], [104, -8]], '#4A2A14', 5)]),
  piece('plank', tube([[-230, -2], [-172, -14]], [12, 12], '#8A5A32')),
];
/* a heavy door curtain hanging from a rod at the top */
const curtain = (color = '#7A1F3A', h = 360) => [
  piece('cloth', blob([[-62, -h], [62, -h], [54, -h * 0.6], [30, -h * 0.4], [66, -h * 0.18], [78, 6], [-66, 6]], color, 0.35), [-34, -6, 22].map((x) => line([[x, -h + 14], [x - 4, -h * 0.55], [x + 8, -10]], shade(color, -0.3), 6))),
  piece('tie', tube([[-58, -h * 0.4], [30, -h * 0.4]], [12, 12], '#E8B438')),
  piece('rod', tube([[-86, -h], [86, -h]], [12, 12], '#8E6414')),
];

/* two red eyes in a demon's shadow */
const redEyes = () => [piece('eyes', [oval(-8, 0, 6.5, 4.5, '#FF4A2E', 16), oval(11, 0, 6.5, 4.5, '#FF4A2E', -16)], [dot(-8, 0, 2, '#FFE08A'), dot(11, 0, 2, '#FFE08A')], { outline: 0 })];

/* ---- Hitopadesha: the silk-cotton tree, bird nets, the many-doored burrow ---- */
/* tall grey trunk with buttress roots and red flowers */
function silkCotton() {
  const wood = '#8A7260';
  const leaf = '#4E7A44';
  const crown = [[0, -400, 104], [-122, -354, 74], [118, -362, 78], [-52, -450, 70], [70, -440, 66], [-200, -334, 42], [196, -340, 44]];
  const blooms = [[-190, -352], [-128, -388], [-86, -326], [-30, -420], [26, -372], [80, -414], [132, -336], [180, -364], [-58, -482], [66, -470], [6, -460], [-150, -320]];
  return [
    piece('trunk', [tube([[0, 10], [-4, -150], [2, -380]], [58, 36, 28], wood), tube([[-62, 8], [-22, -26], [-8, -96]], [16, 18, 12], wood), tube([[60, 8], [20, -26], [8, -96]], [16, 18, 12], wood),
      tube([[0, -270], [-90, -330], [-170, -332]], [20, 12, 8], wood), tube([[2, -296], [90, -344], [170, -340]], [19, 12, 8], wood)], [line([[-8, -40], [-12, -170], [-6, -300]], shade(wood, -0.25), 5)]),
    piece('crown', crown.map(([x, y, r]) => dot(x, y, r, leaf)), crown.map(([x, y, r]) => oval(x - r * 0.2, y - r * 0.3, r * 0.5, r * 0.3, shade(leaf, 0.16), -20))),
    piece('blooms', blooms.flatMap(([x, y]) => [0, 1, 2, 3, 4].map((i) => oval(x + Math.cos(i * 1.256) * 8, y + Math.sin(i * 1.256) * 8, 8, 5.5, '#D9382A', i * 72))), blooms.map(([x, y]) => dot(x, y, 4, '#F9C440')), { outline: 1.2 }),
  ];
}
/* a net spread on the ground, seen at a slant: `w` wide, `d` deep on screen */
function groundNet(w = 340, d = 44) {
  const c = '#7A5A36';
  const x = w / 2;
  const cords = [];
  for (let j = 0; j <= 3; j++) {
    const y = -(j / 3) * d;
    const half = x - (j / 3) * w * 0.08;
    cords.push(tube([[-half, y], [0, y + 3], [half, y]], [3.4, 3.4, 3.4], c));
  }
  for (let i = 0; i <= 10; i++) {
    const k = i / 5 - 1;
    cords.push(tube([[k * x, 0], [k * x * 0.84, -d]], [3.4, 3.4], c));
  }
  return [piece('groundnet', cords, [], { outline: 0 }), piece('pegs', [-x, x].map((px) => tube([[px, 8], [px + (px < 0 ? -8 : 8), -20]], [9, 7], '#6B4426')), [], { outline: 1.4 })];
}
/* grains of rice strewn in a low patch */
const riceGrains = (w = 260) => [piece('grains', [...Array(60)].map((_, i) => {
  const x = ((i * 53) % w) - w / 2;
  const y = -((i * 29) % 26) - 2;
  return oval(x, y, 5.4, 3.2, '#FFF6DC', (i * 41) % 180);
}), [], { outline: 1 })];
/* the net as a bag carried in the air: a rim of cord and open mesh sagging under it */
function bagNet(w = 440, h = 170, top = 0) {
  const c = '#8A5A2E';
  const x = w / 2;
  const sagAt = (k) => h * (1 - k * k);
  const cords = [tube([[-x, 0], [-x * 0.5, -14], [0, -6], [x * 0.5, -16], [x, 0]], [6, 6, 6, 6, 6], c)];
  const outline = [...Array(13)].map((_, i) => { const k = i / 6 - 1; return [k * x, sagAt(k)]; });
  cords.push(tube(outline, outline.map(() => 5), c));
  for (let i = 1; i < 12; i++) {
    const k = i / 6 - 1;
    cords.push(tube([[k * x * 0.86, -8], [k * x, sagAt(k)]], [2.8, 2.8], c));
  }
  for (const f of [0.34, 0.66]) {
    const row = [...Array(13)].map((_, i) => { const k = i / 6 - 1; return [k * x * (1 - (1 - f) * 0.04), sagAt(k) * f + Math.abs(k) * 2]; });
    cords.push(tube(row, row.map(() => 2.8), c));
  }
  if (top) {
    const dome = (f) => [...Array(13)].map((_, i) => { const k = i / 6 - 1; return [k * x, -top * f * (1 - k * k)]; });
    for (const [f, width] of [[1, 5], [0.5, 2.8]]) cords.push(tube(dome(f), dome(f).map(() => width), c));
    for (let i = 1; i < 12; i++) {
      const k = i / 6 - 1;
      cords.push(tube([[k * x, -top * (1 - k * k)], [k * x * 0.86, -8]], [2.8, 2.8], c));
    }
  }
  return [piece('bagnet', cords, [], { outline: 1 })];
}
/* a low earth mound full of little round doors */
function burrow() {
  const earth = '#A87444';
  const doors = [[-128, -34, 22], [-70, -92, 18], [-12, -40, 28], [52, -104, 17], [78, -38, 21], [134, -30, 17], [-10, -128, 13]];
  return [
    piece('mound', blob([[-196, 8], [-168, -62], [-110, -122], [-30, -158], [60, -148], [136, -96], [190, 8]], earth, 0.6),
      [blob([[-108, -118], [-30, -154], [56, -145], [10, -138], [-60, -124]], shade(earth, 0.22)), ...doors.flatMap(([x, y, r]) => [oval(x, y, r * 1.28, r * 1.34, shade(earth, -0.24)), oval(x, y + 2, r, r * 1.08, '#2A1710')])]),
    piece('tufts', [[-186, -4], [-96, -4], [38, -4], [170, -4]].flatMap(([x, y]) => [-9, 0, 9].map((d) => tube([[x + d * 0.4, y + 8], [x + d, y - 20 - (d ? 0 : 10)]], [8, 2], '#5C8A3A'))), [], { outline: 1.2 }),
  ];
}
/* one taut cord between two points, given as heights above the ground */
const cordLine = (x1, y1, x2, y2) => [piece('cord', tube([[x1, -y1], [(x1 + x2) / 2, -(y1 + y2) / 2 + 5], [x2, -y2]], [6, 6, 6], '#8A5A2E'), [], { outline: 1.6 })];
/* cord ends bitten through */
const snippedCords = () => [piece('snipped', [[[-60, -4], [-38, -16], [-18, -8]], [[0, -2], [18, -18], [40, -12]], [[46, -2], [58, -8], [78, -2]]].map((p) => tube(p, [5, 5, 5], '#8A5A2E')), [], { outline: 1.4 })];

/* ---- Hitopadesha: the tiger's bangle, the road, the mire ---- */
/* a gold bangle held up, centred */
const goldBangle = () => {
  const ring = (r) => [...Array(17)].map((_, i) => [Math.cos((i / 16) * Math.PI * 2) * r, Math.sin((i / 16) * Math.PI * 2) * r * 0.86]);
  return [piece('goldbangle', tube(ring(27), ring(27).map(() => 11), '#F4C531'), [line(ring(27).slice(8, 13), '#FFF0B0', 3.4), ...[0, 4, 12].map((i) => dot(ring(27)[i][0], ring(27)[i][1], 4.6, '#C4332B'))], { outline: 2.2 })];
};
/* blades of kusha grass held in a paw, the grip at (0, 0) */
const kusha = () => [
  piece('blades', [[-22, -74], [-8, -92], [6, -86], [20, -72], [-30, -52]].map(([x, y]) => tube([[x * -0.2, 22], [x * 0.4, y * 0.5], [x, y]], [7, 5, 1.6], '#7EA83E')), [], { outline: 1.4 }),
  piece('tie', tube([[-7, 2], [8, 4]], [8, 8], '#C4552A'), [], { outline: 1.2 }),
];
/* the near edge of a mud hole, which hides the legs standing in it */
function mire(w = 260) {
  const mud = '#6E4E32';
  const x = w / 2;
  return [piece('mire', blob([[-x, 6], [-x * 0.82, -24], [-x * 0.46, -40], [-x * 0.2, -30], [0, -44], [x * 0.24, -30], [x * 0.5, -42], [x * 0.84, -22], [x, 6], [x * 0.5, 18], [-x * 0.5, 18]], mud, 0.8),
    [line([[-x * 0.6, -14], [-x * 0.3, -22], [-x * 0.05, -16]], shade(mud, 0.3), 4), line([[x * 0.2, -18], [x * 0.44, -24], [x * 0.68, -12]], shade(mud, 0.3), 4), oval(-x * 0.36, -2, 9, 5, shade(mud, -0.28)), oval(x * 0.4, 0, 12, 6, shade(mud, -0.28))])];
}
/* a pale dirt road, `w` long */
const road = (w = 420) => [piece('road', blob([[-w / 2, 6], [-w * 0.34, -34], [0, -42], [w * 0.36, -36], [w / 2, -8], [w * 0.3, 10], [-w * 0.2, 12]], '#D9B97E', 0.8),
  [[-w * 0.26, -12], [-w * 0.04, -24], [w * 0.18, -10], [w * 0.32, -22]].map(([x, y]) => oval(x, y, 10, 4, '#B9975E')), { outline: 1.6 })];
/* a thick wooden club, the grip at (0, 0), the head up */
const club = () => [piece('club', tube([[-3, 22], [3, -28], [10, -76]], [11, 17, 30], '#8A5230'), [line([[3, -46], [8, -68]], '#B4783E', 4), line([[-6, 6], [6, 8]], '#4A2E1C', 5)], { outline: 2.2 })];

/* ---- Hitopadesha: the hollow fig tree, the sleeping washerman ---- */
/* a huge fig with a hollow big enough for a vulture; hollow floor and side branches at y -96 */
function figTree() {
  const wood = '#7A5636';
  const leaf = '#3A6B3C';
  const crown = [[0, -420, 130], [-150, -370, 96], [150, -376, 100], [-262, -330, 62], [262, -338, 60], [-70, -460, 90], [84, -466, 84]];
  const figs = [[-250, -320], [-176, -360], [-108, -320], [-46, -392], [36, -322], [110, -372], [188, -330], [262, -360], [-130, -420], [60, -440]];
  return [
    piece('trunk', [blob([[-168, 10], [-112, -42], [-104, -150], [-118, -270], [-80, -350], [80, -350], [118, -270], [106, -150], [112, -42], [170, 10]], wood, 0.5),
      tube([[-90, -96], [-170, -88], [-250, -100]], [30, 20, 10], wood), tube([[90, -96], [180, -90], [286, -104]], [34, 24, 11], wood)],
      [line([[-86, -20], [-82, -60], [-92, -80]], shade(wood, -0.25), 5), line([[70, -16], [84, -56], [76, -82]], shade(wood, -0.25), 5), line([[-92, -160], [-96, -230], [-84, -300]], shade(wood, -0.25), 5), line([[90, -180], [98, -250], [80, -312]], shade(wood, -0.25), 5)]),
    piece('hollow', oval(0, -190, 84, 106, '#5E3A22'), [oval(0, -184, 70, 92, '#24150E')]),
    piece('ledge', tube([[-88, -96], [0, -88], [88, -96]], [18, 22, 18], wood)),
    piece('crown', crown.map(([x, y, r]) => dot(x, y, r, leaf)), crown.map(([x, y, r]) => oval(x - r * 0.2, y - r * 0.3, r * 0.5, r * 0.3, shade(leaf, 0.16), -20))),
    piece('figs', figs.flatMap(([x, y]) => [dot(x, y, 10, '#C4552E'), dot(x + 15, y + 9, 8, '#D9772E')]), figs.map(([x, y]) => dot(x - 3, y - 3, 3, '#FFC89A')), { outline: 1.4 }),
  ];
}
/* a quilt over someone asleep on the cot, head end to the left */
const blanket = () => [piece('blanket', blob([[-96, -52], [-100, -92], [-64, -112], [0, -104], [58, -94], [100, -104], [134, -100], [158, -70], [162, -46], [60, -42]], '#3D6FB4', 0.7),
  [line([[-84, -74], [0, -68], [80, -64], [152, -66]], '#E8B438', 6), line([[-60, -100], [-40, -80], [-44, -56]], shade('#3D6FB4', -0.25), 4), line([[52, -90], [74, -72], [68, -54]], shade('#3D6FB4', -0.25), 4)])];
/* knotted bundles of washing */
const bundles = () => {
  const one = (x, y, c) => piece('bundle', blob([[x - 38, y], [x - 42, y - 26], [x - 16, y - 48], [x, y - 42], [x + 18, y - 50], [x + 40, y - 24], [x + 36, y], [x, y + 6]], c, 0.7),
    [line([[x - 14, y - 40], [x, y - 22], [x + 16, y - 42]], shade(c, -0.28), 4), dot(x, y - 44, 7, shade(c, -0.15))]);
  return [one(-40, 0, '#E8DABA'), one(42, 0, '#C4556A'), one(0, -34, '#4E9A7A')];
};
/* a garland of marigolds dropped in the grass */
const fallenGarland = () => [piece('garland', [...Array(18)].map((_, i) => {
  const a = (i / 18) * Math.PI * 2;
  return dot(Math.cos(a) * 52 + Math.sin(a * 2) * 6, -14 + Math.sin(a) * 15, 8.5, i % 2 ? '#F2A51A' : '#E4572E');
}), [], { outline: 1.4 })];
/* small sleeping letters rising from (0, 0) */
const snore = (color = '#FFF6D0') => [piece('zzz', [[0, 0, 11], [24, -28, 15], [54, -62, 20]].map(([x, y, r]) => tube([[x - r, y - r], [x + r, y - r], [x - r, y + r], [x + r, y + r]], [5, 5, 5, 5], color)), [], { outline: 1.4 })];

/* ---- Hitopadesha: the lion's cave, the bell, the island fort ---- */
/* the inside of a cave, with an opening on the left onto snow mountains */
function caveWall() {
  const stone = '#6E5A52';
  const lit = shade(stone, 0.14);
  return [
    piece('wall', poly([[-700, 20], [-700, -560], [700, -560], [700, 20]], stone), [
      ...[[-60, -250, 120], [250, -190, 150], [420, -330, 100], [-420, -60, 90], [90, -90, 80]].map(([x, y, r]) => oval(x, y, r, r * 0.55, lit, -12)),
      blob([[-390, -110], [-376, -250], [-300, -326], [-212, -296], [-168, -196], [-190, -108], [-290, -96]], shade(stone, -0.3), 0.7),
      blob([[-372, -118], [-358, -240], [-298, -306], [-226, -280], [-188, -194], [-206, -116], [-290, -108]], '#BFE0E8', 0.7),
      poly([[-368, -122], [-322, -214], [-290, -168], [-250, -238], [-194, -122]], '#7E8FAE'),
      poly([[-322, -214], [-306, -188], [-320, -192], [-336, -188]], '#F4F8FF'), poly([[-250, -238], [-232, -206], [-248, -212], [-264, -204]], '#F4F8FF'),
    ], { outline: 0 }),
    piece('teeth', [[-470, 130], [-360, 74], [-130, 100], [30, 62], [180, 118], [330, 80], [450, 134]].map(([x, len]) => poly([[x - 36, -500], [x + 36, -500], [x + 4, -500 + len + 60]], shade(stone, -0.24)))),
  ];
}
/* a rock with a small arched hole at its foot */
const mouseHole = () => [
  piece('stone', blob([[-62, 8], [-58, -48], [-26, -80], [20, -84], [56, -50], [64, 8]], '#8E7A6E', 0.6), [line([[-34, -62], [-8, -74], [24, -68]], '#B4A296', 5)]),
  piece('door', blob([[-30, 6], [-28, -32], [0, -52], [28, -32], [30, 6]], '#1E120C', 0.6), [], { outline: 3 }),
];
/* a brass hand bell, held by the loop at (0, 0) */
const bell = () => [
  piece('loop', tube([[-9, 8], [-8, -6], [0, -10], [8, -6], [9, 8]], [7, 7, 7, 7, 7], '#B8861E')),
  piece('body', blob([[-12, 6], [12, 6], [20, 18], [24, 40], [36, 52], [0, 58], [-36, 52], [-24, 40], [-20, 18]], '#E8B438', 0.5), [line([[-22, 36], [0, 40], [22, 36]], '#8E6414', 4), oval(-10, 22, 5, 10, '#FFE9A0', 12), line([[-32, 50], [0, 55], [32, 50]], '#8E6414', 4)]),
  piece('clapper', dot(0, 63, 8, '#8E6414')),
];
/* a huddle of town houses; `night` lights the windows */
function townHouses(night = false) {
  const glass = night ? '#FFD24A' : '#5E3A22';
  const house = ([x, w, h, wall, roof]) => [
    piece('house', poly([[x - w, 8], [x - w, -h], [x + w, -h], [x + w, 8]], wall), [poly([[x - w * 0.2, 8], [x - w * 0.2, -h * 0.42], [x + w * 0.2, -h * 0.42], [x + w * 0.2, 8]], '#5E3A22'), ...[-0.62, 0.62].map((k) => poly([[x + k * w - 8, -h * 0.5], [x + k * w - 8, -h * 0.76], [x + k * w + 8, -h * 0.76], [x + k * w + 8, -h * 0.5]], glass))]),
    piece('roof', poly([[x - w - 12, -h + 4], [x, -h - w * 0.7], [x + w + 12, -h + 4]], roof)),
  ];
  return [[-150, 48, 92, '#D9B98A', '#9A3A28'], [140, 54, 100, '#C9945E', '#8A6A34'], [-52, 46, 70, '#E4D4B4', '#8A6A34'], [44, 50, 78, '#D9A86C', '#B4532E']].flatMap(house);
}
/* a low island: grass on top, a sandy edge */
const island = (w = 420, h = 44) => [
  piece('sand', blob([[-w / 2, 10], [-w * 0.4, -h * 0.7], [-w * 0.16, -h], [w * 0.2, -h], [w * 0.42, -h * 0.66], [w / 2, 10]], '#E4C486', 0.6)),
  piece('turf', blob([[-w * 0.42, -h * 0.66], [-w * 0.16, -h - 8], [w * 0.2, -h - 8], [w * 0.43, -h * 0.64], [w * 0.2, -h * 0.58], [-w * 0.18, -h * 0.6]], '#6E9B3F', 0.7)),
];
/* the island fort: crenellated wall, two towers and an arched gate in the middle */
function fort(burnt = false) {
  const stone = '#D9B98A';
  const smudge = (x, y, k) => blob([[x - 40 * k, y], [x - 30 * k, y - 28 * k], [x - 6 * k, y - 24 * k], [x + 8 * k, y - 50 * k], [x + 24 * k, y - 20 * k], [x + 44 * k, y - 4 * k], [x + 30 * k, y + 26 * k], [x - 4 * k, y + 20 * k], [x - 28 * k, y + 30 * k]], shade(stone, -0.28), 0.9);
  const scorch = (list) => (burnt ? list.map(([x, y, k]) => smudge(x, y, k)) : []);
  const merlons = (x0, x1, y) => [...Array(Math.floor((x1 - x0) / 46))].map((_, i) => poly([[x0 + 8 + i * 46, y + 2], [x0 + 8 + i * 46, y - 24], [x0 + 34 + i * 46, y - 24], [x0 + 34 + i * 46, y + 2]], stone));
  const courses = [[-220, -60], [-150, -130], [-200, -170], [170, -70], [220, -140], [140, -180], [-130, -40], [130, -118]].map(([x, y]) => line([[x - 24, y], [x + 24, y]], shade(stone, -0.18), 5));
  return [
    piece('wall', [poly([[-300, 10], [-300, -200], [300, -200], [300, 10]], stone), ...merlons(-268, 268, -200)], [...scorch([[-218, -150, 1.3], [-196, -112, 0.8], [168, -148, 1.1], [236, -80, 0.9]]), ...courses]),
    piece('towers', [...[-340, 340].flatMap((x) => [poly([[x - 56, 10], [x - 50, -272], [x + 50, -272], [x + 56, 10]], stone), ...merlons(x - 60, x + 80, -272)])], [...scorch([[-340, -222, 0.9], [340, -224, 0.8]]), ...[-340, 340].map((x) => poly([[x - 14, -170], [x - 14, -212], [x, -226], [x + 14, -212], [x + 14, -170]], '#5E3A22'))]),
    piece('gatearch', blob([[-92, 10], [-92, -120], [-60, -176], [0, -196], [60, -176], [92, -120], [92, 10]], '#B4532E', 0.4)),
    piece('gate', blob([[-68, 10], [-68, -112], [-42, -154], [0, -170], [42, -154], [68, -112], [68, 10]], '#2A1A16', 0.4)),
  ];
}
const flames = () => [
  piece('flame', blob([[-48, 4], [-56, -50], [-34, -36], [-30, -100], [-8, -62], [4, -140], [20, -70], [40, -104], [38, -48], [58, -60], [46, 4]], '#E8642A', 0.7),
    [blob([[-26, 2], [-24, -36], [-10, -28], [0, -80], [12, -34], [26, -52], [26, 2]], '#F9C440', 0.7)]),
];
const smoke = (color = '#6E6672') => [piece('smoke', [[0, 0, 26], [18, -40, 34], [-10, -86, 42], [30, -128, 48], [78, -160, 38]].map(([x, y, r]) => dot(x, y, r, color)), [[-6, -92], [32, -136]].map(([x, y]) => oval(x, y, 20, 12, shade(color, 0.22), -20)))];

/* ---- Hitopadesha: the moon lake and the palace gate ---- */
/* the full moon lying on still water, or shaken into pieces */
function moonReflection(broken = false) {
  const light = '#FDF1C4';
  if (!broken) return [piece('reflection', oval(0, 0, 58, 17, light), [oval(-12, -3, 18, 4, '#FFFDF2'), line([[-76, 12], [-30, 17]], light, 3), line([[34, 18], [80, 10]], light, 3)], { outline: 0 })];
  const bits = [[-52, -6, 22, 6], [-14, 6, 26, 6], [28, -8, 20, 5], [56, 8, 16, 5], [-70, 12, 12, 4], [8, -16, 14, 4], [34, 20, 18, 4]];
  const ring = (r) => [...Array(21)].map((_, i) => [Math.cos((i / 20) * Math.PI * 2) * r, Math.sin((i / 20) * Math.PI * 2) * r * 0.24]);
  return [
    piece('rings', [], [92, 128].map((r) => line(ring(r), '#8FB4E0', 3)), { outline: 0 }),
    piece('pieces', bits.map(([x, y, rx, ry]) => oval(x, y, rx, ry, light)), [], { outline: 0 }),
  ];
}
/* a stone gateway with its doors swung open onto the road outside */
function gateway() {
  const stone = '#D9B98A';
  return [
    piece('frame', blob([[-116, 10], [-116, -230], [-80, -296], [0, -326], [80, -296], [116, -230], [116, 10]], stone, 0.4), [line([[-104, -40], [-104, -200]], shade(stone, -0.16), 6), line([[104, -40], [104, -200]], shade(stone, -0.16), 6), dot(0, -306, 11, '#E8B438')]),
    piece('outside', blob([[-80, 10], [-80, -210], [-52, -262], [0, -284], [52, -262], [80, -210], [80, 10]], '#BFE0E4', 0.4), [blob([[-78, -46], [-34, -96], [8, -60], [46, -104], [78, -56], [78, 8], [-78, 8]], '#8CB46A', 0.6), poly([[-18, 8], [-6, -56], [6, -56], [34, 8]], '#D9B97E')]),
    piece('doors', [poly([[-80, 10], [-80, -214], [-58, -196], [-58, 2]], '#7A4A2A'), poly([[80, 10], [80, -214], [58, -196], [58, 2]], '#7A4A2A')], [-1, 1].flatMap((k) => [-160, -96, -32].map((y) => dot(k * 69, y, 4, '#E8B438')))),
  ];
}
/* spears and shields stacked ready on a wooden rack */
const spearRack = () => [
  piece('spears', [-52, -18, 18, 52].flatMap((x) => [tube([[x, 4], [x * 0.9, -200]], [7, 6], '#6B4426'), blob([[x * 0.9, -232], [x * 0.9 + 11, -202], [x * 0.9, -192], [x * 0.9 - 11, -202]], '#C9CDD2', 0.5)])),
  piece('rail', [tube([[-76, -92], [76, -92]], [11, 11], '#8A5230'), tube([[-70, 8], [-70, -100]], [11, 11], '#8A5230'), tube([[70, 8], [70, -100]], [11, 11], '#8A5230')]),
  piece('shields', [oval(-34, -40, 30, 30, '#B4532E'), oval(36, -40, 30, 30, '#2E5A8A')], [dot(-34, -40, 9, '#E8B438'), dot(36, -40, 9, '#E8B438')]),
];

/* a campaign tent with a pennant */
const tent = (cloth = '#B4532E') => [
  piece('pole', tube([[0, -150], [0, -214]], [8, 6], '#6B4426')),
  piece('flag', poly([[3, -214], [54, -200], [3, -184]], '#E8B438')),
  piece('canvas', blob([[-128, 8], [-92, -86], [-14, -164], [14, -164], [92, -86], [128, 8]], cloth, 0.35), [line([[-60, -112], [-80, 4]], shade(cloth, -0.18), 7), line([[60, -112], [80, 4]], shade(cloth, -0.18), 7)]),
  piece('door', poly([[-44, 8], [0, -112], [44, 8]], '#3A2018')),
];

/* ---- Vikram and Betaal ---- */
function temple(wall = '#D9906A') {
  return [
    piece('plinth', poly([[-150, 8], [-150, -26], [150, -26], [150, 8]], '#B9774C')),
    piece('spire', blob([[-96, -208], [-70, -300], [-24, -370], [0, -392], [24, -370], [70, -300], [96, -208]], wall, 0.35),
      [-244, -286, -326].map((y) => line([[-62 + (-244 - y) * 0.4, y], [62 - (-244 - y) * 0.4, y]], '#8A4A32', 6))),
    piece('shrine', poly([[-118, -26], [-112, -214], [112, -214], [118, -26]], wall), [poly([[-62, -26], [-62, -150], [0, -190], [62, -150], [62, -26]], '#2A1420'), line([[-112, -196], [112, -196]], '#E8B438', 8)]),
    piece('finial', [tube([[0, -390], [0, -428]], [8, 5], '#E8B438'), dot(0, -404, 13, '#E8B438')]),
    piece('flag', poly([[4, -430], [56, -418], [4, -402]], '#B4232C')),
  ];
}
/* an impaling stake, drawn only as a post with a crossbar */
const stake = () => [piece('stake', [tube([[0, 10], [0, -250]], [20, 14], '#5E3A22'), tube([[-60, -196], [60, -196]], [14, 14], '#5E3A22')], [line([[-8, -192], [10, -202]], '#D9C08A', 5)])];
/* a flying chariot, floating at (0, 0) */
const chariot = () => [
  piece('canopy', [blob([[-112, -150], [-60, -196], [0, -214], [60, -196], [112, -150], [0, -164]], '#B4232C', 0.45)], [dot(0, -218, 11, '#E8B438')]),
  piece('posts', [-92, 92].map((x) => tube([[x, -40], [x, -152]], [9, 7], '#E8B438'))),
  piece('car', blob([[-150, -62], [-96, -34], [96, -34], [150, -70], [108, 10], [-110, 10]], '#C9942A', 0.3), [line([[-112, -14], [110, -14]], '#B4232C', 9), dot(-60, -2, 7, '#FFF1C8'), dot(0, -2, 7, '#FFF1C8'), dot(60, -2, 7, '#FFF1C8')]),
  piece('clouds', [[-118, 24, 34], [-70, 36, 40], [0, 30, 34], [74, 36, 42], [124, 22, 30]].map(([x, y, r]) => dot(x, y, r, '#F4F1FA'))),
];
/* the golden banner that rises out of the sea */
const banner = () => [
  piece('pole', tube([[0, 20], [0, -360]], [16, 10], '#E8B438'), [dot(0, -366, 14, '#FFE27A')]),
  piece('cloth', blob([[6, -352], [80, -332], [150, -350], [190, -318], [120, -290], [60, -300], [6, -272]], '#F2C12E', 0.6), [line([[20, -322], [90, -308], [160, -330]], '#B4532E', 7)]),
];
/* a wishing tree hung with jewels */
function wishTree() {
  const gold = '#D9A22E';
  const crown = [[0, -300, 92], [-86, -262, 66], [86, -268, 70], [-30, -236, 60], [40, -232, 58]];
  const gems = [[-100, -250], [-60, -312], [-20, -262], [10, -350], [50, -296], [96, -268], [120, -230], [-40, -218], [60, -222]];
  return [
    piece('trunk', [tube([[0, 10], [-8, -110], [2, -230]], [38, 24, 16], '#B8761E')]),
    piece('crown', crown.map(([x, y, r]) => dot(x, y, r, gold)), crown.map(([x, y, r]) => oval(x - r * 0.2, y - r * 0.3, r * 0.5, r * 0.3, '#F2C95A', -20))),
    piece('gems', gems.map(([x, y], i) => dot(x, y, 10, ['#C4332B', '#2D8A66', '#3E6FB4', '#F4F8FF'][i % 4])), [], { outline: 1.4 }),
  ];
}
/* the shining city under the sea */
function goldCity() {
  const tower = (x, w, h) => [piece('tower', poly([[x - w, 8], [x - w, -h], [x + w, -h], [x + w, 8]], '#E8B438'), [poly([[x - 12, -20], [x - 12, -52], [x, -66], [x + 12, -52], [x + 12, -20]], '#8E4A2A'), line([[x - w, -h + 22], [x + w, -h + 22]], '#B4802A', 6)]),
    piece('dome', blob([[x - w - 8, -h], [x - w * 0.7, -h - w], [x, -h - w * 1.7], [x + w * 0.7, -h - w], [x + w + 8, -h]], '#F2C95A', 0.5), [dot(x, -h - w * 1.7, 7, '#C4332B')])];
  return [...tower(-330, 46, 190), ...tower(-190, 62, 130), ...tower(-40, 50, 250), ...tower(130, 70, 150), ...tower(300, 48, 210)];
}
/* a tall bed of seven mattresses */
function mattressBed() {
  const colors = ['#F7EFDF', '#E86A8A', '#F7EFDF', '#3E96A8', '#F7EFDF', '#E8B438', '#F7EFDF'];
  return [
    piece('frame', [tube([[-170, -30], [-170, 6]], [18, 14], '#8A5230'), tube([[170, -30], [170, 6]], [18, 14], '#8A5230'), poly([[-186, -38], [186, -38], [186, -18], [-186, -18]], '#8A5230')]),
    ...colors.map((c, i) => piece('mattress', poly([[-172, -38 - i * 17], [172, -38 - i * 17], [168, -55 - i * 17], [-168, -55 - i * 17]], c), [], { outline: 1.6 })),
    piece('pillow', blob([[-164, -158], [-156, -186], [-104, -186], [-96, -158]], '#B4306A', 0.6)),
  ];
}
/* a ritual circle laid flat on the ground (use with flat: true) */
const circle = () => [piece('circle', oval(0, 0, 170, 150, '#E9E0CC'), [oval(0, 0, 150, 132, '#4A3A52'), ...[...Array(8)].map((_, i) => dot(Math.cos((i / 8) * 6.283) * 112, Math.sin((i / 8) * 6.283) * 98, 12, '#F9C440'))])];
const lamp = () => [piece('lamp', blob([[-22, -12], [22, -12], [12, 4], [-12, 4]], '#B4653A', 0.5)), piece('flame', blob([[-7, -14], [-4, -30], [1, -44], [8, -28], [7, -14]], '#F9C440', 0.7), [], { outline: 1.4 })];
/* three hands rising from the sacred well */
const hands = () => [[-62, 0, '#8A5A32'], [0, -22, '#C98A57'], [62, 0, '#DDA672']].map(([x, y, skin], i) => piece('hand', [
  tube([[x, 10], [x, y - 66]], [24, 18], skin), oval(x, y - 80, 15, 18, skin), ...[-10, -3, 4, 11].map((d) => tube([[x + d, y - 88], [x + d * 1.5, y - 112]], [7, 6], skin)), tube([[x - 12, y - 76], [x - 27, y - 92]], [8, 6], skin),
], [i === 0 ? line([[x - 12, y - 30], [x + 12, y - 30]], '#6E7078', 8) : i === 1 ? line([[x - 12, y - 34], [x + 12, y - 40]], '#7A9A3A', 7) : line([[x + 1, y - 100], [x + 9, y - 101]], '#E8B438', 6)]));
/* a banquet on leaf plates */
const feast = () => [-110, 0, 110].flatMap((x) => [piece('plate', oval(x, -8, 48, 13, '#5C8A3A')), piece('food', [dot(x - 18, -16, 13, '#F7EFDF'), dot(x + 4, -20, 15, '#F2A51A'), dot(x + 24, -15, 11, '#B4523A')])]);
/* flowers raining from the sky, around (0, 0) */
const flowerRain = () => [piece('flowers', [[-300, -40], [-220, 40], [-150, -80], [-70, 10], [20, -60], [110, 30], [170, -90], [250, 0], [320, -50], [-20, 70], [-260, -110], [210, 80]].map(([x, y], i) => dot(x, y, 9 + (i % 3) * 2, ['#F29AB4', '#FFF1C8', '#F2A51A'][i % 3])), [], { outline: 1.4 })];
const swordFlat = () => [piece('blade', blob([[-60, -6], [40, -12], [70, -6], [40, 2], [-60, 4]], '#D5D9DE', 0.3)), piece('hilt', [tube([[-62, -18], [-62, 14]], [9, 9], '#E8B438'), tube([[-64, -2], [-92, -2]], [10, 10], '#6B4426')])];
/* heaps of jewels and gold, and a bowl of rice */
const heap = [[-44, -8], [-15, -10], [14, -9], [43, -8], [-30, -25], [0, -28], [29, -25], [-14, -43], [15, -42], [0, -58]];
const gems = () => [piece('gems', heap.map(([x, y], i) => poly([[x - 17, y], [x - 8, y - 13], [x + 8, y - 13], [x + 17, y], [x, y + 13]], ['#C4332B', '#2D8A66', '#3E6FB4', '#8A4AA0', '#E8F4FF'][i % 5])), [], { outline: 1.6 })];
const gold = () => [piece('gold', heap.map(([x, y]) => oval(x, y, 17, 10, '#F2C12E')), heap.map(([x, y]) => oval(x, y - 2, 8, 4, '#FFE27A')), { outline: 1.6 })];
const riceBowl = () => [piece('rice', blob([[-30, -24], [-18, -44], [2, -50], [22, -42], [32, -24]], '#FDF8EA', 0.7)), piece('bowl', blob([[-40, -26], [40, -26], [26, 4], [-26, 4]], '#C9942A', 0.5), [line([[-32, -16], [32, -16]], '#8A5A1E', 4)])];
const book = () => [piece('book', poly([[-30, -4], [30, -4], [30, -24], [-30, -24]], '#E9C77E'), [line([[-18, -24], [-18, -4]], '#B4232C', 6), line([[18, -24], [18, -4]], '#B4232C', 6)])];

const svg = (pieces, rim = false) => toSVG(pieces, { rim });

module.exports = { hills, tree, bush, grass, deadTree, moon, pyre, palace, throne, dyeHouse, clothLine, dyePot, vatBack, vatFront, drops, lowWall, rock, offering, howlLines, den, wellBack, wellFront, jamunTree, fruit, waves, cracks, reeds, puddle, hut, stick, sun, fallLines, shield, brokenSpear, fallenHelmet, wheel, thornBush, dryLeaves, drum, creeper, room, cradle, waterPot, tears, lilyPads, net, channel, lionSkeleton, bonePile, sparkles, banyan, cot, hangingPot, brokenPot, barley, torn, dreamCloud, mansion, boneRock, fishBones, templeSite, log, wedge, chips, cucumbers, fence, mortar, hollow, nest, necklace, bowl, brassware, coins, boat, block, cleaver, peaks, barleyStalks, torch, lionPelt, mangoTree, cliff, bamboo, vineRope, silk, mudPool, pincer, splinter, mangoes, paintBrush, cart, stars, ashes, spade, hammer, geyser, lionFront, feather, quillBasket, cords, palm, palmLeaf, vilva, mudSplash, pour, stable, rice, snare, roseApples, scales, grainMeasure, cloud, wreck, curtain, redEyes, silkCotton, groundNet, riceGrains, bagNet, burrow, cordLine, snippedCords, goldBangle, kusha, mire, road, club, figTree, blanket, bundles, fallenGarland, snore, caveWall, mouseHole, bell, townHouses, island, fort, flames, smoke, moonReflection, gateway, spearRack, tent, temple, stake, chariot, banner, wishTree, goldCity, mattressBed, circle, lamp, hands, feast, flowerRain, swordFlat, book, gems, gold, riceBowl, svg };
