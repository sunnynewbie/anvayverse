// Humble earthen hut builder - mirrors draw_hut() from the Python renderer,
// extended with a thatch-ridged roof, inset doorway, a small window, and
// corner support posts for a less flat, more built-up silhouette.
import * as THREE from 'three';
const { C } = require('../palette');
const { flatMat } = require('./material');
const { withOutline } = require('./outline');

function buildHut({ scale = 1 } = {}) {
  const group = new THREE.Group();
  group.name = 'hut';

  const walls = withOutline(
    new THREE.Mesh(new THREE.CylinderGeometry(92, 102, 115, 12), flatMat(C.mud))
  );
  walls.position.y = 58;
  group.add(walls);

  // Roof: base cone + a smaller cap cone for a two-tier thatch silhouette
  const roofBase = withOutline(
    new THREE.Mesh(new THREE.ConeGeometry(132, 70, 12), flatMat(C.earth_dark))
  );
  roofBase.position.y = 150;
  group.add(roofBase);

  const roofCap = withOutline(
    new THREE.Mesh(new THREE.ConeGeometry(55, 45, 12), flatMat(C.bark))
  );
  roofCap.position.y = 205;
  group.add(roofCap);

  // Thatch ridge bumps ringing the base of the roof
  const bumpGeo = new THREE.SphereGeometry(10, 6, 5);
  const bumpMat = flatMat(C.earth_dark);
  const bumpCount = 10;
  for (let i = 0; i < bumpCount; i++) {
    const angle = (i / bumpCount) * Math.PI * 2;
    const bump = new THREE.Mesh(bumpGeo, bumpMat);
    bump.position.set(Math.cos(angle) * 115, 122, Math.sin(angle) * 115);
    group.add(bump);
  }

  // Inset doorway (darker recessed box) with a frame
  const doorway = withOutline(
    new THREE.Mesh(new THREE.BoxGeometry(42, 72, 8), flatMat(C.earth_night))
  );
  doorway.position.set(0, 36, 98);
  group.add(doorway);

  const doorFrame = new THREE.Mesh(new THREE.BoxGeometry(50, 80, 4), flatMat(C.bark));
  doorFrame.position.set(0, 40, 94);
  group.add(doorFrame);

  // Small window
  const window_ = withOutline(
    new THREE.Mesh(new THREE.BoxGeometry(18, 18, 6), flatMat(C.earth_night))
  );
  window_.position.set(-55, 72, 72);
  group.add(window_);

  // Corner support posts
  const postGeo = new THREE.CylinderGeometry(5, 5, 110, 6);
  const postMat = flatMat(C.bark);
  const postPositions = [
    [78, 55, 55],
    [-78, 55, 55],
    [78, 55, -55],
    [-78, 55, -55],
  ];
  for (const [x, y, z] of postPositions) {
    const post = new THREE.Mesh(postGeo, postMat);
    post.position.set(x, y, z);
    group.add(post);
  }

  group.scale.setScalar(scale);
  return group;
}

module.exports = { buildHut };
