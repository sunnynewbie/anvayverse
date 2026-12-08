// Cheap "inked cel" outline: duplicate a mesh's geometry, scale it up slightly,
// render only its back faces in a solid dark color behind the original mesh.
// Mirrors the Python renderer's dark outline on every flat-color shape (C.outline).
import * as THREE from 'three';
const { C } = require('../palette');

const OUTLINE_MATERIAL = new THREE.MeshBasicMaterial({
  color: C.outline,
  side: THREE.BackSide,
});

function withOutline(mesh, thickness = 1.06) {
  const outline = new THREE.Mesh(mesh.geometry, OUTLINE_MATERIAL);
  outline.scale.setScalar(thickness);
  const group = new THREE.Group();
  group.add(outline);
  group.add(mesh);
  return group;
}

module.exports = { withOutline };
