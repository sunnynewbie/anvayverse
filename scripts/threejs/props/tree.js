// Tree/shrub/rock builder - small ground-clutter props used both standalone
// (tree.js's buildTree) and scattered by backdrop.js to fill otherwise-empty
// ground planes.
import * as THREE from 'three';
const { C } = require('../palette');
const { flatMat } = require('./material');
const { withOutline } = require('./outline');

function buildTree({ scale = 1, flip = false } = {}) {
  const group = new THREE.Group();
  group.name = 'tree';

  const trunk = withOutline(
    new THREE.Mesh(new THREE.CylinderGeometry(7, 10, 60, 7), flatMat(C.bark))
  );
  trunk.position.y = 30;
  group.add(trunk);

  const canopyColors = [C.leaf_dark, C.leaf_mid, C.leaf_dark];
  canopyColors.forEach((color, i) => {
    const canopy = withOutline(
      new THREE.Mesh(new THREE.IcosahedronGeometry(32 - i * 6, 0), flatMat(color))
    );
    canopy.position.set((i - 1) * 10, 78 + i * 24, (i % 2) * 8 - 4);
    group.add(canopy);
  });

  group.scale.setScalar(scale);
  if (flip) group.scale.x *= -1;
  return group;
}

function buildRock({ scale = 1, rotationSeed = 0 } = {}) {
  const rock = withOutline(
    new THREE.Mesh(new THREE.DodecahedronGeometry(14, 0), flatMat(C.hill_mid))
  );
  rock.scale.set(1, 0.6, 1);
  rock.rotation.y = rotationSeed; // deterministic: caller varies this per instance
  const group = new THREE.Group();
  group.add(rock);
  group.scale.setScalar(scale);
  return group;
}

function buildShrub({ scale = 1 } = {}) {
  const shrub = withOutline(
    new THREE.Mesh(new THREE.IcosahedronGeometry(16, 0), flatMat(C.leaf_mid))
  );
  shrub.position.y = 12;
  const group = new THREE.Group();
  group.add(shrub);
  group.scale.setScalar(scale);
  return group;
}

module.exports = { buildTree, buildRock, buildShrub };
