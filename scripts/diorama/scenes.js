'use strict';
/*
 * Proof scenes: one per mood of lighting. x = left/right, z = depth (negative is farther),
 * y = height above ground. Units are puppet drawing units; the frame is `frame` wide at z = 0.
 */
const farHills = (c, z) => ({ set: ['hills', c, [[-640, -110], [-420, -40], [-190, -170], [40, -60], [300, -190], [520, -70], [700, -130]]], z, noShadow: true });

module.exports = [
  {
    id: 'blue-jackal-court',
    theme: 'forest',
    frame: 880,
    items: [
      farHills('#9DBF9A', -620),
      { set: ['hills', '#7BA55E', [[-600, -40], [-330, -90], [-80, -30], [220, -100], [470, -35], [680, -80]]], z: -420, noShadow: true },
      { set: ['tree'], x: -440, z: -260, scale: 1.15 },
      { set: ['tree', { leaf: '#557F36', h: 280 }], x: 450, z: -300, scale: 1.2 },
      { set: ['tree', { leaf: '#2F5A3C', h: 250 }], x: 120, z: -380 },
      { set: ['bush'], x: -260, z: -120, scale: 1.3 },
      { who: 'jackal-blue', x: 170, z: 10, scale: 1.25, flip: true, mood: 'sly' },
      { who: 'lion', x: -120, z: -60, scale: 1.15, pose: 'bow', mood: 'scared' },
      { who: 'tiger', x: -320, z: 40, pose: 'sit', mood: 'scared' },
      { who: 'deer-doe', x: 320, z: -90, flip: true },
      { who: 'monkey', x: 300, z: 90, flip: true, mood: 'happy' },
      { who: 'hare', x: 6, z: 120, pose: 'sit' },
      { set: ['grass'], x: -400, z: 170 },
      { set: ['grass', '#6E9B3F'], x: 390, z: 150, scale: 1.3 },
      { set: ['bush', '#3F6B3A'], x: 470, z: 90 },
    ],
  },
  {
    id: 'vikram-betaal-night',
    theme: 'night',
    frame: 860,
    glowAt: [-280, 90, 40],
    items: [
      { set: ['moon'], x: -270, y: 330, z: -560, unlit: true, noShadow: true },
      farHills('#2B2C58', -540),
      { set: ['deadTree'], x: 190, z: -130, scale: 1.05 },
      { set: ['deadTree'], x: -420, z: -330, scale: 0.8, flip: true },
      { who: 'betaal-hanging', x: 62, y: 76, z: -100, mood: 'sly' },
      { who: 'vikramaditya', x: -110, z: 30, scale: 1.1, mood: 'neutral' },
      { set: ['pyre'], x: -300, z: -20, unlit: true },
      { who: 'jackal', x: 300, z: 60, flip: true, pose: 'sit', scale: 0.85 },
      { set: ['grass', '#2E2A48'], x: -360, z: 150, scale: 1.3 },
      { set: ['grass', '#2E2A48'], x: 380, z: 140, scale: 1.2 },
    ],
  },
  {
    id: 'royal-court',
    theme: 'court',
    frame: 880,
    items: [
      { set: ['palace'], z: -300 },
      { set: ['throne'], x: -250, z: -90 },
      { who: 'king', x: -250, z: -40, scale: 1.05 },
      { who: 'queen', x: -370, z: 0, mood: 'happy' },
      { who: 'minister', x: -130, z: 20, pose: 'speak' },
      { who: 'brahmin', x: 90, z: 10, flip: true, pose: 'namaste' },
      { who: 'merchant', x: 190, z: 50, flip: true },
      { who: 'soldier', x: 390, z: -80, flip: true },
      { who: 'parrot', x: 30, z: 110, flip: true, scale: 0.8 },
    ],
  },
];
