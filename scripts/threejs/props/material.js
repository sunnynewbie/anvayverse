// Shared toon material factory used by every prop builder, so the cel-shading
// bands are consistent and actually visible (uses a real 3-step gradient map).
import * as THREE from 'three';
const { getToonGradientMap } = require('./toon-gradient');

function flatMat(color) {
  return new THREE.MeshToonMaterial({ color, gradientMap: getToonGradientMap() });
}

module.exports = { flatMat };
