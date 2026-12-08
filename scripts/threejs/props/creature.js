// Generic animal builder covering every species the brief-inference keyword
// list can produce. One parametric rig per body plan (quadruped/bird/tortoise/
// crab/snake/fish) with per-species color/feature variation, rather than a
// fully bespoke file per animal - keeps the library coverage broad without
// needing hand-modeled assets for every species that might appear in a scene.
import * as THREE from 'three';
const { C } = require('../palette');
const { flatMat } = require('./material');
const { withOutline } = require('./outline');

const SPECIES = {
  pigeon: { plan: 'bird', body: C.cream, accent: C.gold },
  crow: { plan: 'bird', body: C.crow_black, accent: C.outline },
  owl: { plan: 'bird', body: C.fur_brown, accent: C.gold },
  swan: { plan: 'bird', body: C.white, accent: C.saffron },
  crane: { plan: 'bird', body: C.white, accent: C.crab_red },
  // The brahmin reborn as a golden goose (Suvannahamsa Jataka).
  golden_goose: { plan: 'bird', body: C.gold, accent: C.earth_dark },
  mouse: { plan: 'quadruped', body: C.fur_grey, scale: [0.5, 0.45, 0.8], ears: 'round', tail: 'long' },
  jackal: { plan: 'quadruped', body: C.fur_tawny, scale: [0.85, 0.85, 1.1], ears: 'pointed', tail: 'bushy' },
  lion: { plan: 'quadruped', body: C.fur_tawny, scale: [1.1, 1, 1.3], mane: true, tail: 'tuft' },
  tiger: { plan: 'quadruped', body: C.saffron, scale: [1.1, 1, 1.3], tail: 'tuft' },
  deer: { plan: 'quadruped', body: C.fur_brown, scale: [0.8, 0.9, 1.1], antlers: true, tail: 'short' },
  // "Golden-antlered" deer king variant - for stories (e.g. the Banyan Deer
  // Jataka) where the Bodhisatta is specifically a golden deer, distinct
  // from the ordinary herd.
  golden_deer: { plan: 'quadruped', body: C.gold, scale: [0.85, 0.95, 1.15], antlers: true, tail: 'short' },
  elephant: { plan: 'quadruped', body: C.fur_grey, earAccent: C.skin_warm, scale: [1.8, 1.6, 2], trunk: true, bigEars: true, tusks: true, tail: 'short' },
  donkey: { plan: 'quadruped', body: C.fur_brown, scale: [0.9, 0.9, 1.2], ears: 'long', tail: 'tuft' },
  // The flying "Cloud Horse" Bodhisatta (Valahassa Jataka) - a plain white
  // horse silhouette (no antlers/horns), flowing mane and tail.
  horse: { plan: 'quadruped', body: C.white, scale: [0.95, 1.05, 1.35], mane: true, tail: 'long' },
  monkey: { plan: 'quadruped', body: C.fur_brown, scale: [0.7, 0.8, 0.9], tail: 'long', ears: 'round' },
  cat: { plan: 'quadruped', body: C.fur_grey, scale: [0.6, 0.6, 0.8], ears: 'pointed', tail: 'long' },
  dog: { plan: 'quadruped', body: C.fur_brown, scale: [0.7, 0.7, 0.95], ears: 'pointed', tail: 'tuft' },
  goat: { plan: 'quadruped', body: C.cream, scale: [0.7, 0.75, 0.95], horns: true, tail: 'short' },
  camel: { plan: 'quadruped', body: C.sand_mid, scale: [1.1, 1.5, 1.6], hump: true, tail: 'tuft' },
  buffalo: { plan: 'quadruped', body: C.fur_dark, scale: [1.3, 1.1, 1.4], horns: true, tail: 'tuft' },
  tortoise: { plan: 'tortoise', body: C.leaf_mid, shell: C.earth_dark },
  crab: { plan: 'crab', body: C.crab_red },
  snake: { plan: 'snake', body: C.leaf_dark },
  frog: { plan: 'tortoise', body: C.leaf_mid, shell: C.grass, noShellDome: true },
  fish: { plan: 'fish', body: C.water_ripple },
  generic: { plan: 'quadruped', body: C.fur_brown, scale: [0.8, 0.8, 1], tail: 'short' },
};

function buildQuadrupedBody(spec) {
  const group = new THREE.Group();
  const [sx, sy, sz] = spec.scale || [0.8, 0.8, 1];
  const bodyMat = flatMat(spec.body);

  // CapsuleGeometry's long axis defaults to Y; rotate around X so it lies
  // along Z (nose-to-tail, front-to-back) to match where head/legs/tail are
  // attached below - rotating around Z instead (the earlier bug) put the
  // torso's long axis along X (sideways) while limbs still assumed a Z-long
  // body, producing a twisted silhouette with the rear facing the camera.
  const torso = withOutline(
    new THREE.Mesh(new THREE.CapsuleGeometry(20 * sy, 40 * sz, 4, 8), bodyMat)
  );
  torso.rotation.x = Math.PI / 2;
  torso.position.y = 24 * sy;
  torso.scale.set(sx, 1, 1);
  group.add(torso);

  const head = withOutline(new THREE.Mesh(new THREE.SphereGeometry(14 * sy, 10, 8), bodyMat));
  head.position.set(0, 30 * sy, 34 * sz);
  group.add(head);

  const legGeo = new THREE.CylinderGeometry(5, 4, 26 * sy, 6);
  const legPositions = [
    [-12 * sx, 12 * sy, 16 * sz],
    [12 * sx, 12 * sy, 16 * sz],
    [-12 * sx, 12 * sy, -16 * sz],
    [12 * sx, 12 * sy, -16 * sz],
  ];
  for (const [x, y, z] of legPositions) {
    const leg = withOutline(new THREE.Mesh(legGeo, bodyMat));
    leg.position.set(x, y, z);
    group.add(leg);
  }

  if (spec.ears === 'pointed') {
    [-1, 1].forEach((s) => {
      const ear = withOutline(new THREE.Mesh(new THREE.ConeGeometry(5, 12, 6), bodyMat));
      ear.position.set(s * 8 * sy, 42 * sy, 34 * sz);
      group.add(ear);
    });
  } else if (spec.ears === 'round') {
    [-1, 1].forEach((s) => {
      const ear = withOutline(new THREE.Mesh(new THREE.SphereGeometry(6, 8, 6), bodyMat));
      ear.position.set(s * 10 * sy, 40 * sy, 32 * sz);
      group.add(ear);
    });
  } else if (spec.ears === 'long') {
    [-1, 1].forEach((s) => {
      const ear = withOutline(new THREE.Mesh(new THREE.CylinderGeometry(3, 4, 22, 6), bodyMat));
      ear.position.set(s * 8 * sy, 46 * sy, 34 * sz);
      ear.rotation.z = s * 0.3;
      group.add(ear);
    });
  }
  if (spec.bigEars) {
    // A flattened sphere wedge (not a paper-thin disc) so the ear has real
    // volume and an outline, angled to fan outward-forward so it reads from
    // a front/three-quarter camera instead of going edge-on and vanishing.
    // Two-tone (body shade + a lighter accent) so it doesn't blend into the
    // body silhouette into one undifferentiated grey mass.
    [-1, 1].forEach((s) => {
      const ear = withOutline(
        new THREE.Mesh(
          new THREE.SphereGeometry(24 * sy, 10, 8, 0, Math.PI),
          flatMat(spec.body)
        )
      );
      ear.scale.set(1, 1.3, 0.25);
      ear.position.set(s * 30 * sy, 34 * sy, 26 * sz);
      ear.rotation.y = s * (Math.PI / 2 + 0.5);
      group.add(ear);

      if (spec.earAccent) {
        const inner = withOutline(
          new THREE.Mesh(
            new THREE.SphereGeometry(17 * sy, 10, 8, 0, Math.PI),
            flatMat(spec.earAccent)
          )
        );
        inner.scale.set(1, 1.3, 0.2);
        inner.position.set(s * 32 * sy, 34 * sy, 26 * sz);
        inner.rotation.y = s * (Math.PI / 2 + 0.5);
        group.add(inner);
      }
    });
  }

  if (spec.tusks) {
    [-1, 1].forEach((s) => {
      const tusk = withOutline(
        new THREE.Mesh(new THREE.ConeGeometry(3.5, 22, 6), flatMat(C.white))
      );
      tusk.position.set(s * 10 * sy, 18 * sy, 44 * sz);
      tusk.rotation.x = Math.PI / 2 - 0.4;
      group.add(tusk);
    });
  }

  if (spec.mane) {
    const mane = withOutline(
      new THREE.Mesh(new THREE.SphereGeometry(20 * sy, 10, 8), flatMat(C.fur_mane))
    );
    mane.position.set(0, 30 * sy, 30 * sz);
    group.add(mane);
  }

  if (spec.antlers) {
    [-1, 1].forEach((s) => {
      const antler = withOutline(
        new THREE.Mesh(new THREE.ConeGeometry(3, 26, 5), flatMat(C.bark))
      );
      antler.position.set(s * 8 * sy, 50 * sy, 32 * sz);
      antler.rotation.z = s * 0.25;
      group.add(antler);
    });
  }

  if (spec.horns) {
    [-1, 1].forEach((s) => {
      const horn = withOutline(
        new THREE.Mesh(new THREE.ConeGeometry(4, 16, 6), flatMat(C.outline))
      );
      horn.position.set(s * 7 * sy, 44 * sy, 32 * sz);
      horn.rotation.z = s * 0.4;
      group.add(horn);
    });
  }

  if (spec.trunk) {
    // Chained segments (like the person rig's arm/hand fix) so the trunk
    // visibly curves downward from the head instead of being one short
    // straight tube - each segment is a child of the previous one, attached
    // at its local tip, tapering and curving further with each link.
    const segmentDefs = [
      { len: 28, r1: 11, r2: 9, rot: 0.7 },
      { len: 24, r1: 9, r2: 6.5, rot: 0.85 },
      { len: 20, r1: 6.5, r2: 4, rot: 1.05 },
    ];
    let parent = group;
    // Anchored lower (below the tusks) and further forward (ahead of the
    // tusks) so it hangs down past the chin as the closest-to-camera
    // feature, instead of tucking in behind/between the tusks where it
    // reads as a barely-visible notch.
    let anchorY = 12 * sy;
    let anchorZ = 50 * sz;
    segmentDefs.forEach((def, i) => {
      const seg = withOutline(
        new THREE.Mesh(new THREE.CylinderGeometry(def.r2, def.r1, def.len, 8), bodyMat)
      );
      seg.rotation.x = def.rot;
      if (i === 0) {
        seg.position.set(0, anchorY, anchorZ);
      } else {
        seg.position.set(0, -def.len / 2, 0);
      }
      parent.add(seg);
      parent = seg;
    });
  }

  if (spec.hump) {
    const hump = withOutline(
      new THREE.Mesh(new THREE.SphereGeometry(16 * sy, 10, 8), bodyMat)
    );
    hump.position.set(0, 42 * sy, 0);
    group.add(hump);
  }

  const tailLen = { long: 36, bushy: 20, tuft: 24, short: 12 }[spec.tail] || 14;
  const tail = withOutline(
    new THREE.Mesh(new THREE.CylinderGeometry(3, 2, tailLen, 6), bodyMat)
  );
  tail.position.set(0, 26 * sy, -32 * sz);
  tail.rotation.x = -0.9;
  group.add(tail);
  if (spec.tail === 'tuft' || spec.tail === 'bushy') {
    const tuft = withOutline(
      new THREE.Mesh(new THREE.SphereGeometry(6, 8, 6), flatMat(C.fur_mane))
    );
    tuft.position.set(0, 14 * sy, -42 * sz);
    group.add(tuft);
  }

  return group;
}

function buildBirdBody(spec) {
  const group = new THREE.Group();
  const bodyMat = flatMat(spec.body);

  const body = withOutline(
    new THREE.Mesh(new THREE.SphereGeometry(20, 10, 8), bodyMat)
  );
  body.scale.set(0.9, 1, 1.3);
  body.position.y = 22;
  group.add(body);

  const head = withOutline(new THREE.Mesh(new THREE.SphereGeometry(11, 10, 8), bodyMat));
  head.position.set(0, 36, 20);
  group.add(head);

  const beak = withOutline(
    new THREE.Mesh(new THREE.ConeGeometry(4, 12, 6), flatMat(spec.accent))
  );
  beak.rotation.x = Math.PI / 2;
  beak.position.set(0, 35, 32);
  group.add(beak);

  [-1, 1].forEach((s) => {
    const wing = withOutline(
      new THREE.Mesh(new THREE.ConeGeometry(10, 30, 4), bodyMat)
    );
    wing.rotation.z = s * Math.PI / 2.2;
    wing.position.set(s * 18, 24, -4);
    group.add(wing);
  });

  const legGeo = new THREE.CylinderGeometry(2, 2, 16, 6);
  [-1, 1].forEach((s) => {
    const leg = withOutline(new THREE.Mesh(legGeo, flatMat(spec.accent)));
    leg.position.set(s * 6, 6, 0);
    group.add(leg);
  });

  return group;
}

function buildTortoiseBody(spec) {
  const group = new THREE.Group();
  const bodyMat = flatMat(spec.body);

  const shell = withOutline(
    new THREE.Mesh(new THREE.SphereGeometry(28, 12, 8, 0, Math.PI * 2, 0, Math.PI / 2), flatMat(spec.shell))
  );
  shell.position.y = 16;
  group.add(shell);

  const head = withOutline(new THREE.Mesh(new THREE.SphereGeometry(9, 8, 6), bodyMat));
  head.position.set(0, 14, 32);
  group.add(head);

  const legGeo = new THREE.CylinderGeometry(5, 4, 10, 6);
  const legPositions = [[-20, 6, 16], [20, 6, 16], [-20, 6, -16], [20, 6, -16]];
  for (const [x, y, z] of legPositions) {
    const leg = withOutline(new THREE.Mesh(legGeo, bodyMat));
    leg.position.set(x, y, z);
    group.add(leg);
  }

  return group;
}

function buildCrabBody(spec) {
  const group = new THREE.Group();
  const bodyMat = flatMat(spec.body);

  const body = withOutline(
    new THREE.Mesh(new THREE.SphereGeometry(22, 10, 8, 0, Math.PI * 2, 0, Math.PI / 2), bodyMat)
  );
  body.scale.set(1.3, 0.7, 1);
  body.position.y = 14;
  group.add(body);

  [-1, 1].forEach((s) => {
    const pincerArm = withOutline(
      new THREE.Mesh(new THREE.CylinderGeometry(3, 4, 18, 6), bodyMat)
    );
    pincerArm.position.set(s * 28, 16, 14);
    pincerArm.rotation.z = s * 0.6;
    group.add(pincerArm);

    const pincer = withOutline(
      new THREE.Mesh(new THREE.ConeGeometry(8, 14, 5), bodyMat)
    );
    pincer.position.set(s * 36, 18, 22);
    pincer.rotation.x = Math.PI / 2;
    group.add(pincer);
  });

  const legGeo = new THREE.CylinderGeometry(2.5, 2, 16, 5);
  for (let i = 0; i < 3; i++) {
    [-1, 1].forEach((s) => {
      const leg = withOutline(new THREE.Mesh(legGeo, bodyMat));
      leg.position.set(s * (22 + i * 4), 6, -4 - i * 10);
      leg.rotation.z = s * 0.9;
      group.add(leg);
    });
  }

  return group;
}

function buildSnakeBody(spec) {
  const group = new THREE.Group();
  const bodyMat = flatMat(spec.body);
  const segCount = 6;
  for (let i = 0; i < segCount; i++) {
    const seg = withOutline(
      new THREE.Mesh(new THREE.SphereGeometry(10 - i * 0.8, 8, 6), bodyMat)
    );
    seg.position.set(Math.sin(i * 0.6) * 14, 10, i * 16 - 40);
    group.add(seg);
  }
  const head = withOutline(new THREE.Mesh(new THREE.SphereGeometry(10, 8, 6), bodyMat));
  head.position.set(Math.sin(segCount * 0.6) * 14, 10, segCount * 16 - 40);
  group.add(head);
  return group;
}

function buildFishBody(spec) {
  const group = new THREE.Group();
  const bodyMat = flatMat(spec.body);
  const body = withOutline(
    new THREE.Mesh(new THREE.SphereGeometry(16, 10, 8), bodyMat)
  );
  body.scale.set(1, 0.8, 1.8);
  body.position.y = 14;
  group.add(body);
  const tail = withOutline(
    new THREE.Mesh(new THREE.ConeGeometry(12, 20, 4), bodyMat)
  );
  tail.rotation.x = Math.PI / 2;
  tail.position.set(0, 14, -28);
  group.add(tail);
  return group;
}

const BODY_PLAN_BUILDERS = {
  quadruped: buildQuadrupedBody,
  bird: buildBirdBody,
  tortoise: buildTortoiseBody,
  crab: buildCrabBody,
  snake: buildSnakeBody,
  fish: buildFishBody,
};

function buildCreature({ species = 'generic', scale = 1, flip = false } = {}) {
  const spec = SPECIES[species] || SPECIES.generic;
  const builder = BODY_PLAN_BUILDERS[spec.plan] || buildQuadrupedBody;
  const group = builder(spec);
  group.name = `creature:${species}`;
  group.scale.multiplyScalar(scale);
  if (flip) group.scale.x *= -1;
  return group;
}

module.exports = { buildCreature, SPECIES };
