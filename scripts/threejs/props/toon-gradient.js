// A real 3-step gradient map for MeshToonMaterial, so lit/shadow bands are
// actually visible (a flat 2-value default gradient reads as almost-unshaded).
import * as THREE from 'three';

let cached = null;

function getToonGradientMap() {
  if (cached) return cached;
  const data = new Uint8Array([80, 150, 255]); // dark band, mid band, lit band
  const tex = new THREE.DataTexture(data, 3, 1, THREE.RedFormat);
  tex.needsUpdate = true;
  tex.minFilter = THREE.NearestFilter;
  tex.magFilter = THREE.NearestFilter;
  tex.generateMipmaps = false;
  cached = tex;
  return tex;
}

module.exports = { getToonGradientMap };
