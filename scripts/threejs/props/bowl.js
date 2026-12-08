// Bowl prop builder - mirrors draw_bowl() from the Python renderer.
// `golden` toggles the tarnished/golden material swap central to "The Golden Bowl".
// Built from a lathed hemisphere body + a rim ring + a small foot, so it reads
// as a real vessel rather than a flat dome.
import * as THREE from 'three';
const { C } = require('../palette');
const { flatMat } = require('./material');
const { withOutline } = require('./outline');

function buildBowl({ scale = 1, golden = false } = {}) {
  const group = new THREE.Group();
  group.name = `bowl:${golden ? 'golden' : 'tarnished'}`;

  const bodyColor = golden ? C.gold_bright : C.fur_dark;
  const rimColor = golden ? C.gold : C.outline;

  const body = withOutline(
    new THREE.Mesh(
      new THREE.SphereGeometry(26, 14, 10, 0, Math.PI * 2, Math.PI / 2, Math.PI / 2),
      flatMat(bodyColor)
    )
  );
  body.position.y = 14;
  group.add(body);

  const rim = withOutline(
    new THREE.Mesh(new THREE.TorusGeometry(26, 2.6, 6, 20), flatMat(rimColor))
  );
  rim.rotation.x = Math.PI / 2;
  rim.position.y = 14;
  group.add(rim);

  const foot = withOutline(
    new THREE.Mesh(new THREE.CylinderGeometry(8, 10, 6, 10), flatMat(C.outline))
  );
  foot.position.y = 3;
  group.add(foot);

  if (golden) {
    const highlight = new THREE.Mesh(
      new THREE.SphereGeometry(5, 8, 6),
      new THREE.MeshBasicMaterial({ color: C.gold_bright })
    );
    highlight.position.set(10, 22, 14);
    group.add(highlight);
  }

  group.scale.setScalar(scale);
  return group;
}

module.exports = { buildBowl };
