// Shared base palette ported 1:1 from the Python Pillow renderer's `C` dict
// (scripts/generate_jataka_scenes.py). Hex strings for direct use as THREE.Color input.
// Per-story palettes (jataka-tales.stories.json -> colorPalette) take precedence over
// these where they overlap; this is the fallback for anything a story palette doesn't cover.

function rgbToHex([r, g, b]) {
  return '#' + [r, g, b].map((v) => v.toString(16).padStart(2, '0')).join('');
}

const RGB = {
  sky_day: [244, 234, 216],
  sky_sunlit: [248, 240, 224],
  sky_dawn: [232, 190, 152],
  sky_night: [29, 36, 54],
  sky_overcast: [222, 214, 200],
  hill_far: [184, 196, 178],
  hill_mid: [132, 158, 124],
  hill_night_far: [42, 54, 72],
  hill_night_mid: [34, 52, 46],
  grass: [108, 138, 98],
  earth: [158, 126, 94],
  earth_dark: [124, 96, 70],
  earth_night: [44, 40, 36],
  sand_far: [226, 192, 138],
  sand_mid: [212, 172, 114],
  sand_near: [194, 150, 92],
  water_deep: [46, 104, 138],
  water_mid: [68, 132, 168],
  water_ripple: [146, 196, 220],
  mud: [134, 106, 78],
  palace_wall: [234, 220, 196],
  palace_arch: [198, 176, 144],
  palace_floor: [188, 164, 132],
  rim: [255, 253, 247],
  outline: [42, 26, 18],
  gold: [232, 180, 56],
  gold_bright: [250, 212, 88],
  saffron: [216, 102, 42],
  crimson: [176, 48, 42],
  teal: [48, 112, 104],
  cream: [248, 242, 230],
  white: [252, 250, 245],
  bark: [102, 68, 44],
  leaf_dark: [46, 96, 58],
  leaf_mid: [72, 128, 78],
  skin_warm: [196, 138, 92],
  skin_deep: [164, 108, 68],
  fur_tawny: [212, 152, 74],
  fur_mane: [148, 84, 36],
  fur_grey: [144, 140, 136],
  fur_brown: [138, 94, 58],
  fur_dark: [68, 64, 62],
  crow_black: [42, 44, 52],
  crab_red: [204, 78, 52],
  moon: [255, 248, 220],
};

const C = Object.fromEntries(Object.entries(RGB).map(([k, v]) => [k, rgbToHex(v)]));

module.exports = { C, rgbToHex };
