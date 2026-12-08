'use strict';
const { blob, poly, tube, dot, line, piece, eye, shade, INK } = require('./paper');
const { garland } = require('./quadrupeds');

/* Elephant has its own rig: trunk, fan ear and pillar legs. */
function elephant({ coat = '#8E8A94', royal = false } = {}, { mood = 'neutral', pose = 'stand' } = {}) {
  const far = shade(coat, -0.2);
  const pillar = (name, x, c, front) => piece(name,
    tube([[x, -86], [x + (front ? 2 : -2), -46], [x, -12]], [front ? 34 : 40, 28, 30], c),
    [0, 1, 2].map((i) => dot(x - 9 + i * 9, -5, 3.6, '#E9DBBE')), { pivot: [x, -86] });
  const out = [
    piece('tail', tube([[-80, -116], [-96, -96], [-94, -60]], [9, 6, 4], coat), [blob([[-100, -62], [-90, -62], [-90, -44], [-98, -40]], INK)], { pivot: [-80, -116] }),
    pillar('leg-back-far', -34, far, false),
    pillar('leg-front-far', 62, far, true),
    piece('body', blob([[-90, -108], [-66, -152], [-6, -166], [44, -152], [72, -118], [58, -70], [4, -52], [-52, -58], [-82, -76]], coat),
      [line([[-58, -128], [-34, -100], [-54, -70]], far, 2.5), line([[-40, -66], [4, -60], [40, -70]], far, 2)], { pivot: [0, -108] }),
  ];
  if (royal) {
    out.push(piece('howdah-cloth', blob([[-52, -156], [24, -164], [34, -86], [-60, -82]], '#B4232C', 0.45),
      [line([[-56, -96], [32, -100]], '#E8B438', 7), dot(-14, -128, 13, '#E8B438'), dot(-14, -128, 6, '#2D5E3E'),
        ...[0, 1, 2, 3, 4, 5].map((i) => dot(-54 + i * 17, -78, 4.5, '#E8B438'))]));
  }
  out.push(pillar('leg-back', -62, coat, false), pillar('leg-front', 36, coat, true));

  const trunk = pose === 'trumpet'
    ? [[112, -146], [138, -130], [162, -150], [168, -188], [152, -208]]
    : pose === 'bow'
      ? [[112, -124], [130, -88], [136, -50], [150, -22], [172, -18]]
      : [[112, -146], [134, -112], [134, -72], [140, -42], [160, -42]];
  out.push(piece('tusk-far', tube([[96, -116], [118, -92], [146, -96]], [10, 7, 2], '#E5D8BC'), []));
  out.push(piece('head', [
    blob([[60, -168], [92, -188], [122, -172], [126, -132], [104, -106], [76, -104], [56, -132]], coat),
    tube(trunk, [42, 28, 20, 14, 11], coat),
  ], [
    ...[1, 2, 3].map((i) => line([[trunk[i][0] - 9, trunk[i][1] - 2], [trunk[i][0] + 9, trunk[i][1] + 2]], far, 1.8)),
    ...eye(100, -146, 5.5, mood),
  ], { pivot: [70, -130] }));
  out.push(piece('tusk', tube([[104, -110], [128, -80], [160, -86]], [12, 8, 2], '#FFF4DA')));
  out.push(piece('ear', blob([[62, -170], [88, -160], [92, -126], [84, -94], [60, -80], [38, -108], [36, -150]], coat),
    [blob([[62, -158], [80, -150], [82, -124], [76, -102], [62, -94], [48, -116], [47, -146]], shade('#D99A8B', royal ? 0.1 : 0)), line([[58, -148], [68, -126], [62, -104]], shade('#D99A8B', -0.25), 2)],
    { pivot: [70, -165] }));
  if (royal) {
    out.push(piece('head-cloth', poly([[88, -188], [118, -178], [124, -146], [104, -160]], '#B4232C'), [dot(110, -170, 6, '#E8B438')]));
    out.push(garland([72, -100], [108, -104]));
  }
  return out;
}

module.exports = { elephant };
