// esbuild entry point: bundled into scene-renderer.bundle.js and loaded by
// scene-renderer.html. Exposes window.renderScene(sceneSpec) -> PNG data URL.
import * as THREE from 'three';
const { buildBackdrop } = require('./props/backdrop');
const { buildHut } = require('./props/hut');
const { buildPerson } = require('./props/person');
const { buildBowl } = require('./props/bowl');
const { buildTree, buildRock, buildShrub } = require('./props/tree');
const { buildCreature } = require('./props/creature');

const BUILDERS = {
  hut: buildHut,
  person: buildPerson,
  bowl: buildBowl,
  tree: buildTree,
  rock: buildRock,
  shrub: buildShrub,
  creature: buildCreature,
};

const WIDTH = 1920;
const HEIGHT = 1080;

function renderScene(spec) {
  const scene = new THREE.Scene();

  const backdrop = buildBackdrop({ biome: spec.biome, timeOfDay: spec.timeOfDay });
  scene.add(backdrop);

  for (const actor of spec.actors || []) {
    const builder = BUILDERS[actor.builder];
    if (!builder) continue;
    const obj = builder(actor.args || {});
    obj.position.set(actor.position.x, actor.position.y, actor.position.z);
    obj.rotation.y = actor.rotationY || 0;
    obj.scale.multiplyScalar(actor.scale || 1);
    scene.add(obj);
  }

  const { distance, fov, height, lookAtY } = spec.camera;
  const camera = new THREE.PerspectiveCamera(fov, WIDTH / HEIGHT, 1, 5000);
  camera.position.set(0, height, distance);
  camera.lookAt(0, lookAtY, 0);

  const sun = new THREE.DirectionalLight(spec.lighting.sunColor, spec.lighting.sunIntensity);
  sun.position.set(260, 420, 260);
  scene.add(sun);

  // Soft cool fill light from the opposite side, so toon bands have a visible
  // second value instead of one flat-lit side and one pure-black side.
  const fill = new THREE.DirectionalLight('#9fb8cc', spec.lighting.sunIntensity * 0.35);
  fill.position.set(-300, 200, -200);
  scene.add(fill);

  const ambient = new THREE.AmbientLight(spec.lighting.ambientColor, spec.lighting.ambientIntensity);
  scene.add(ambient);

  const canvas = document.getElementById('render-canvas');
  const renderer = new THREE.WebGLRenderer({
    canvas,
    antialias: true,
    alpha: false,
    preserveDrawingBuffer: true,
  });
  renderer.setPixelRatio(1);
  renderer.setSize(WIDTH, HEIGHT, false);
  renderer.render(scene, camera);

  const dataUrl = canvas.toDataURL('image/png');
  renderer.dispose();
  return dataUrl;
}

window.renderScene = renderScene;
