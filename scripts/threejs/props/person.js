// Human figure builder - mirrors draw_person() from the Python renderer's
// role-keyed costume colors (e.g. bodhisatta -> gold halo, king -> crimson),
// built from a fuller primitive rig: legs, tapered robe torso, arms, hands,
// head with simple face, and an optional sash/trim accent.
import * as THREE from 'three';
const { C } = require('../palette');
const { flatMat } = require('./material');
const { withOutline } = require('./outline');

const ROLE_COSTUME = {
  bodhisatta: { robe: C.gold, trim: C.gold_bright, halo: true },
  hawker: { robe: C.saffron, trim: C.earth_dark, halo: false },
  merchant: { robe: C.teal, trim: C.gold, halo: false },
  king: { robe: C.crimson, trim: C.gold, halo: false },
  grandmother: { robe: C.earth_dark, trim: C.cream, halo: false, longHair: true },
  granddaughter: { robe: C.saffron, trim: C.cream, halo: false, longHair: true },
  // Yakkha demons disguised as beautiful women (Valahassa Jataka) - a
  // striking crimson/gold costume to read as alluring-but-ominous, plus
  // long hair so she isn't visually identical to the unisex male rig.
  demoness: { robe: C.crimson, trim: C.gold_bright, halo: false, longHair: true },
  default: { robe: C.teal, trim: C.cream, halo: false },
};

const AGE_SCALE = {
  elderly: 0.92,
  adult: 1.0,
  child: 0.6,
};

function buildPerson({ role = 'default', age = 'adult', scale = 1, flip = false } = {}) {
  const costume = ROLE_COSTUME[role] || ROLE_COSTUME.default;
  const ageScale = AGE_SCALE[age] || AGE_SCALE.adult;
  const stoop = age === 'elderly' ? 0.08 : 0;

  const group = new THREE.Group();
  group.name = `person:${role}`;

  // Legs
  const legGeo = new THREE.CylinderGeometry(9, 7, 48, 8);
  const legMat = flatMat(C.earth_night);
  const leftLeg = withOutline(new THREE.Mesh(legGeo, legMat));
  leftLeg.position.set(-12, 24, 0);
  group.add(leftLeg);
  const rightLeg = withOutline(new THREE.Mesh(legGeo, legMat));
  rightLeg.position.set(12, 24, 0);
  group.add(rightLeg);

  // Feet
  const footGeo = new THREE.BoxGeometry(16, 8, 22);
  const footMat = flatMat(C.outline);
  const leftFoot = withOutline(new THREE.Mesh(footGeo, footMat));
  leftFoot.position.set(-12, 4, 6);
  group.add(leftFoot);
  const rightFoot = withOutline(new THREE.Mesh(footGeo, footMat));
  rightFoot.position.set(12, 4, 6);
  group.add(rightFoot);

  // Torso: tapered robe (wider at hem, narrower at shoulders)
  const torso = withOutline(
    new THREE.Mesh(new THREE.CylinderGeometry(26, 38, 95, 10), flatMat(costume.robe))
  );
  torso.position.y = 95;
  torso.rotation.x = stoop;
  group.add(torso);

  // Sash / trim band at the waist
  const sash = withOutline(
    new THREE.Mesh(new THREE.TorusGeometry(31, 4, 6, 16), flatMat(costume.trim))
  );
  sash.rotation.x = Math.PI / 2 + stoop;
  sash.position.y = 70;
  group.add(sash);

  // Neck
  const neck = withOutline(
    new THREE.Mesh(new THREE.CylinderGeometry(9, 11, 14, 8), flatMat(C.skin_warm))
  );
  neck.position.y = 142;
  group.add(neck);

  // Head
  const head = withOutline(
    new THREE.Mesh(new THREE.SphereGeometry(21, 12, 10), flatMat(C.skin_warm))
  );
  head.position.y = 165;
  group.add(head);

  // Simple face: two eye dots, keeps the "folk toy" readability without full rigging
  const eyeGeo = new THREE.SphereGeometry(2.4, 6, 6);
  const eyeMat = new THREE.MeshBasicMaterial({ color: C.outline });
  const leftEye = new THREE.Mesh(eyeGeo, eyeMat);
  leftEye.position.set(-7, 166, 18);
  group.add(leftEye);
  const rightEye = new THREE.Mesh(eyeGeo, eyeMat);
  rightEye.position.set(7, 166, 18);
  group.add(rightEye);

  // Hair cap (simple dark dome) unless elderly grey
  const hairColor = age === 'elderly' ? C.fur_grey : C.fur_dark;
  const hair = new THREE.Mesh(
    new THREE.SphereGeometry(21.5, 12, 10, 0, Math.PI * 2, 0, Math.PI * 0.42),
    flatMat(hairColor)
  );
  hair.position.y = 169;
  group.add(hair);

  // Long hair: a tapered shape hanging down the back, so feminine roles
  // aren't visually identical to the unisex rig's short hair cap.
  if (costume.longHair) {
    const longHair = withOutline(
      new THREE.Mesh(new THREE.ConeGeometry(16, 70, 10), flatMat(hairColor))
    );
    longHair.rotation.x = Math.PI;
    longHair.position.set(0, 135, -14);
    group.add(longHair);
  }

  // Arms, slightly forward/out. Hands are parented to each arm group at the
  // cylinder's local bottom tip (-halfHeight), so they track the arm's actual
  // rotated end point instead of a hand-guessed world coordinate that only
  // happened to line up for one specific rotation value.
  const ARM_LENGTH = 62;
  const ARM_TIP_LOCAL_Y = -ARM_LENGTH / 2;
  const armGeo = new THREE.CylinderGeometry(7.5, 6, ARM_LENGTH, 8);
  const armMat = flatMat(costume.robe);
  const handGeo = new THREE.SphereGeometry(8, 8, 6);
  const handMat = flatMat(C.skin_warm);

  function buildArm(sign) {
    const arm = withOutline(new THREE.Mesh(armGeo, armMat));
    arm.position.set(sign * 38, 108, 10);
    arm.rotation.z = sign * (Math.PI / 7);
    arm.rotation.x = -0.3;

    const hand = withOutline(new THREE.Mesh(handGeo, handMat));
    hand.position.set(0, ARM_TIP_LOCAL_Y, 0);
    arm.add(hand);

    return arm;
  }

  group.add(buildArm(-1));
  group.add(buildArm(1));

  if (costume.halo) {
    const halo = new THREE.Mesh(
      new THREE.TorusGeometry(26, 3, 8, 20),
      new THREE.MeshBasicMaterial({ color: C.gold_bright })
    );
    halo.position.y = 168;
    halo.rotation.x = Math.PI / 2;
    group.add(halo);
  }

  group.scale.setScalar(scale * ageScale);
  if (flip) group.scale.x *= -1;
  return group;
}

module.exports = { buildPerson };
