// Backdrop builder: sky/ground/hills for the "toy-shrine diorama" style.
// Mirrors draw_backdrop() from scripts/generate_jataka_scenes.py (biome x time_of_day),
// but as real 3D geometry with a toon-shaded sky dome, layered ground, and
// scattered ground clutter (rocks/shrubs) instead of one flat empty plane.
import * as THREE from 'three';
const { C } = require('../palette');
const { flatMat } = require('./material');
const { buildRock, buildShrub } = require('./tree');

const TIME_SKY = {
  day: C.sky_day,
  dawn: C.sky_dawn,
  night: C.sky_night,
};

const TIME_HILL = {
  day: [C.hill_far, C.hill_mid],
  dawn: [C.hill_far, C.hill_mid],
  night: [C.hill_night_far, C.hill_night_mid],
};

function groundPlane(color, size, y) {
  const geo = new THREE.PlaneGeometry(size, size, 1, 1);
  const mesh = new THREE.Mesh(geo, flatMat(color));
  mesh.rotation.x = -Math.PI / 2;
  mesh.position.y = y;
  return mesh;
}

// Deterministic scatter: fixed count/positions per call so the same brief
// always renders the same image (no Math.random in the render path).
function scatterClutter(group, { count = 6, colorSeeds = [] } = {}) {
  for (let i = 0; i < count; i++) {
    const angle = (i / count) * Math.PI * 2 + 0.3;
    const dist = 260 + (i % 3) * 90;
    const x = Math.cos(angle) * dist;
    const z = 180 + Math.sin(angle) * dist * 0.4;
    const isRock = i % 2 === 0;
    const prop = isRock
      ? buildRock({ scale: 0.8 + (i % 3) * 0.15, rotationSeed: i * 0.7 })
      : buildShrub({ scale: 0.7 + (i % 2) * 0.2 });
    prop.position.set(x, -0.5, z);
    group.add(prop);
  }
}

function distantHillRange(group, color, baseY, zDepth, count, peakHeight) {
  for (let i = 0; i < count; i++) {
    const hill = new THREE.Mesh(new THREE.ConeGeometry(220, peakHeight, 7), flatMat(color));
    hill.position.set((i - (count - 1) / 2) * 340, baseY + peakHeight / 2 - 10, zDepth);
    group.add(hill);
  }
}

const BIOMES = {
  forest(group, hillColors) {
    group.add(groundPlane(hillColors[0], 4000, -2));
    group.add(groundPlane(C.grass, 4000, -1));
    distantHillRange(group, hillColors[1], -2, -650, 3, 160);
    distantHillRange(group, hillColors[0], -2, -850, 4, 100);
    scatterClutter(group, { count: 8 });
  },
  village_hut(group, hillColors) {
    group.add(groundPlane(hillColors[0], 4000, -2));
    group.add(groundPlane(C.earth, 4000, -1));
    distantHillRange(group, hillColors[1], -2, -700, 3, 120);
    scatterClutter(group, { count: 5 });
  },
  desert(group, hillColors) {
    group.add(groundPlane(hillColors[0], 4000, -2));
    group.add(groundPlane(C.sand_mid, 4000, -1));
    for (let i = 0; i < 3; i++) {
      const dune = new THREE.Mesh(new THREE.SphereGeometry(180, 10, 6), flatMat(C.sand_far));
      dune.scale.set(1.6, 0.5, 1);
      dune.position.set((i - 1) * 420, -40, -500 - i * 80);
      group.add(dune);
    }
  },
  stable(group, hillColors) {
    // Royal elephant stables: straw ground, wooden stall posts/rails, a feed
    // trough - distinct from generic palace (stone pillars) or forest (empty
    // field), so "stables" scenes don't get misread as either.
    group.add(groundPlane(hillColors[0], 4000, -2));
    group.add(groundPlane(C.sand_mid, 4000, -1)); // straw-colored ground

    const backWall = new THREE.Mesh(new THREE.BoxGeometry(2200, 260, 16), flatMat(C.bark));
    backWall.position.set(0, 130, -420);
    group.add(backWall);

    // A row of stall posts with a crimson-trimmed top rail (royal stable accent)
    const postGeo = new THREE.CylinderGeometry(9, 11, 220, 8);
    const postMat = flatMat(C.bark);
    for (let i = -3; i <= 3; i++) {
      const post = new THREE.Mesh(postGeo, postMat);
      post.position.set(i * 150, 110, -400);
      group.add(post);
    }
    const railGeo = new THREE.BoxGeometry(2250, 18, 16);
    const rail = new THREE.Mesh(railGeo, flatMat(C.crimson));
    rail.position.set(0, 210, -400);
    group.add(rail);

    // Feed trough in the foreground
    const trough = new THREE.Mesh(new THREE.BoxGeometry(140, 30, 50), flatMat(C.earth_dark));
    trough.position.set(240, 15, 120);
    group.add(trough);

    // A few straw-bale clumps for ground texture
    for (let i = 0; i < 4; i++) {
      const bale = new THREE.Mesh(new THREE.CylinderGeometry(22, 22, 36, 8), flatMat(C.gold));
      bale.rotation.z = Math.PI / 2;
      bale.position.set(-300 + i * 60, 22, -180 + (i % 2) * 40);
      group.add(bale);
    }
  },
  palace(group) {
    group.add(groundPlane(C.palace_floor, 4000, -1));
    const wall = new THREE.Mesh(new THREE.BoxGeometry(3000, 500, 20), flatMat(C.palace_wall));
    wall.position.set(0, 230, -500);
    group.add(wall);
    for (let i = -3; i <= 3; i++) {
      const pillar = new THREE.Mesh(new THREE.CylinderGeometry(22, 26, 420, 10), flatMat(C.palace_arch));
      pillar.position.set(i * 240, 210, -480);
      group.add(pillar);
    }
  },
  river(group) {
    group.add(groundPlane(C.earth, 4000, -1));
    const water = new THREE.Mesh(new THREE.PlaneGeometry(4000, 400), flatMat(C.water_mid));
    water.rotation.x = -Math.PI / 2;
    water.position.set(0, -0.5, 200);
    group.add(water);
    scatterClutter(group, { count: 4 });
  },
  pond(group) {
    group.add(groundPlane(C.grass, 4000, -1));
    const water = new THREE.Mesh(new THREE.CircleGeometry(300, 24), flatMat(C.water_deep));
    water.rotation.x = -Math.PI / 2;
    water.position.set(0, -0.5, 100);
    group.add(water);
    scatterClutter(group, { count: 6 });
  },
  ocean(group) {
    group.add(groundPlane(C.sand_near, 4000, -1));
    const water = new THREE.Mesh(new THREE.PlaneGeometry(4000, 1200), flatMat(C.water_deep));
    water.rotation.x = -Math.PI / 2;
    water.position.set(0, -0.5, -200);
    group.add(water);
  },
};

function addSky(group, timeOfDay) {
  const skyColor = TIME_SKY[timeOfDay] || TIME_SKY.day;
  const sky = new THREE.Mesh(
    new THREE.SphereGeometry(2000, 16, 12),
    new THREE.MeshBasicMaterial({ color: skyColor, side: THREE.BackSide })
  );
  group.add(sky);

  if (timeOfDay === 'night') {
    const moon = new THREE.Mesh(new THREE.CircleGeometry(60, 16), flatMat(C.moon));
    moon.position.set(400, 500, -1200);
    moon.lookAt(0, 500, 0);
    group.add(moon);
  } else {
    const sunColor = timeOfDay === 'dawn' ? C.gold : C.gold_bright;
    const sun = new THREE.Mesh(
      new THREE.CircleGeometry(70, 16),
      new THREE.MeshBasicMaterial({ color: sunColor })
    );
    sun.position.set(-500, timeOfDay === 'dawn' ? 220 : 560, -1300);
    sun.lookAt(0, sun.position.y, 0);
    group.add(sun);

    // A few flat cloud puffs for sky variety
    for (let i = 0; i < 3; i++) {
      const cloud = new THREE.Mesh(
        new THREE.SphereGeometry(70, 8, 6),
        new THREE.MeshBasicMaterial({ color: C.cream })
      );
      cloud.scale.set(2.2, 0.7, 1);
      cloud.position.set(i * 450 - 300, 420 + i * 30, -1400);
      group.add(cloud);
    }
  }
}

function buildBackdrop({ biome = 'forest', timeOfDay = 'day' }) {
  const group = new THREE.Group();
  group.name = `backdrop:${biome}:${timeOfDay}`;

  addSky(group, timeOfDay);

  const hillColors = TIME_HILL[timeOfDay] || TIME_HILL.day;
  const builder = BIOMES[biome] || BIOMES.forest;
  builder(group, hillColors);

  return group;
}

module.exports = { buildBackdrop };
