/* Browser side: paper cards in real depth, lit and shadowed by three.js. */
import * as THREE from 'three';

const THEMES = {
  dyer: { sky: ['#151A40', '#6A4A72'], ground: '#6E4C4A', amb: [0xc8c0ff, 1.9], sun: [0xdfe4ff, 2.0], sunPos: [-420, 700, 640], glow: [0xffa24c, 230000] },
  twilight: { sky: ['#3A2A66', '#F29A5A'], ground: '#6E6A44', amb: [0xffd8c8, 1.75], sun: [0xffc089, 2.3], sunPos: [560, 520, 640] },
  river: { sky: ['#9CCFE0', '#EAF2D8'], ground: '#3E86B0', amb: [0xf4f8ff, 1.9], sun: [0xfff4dc, 2.3], sunPos: [-420, 760, 620] },
  drought: { sky: ['#E9B45E', '#FBE3A8'], ground: '#C08A52', amb: [0xfff0d8, 1.85], sun: [0xffe2a8, 2.5], sunPos: [300, 760, 620] },
  indoor: { sky: ['#D9A86C', '#D9A86C'], ground: '#9A5A38', amb: [0xfff0d8, 1.9], sun: [0xffe4b8, 2.1], sunPos: [420, 700, 700] },
  dawn: { sky: ['#8FA8D0', '#F9C79A'], ground: '#8FAE52', amb: [0xffeade, 1.85], sun: [0xffd0a0, 2.4], sunPos: [-560, 520, 640] },
  lamp: { sky: ['#6A4A4E', '#6A4A4E'], ground: '#6E3E2C', amb: [0xd8c0ff, 1.55], sun: [0xffd0a0, 1.9], sunPos: [-420, 600, 700], glow: [0xffb04c, 260000] },
  forest: { sky: ['#BFE0E4', '#FBEBC2'], ground: '#8FAE52', amb: [0xfff4e0, 1.85], sun: [0xfff0d0, 2.5], sunPos: [-420, 760, 620] },
  night: { sky: ['#141B45', '#4A4580'], ground: '#37365A', amb: [0xaab4ff, 1.7], sun: [0xcfd8ff, 2.1], sunPos: [520, 640, 560], glow: [0xff8a3c, 900000] },
  court: { sky: ['#2D6E6A', '#E9C77E'], ground: '#B4653A', amb: [0xfff0d8, 1.9], sun: [0xffe4b8, 2.3], sunPos: [-300, 700, 700] },
};

const loadImage = (svg) => new Promise((res, rej) => {
  const img = new Image();
  img.onload = () => res(img);
  img.onerror = rej;
  img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
});

async function card({ markup, box }) {
  const [x, y, w, h] = box;
  const k = Math.min(3, 4096 / Math.max(w, h));
  const img = await loadImage(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="${box.join(' ')}" width="${w * k}" height="${h * k}">${markup}</svg>`);
  const canvas = document.createElement('canvas');
  canvas.width = Math.ceil(w * k);
  canvas.height = Math.ceil(h * k);
  canvas.getContext('2d').drawImage(img, 0, 0, canvas.width, canvas.height);
  const map = new THREE.CanvasTexture(canvas);
  map.colorSpace = THREE.SRGBColorSpace;
  map.anisotropy = 8;
  const geo = new THREE.PlaneGeometry(w, h);
  geo.translate(x + w / 2, -(y + h / 2), 0); // SVG y-down to world y-up, origin stays at the feet
  const group = new THREE.Group();
  // a few darkened copies behind the face give the card a visible paper edge
  for (let i = 3; i >= 0; i--) {
    const mat = new THREE.MeshLambertMaterial({ map, alphaTest: 0.5, color: i ? 0x9a8a74 : 0xffffff, side: THREE.DoubleSide });
    const mesh = new THREE.Mesh(geo, mat);
    mesh.position.z = -i * 1.3;
    mesh.castShadow = i === 3;
    mesh.receiveShadow = i === 0;
    group.add(mesh);
  }
  return group;
}

function gradient(stops) {
  const c = document.createElement('canvas');
  c.width = 4;
  c.height = 512;
  const g = c.getContext('2d');
  const grd = g.createLinearGradient(0, 0, 0, 512);
  grd.addColorStop(0.1, stops[0]);
  grd.addColorStop(0.75, stops[1]);
  g.fillStyle = grd;
  g.fillRect(0, 0, 4, 512);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

window.renderScene = async function renderScene(spec) {
  const W = 1920;
  const H = 1080;
  const theme = THEMES[spec.theme];
  const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
  renderer.setSize(W, H, false);
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;
  const scene = new THREE.Scene();
  scene.background = gradient(theme.sky);
  const camera = new THREE.PerspectiveCamera(24, W / H, 10, 6000);
  const dist = (spec.frame || 900) / (W / H) / 2 / Math.tan((12 * Math.PI) / 180);
  camera.position.set(0, 265, dist);
  camera.lookAt(0, 168, 0);

  scene.add(new THREE.AmbientLight(theme.amb[0], theme.amb[1]));
  const sun = new THREE.DirectionalLight(theme.sun[0], theme.sun[1]);
  sun.position.set(...theme.sunPos);
  sun.castShadow = true;
  sun.shadow.mapSize.set(4096, 4096);
  Object.assign(sun.shadow.camera, { left: -900, right: 900, top: 900, bottom: -500, near: 10, far: 3000 });
  sun.shadow.bias = -0.0004;
  sun.shadow.radius = 5;
  scene.add(sun);
  if (theme.glow && spec.glowAt) {
    const p = new THREE.PointLight(theme.glow[0], theme.glow[1], 900, 2);
    p.position.set(...spec.glowAt);
    scene.add(p);
  }

  const ground = new THREE.Mesh(new THREE.PlaneGeometry(4000, 1100), new THREE.MeshLambertMaterial({ color: spec.ground || theme.ground }));
  ground.rotation.x = -Math.PI / 2;
  ground.position.set(0, -9, -200); // below the cream paper edge under the feet
  ground.receiveShadow = true;
  scene.add(ground);

  const actors = [];
  for (const item of spec.items) {
    const m = await card(item);
    m.position.set(item.x || 0, item.y || 0, item.z || 0);
    const s = item.scale || 1;
    m.scale.set(item.flip ? -s : s, item.flipY ? -s * (item.squash || 1) : s * (item.squash || 1), 1);
    if (item.rot) m.rotation.z = (item.rot * Math.PI) / 180;
    if (item.flat) { m.rotation.x = -Math.PI / 2; m.position.y = -7 + (item.y || 0); }
    if (item.noShadow) m.traverse((o) => { o.castShadow = false; o.receiveShadow = false; });
    if (item.unlit) m.traverse((o) => { if (o.isMesh) o.material = new THREE.MeshBasicMaterial({ map: o.material.map, alphaTest: 0.5, color: o.material.color }); });
    scene.add(m);
    if (item.who && !item.silhouette) actors.push({ who: item.who, main: !!item.main, m, item });
  }
  renderer.render(scene, camera);
  const report = actors.map(({ who, main, m, item }) => {
    m.updateMatrixWorld(true);
    const [x, y, w, h] = item.box;
    const pts = [[x + 10, -y - 10], [x + w - 10, -y - 10], [x + 10, -(y + h) + 10], [x + w - 10, -(y + h) + 10]].map(([px, py]) => new THREE.Vector3(px, py, 0).applyMatrix4(m.matrixWorld).project(camera));
    const xs = pts.map((p) => (p.x + 1) / 2);
    const ys = pts.map((p) => (1 - p.y) / 2);
    return { who, main, left: Math.min(...xs), right: Math.max(...xs), top: Math.min(...ys), bottom: Math.max(...ys) };
  });
  return { png: renderer.domElement.toDataURL('image/png'), report };
};
