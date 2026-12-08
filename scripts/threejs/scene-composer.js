// Data-driven scene composer: maps a structured illustration brief to a plain,
// serializable SceneSpec (no live THREE objects - this runs in Node, the spec is
// handed across to the browser-side renderer via page.evaluate).
//
// This single function replaces the old Python renderer's one hand-written
// if/elif branch per scene: every scene is produced by consulting brief fields
// (setting/characters/placement_hint/composition/mood/time_of_day) instead of a
// unique hardcoded function.

const PLACEMENT_X = {
  left: -220,
  right: 220,
  center: 0,
  left_right_facing: 0, // handled specially below (two actors, mirrored)
};

// height/lookAtY tuned for the ~190-unit-tall person rig (feet at y=0, head ~186).
const COMPOSITION_CAMERA = {
  wide: { distance: 620, fov: 38, height: 150, lookAtY: 95 },
  medium: { distance: 460, fov: 32, height: 135, lookAtY: 105 },
  close_up: { distance: 420, fov: 26, height: 140, lookAtY: 130 },
  two_shot: { distance: 420, fov: 34, height: 130, lookAtY: 100 },
  // Tighter than `wide` - for a large+small animal pair (e.g. elephant+dog),
  // `wide` leaves fine features like a trunk only a few pixels wide.
  animal_pair: { distance: 440, fov: 34, height: 130, lookAtY: 70 },
  // `close_up`'s height/lookAtY assume the ~190-unit person rig and frame a
  // low quadruped (~60-90 units tall) almost entirely below the visible
  // frame. Use this for a close shot on a single animal instead.
  animal_close_up: { distance: 300, fov: 28, height: 70, lookAtY: 35 },
};

const MOOD_LIGHTING = {
  // ambientIntensity raised (same reasoning as `somber` above): geometry
  // facing away from the sun is ambient-lit only, and the old 0.5 rendered
  // backlit surfaces (e.g. a white horse seen from behind) as a near-black
  // silhouette instead of a dim-but-recognizable cool grey.
  tense: { sunColor: '#8899aa', sunIntensity: 0.9, ambientColor: '#55687a', ambientIntensity: 0.65 },
  peaceful: { sunColor: '#ffe9c2', sunIntensity: 1.0, ambientColor: '#cfe0d8', ambientIntensity: 0.7 },
  joyful: { sunColor: '#ffd98a', sunIntensity: 1.2, ambientColor: '#ffe9c2', ambientIntensity: 0.8 },
  // ambientIntensity raised from 0.4: a wall facing away from the sun gets
  // ambient-only light, and 0.4 rendered it near-pure-black with the toon
  // material's darkest gradient band - still dim/muted relative to the
  // other moods, but no longer losing all shape definition.
  somber: { sunColor: '#6b7280', sunIntensity: 0.7, ambientColor: '#4a5568', ambientIntensity: 0.6 },
  triumphant: { sunColor: '#ffcf6b', sunIntensity: 1.3, ambientColor: '#ffe3a8', ambientIntensity: 0.9 },
  default: { sunColor: '#fff2d6', sunIntensity: 1.0, ambientColor: '#d8d0c0', ambientIntensity: 0.6 },
};

// species/role -> builder name + default args. Extend as the prop library grows.
const CHARACTER_BUILDERS = {
  human: (c) => ({ builder: 'person', args: { role: c.role || 'default', age: c.age || 'adult' } }),
  animal: (c) => ({ builder: 'creature', args: { species: c.species || 'generic' } }),
};

function layoutActors(characters, placementHint) {
  const list = characters || [];
  if (placementHint === 'left_right_facing' && list.length >= 2) {
    return list.map((c, i) => ({
      character: c,
      x: i === 0 ? -140 : 140,
      flip: i !== 0,
    }));
  }
  if (list.length === 1) {
    return [{ character: list[0], x: PLACEMENT_X[placementHint] ?? 0, flip: false }];
  }
  // Multiple actors under one non-facing placement: fan them out around the hint.
  const base = PLACEMENT_X[placementHint] ?? 0;
  const spread = 90;
  return list.map((c, i) => ({
    character: c,
    x: base + (i - (list.length - 1) / 2) * spread,
    flip: false,
  }));
}

function composeScene(brief, storyPalette = []) {
  const setting = brief.setting || 'forest';
  const timeOfDay = brief.time_of_day || 'day';
  const composition = COMPOSITION_CAMERA[brief.composition] || COMPOSITION_CAMERA.medium;
  const lighting = MOOD_LIGHTING[brief.mood] || MOOD_LIGHTING.default;

  const laidOut = layoutActors(brief.characters, brief.placement_hint);
  const actors = laidOut.map(({ character, x, flip }) => {
    const build = (CHARACTER_BUILDERS[character.type] || CHARACTER_BUILDERS.human)(character);
    return {
      builder: build.builder,
      args: build.args,
      position: { x, y: 0, z: 0 },
      rotationY: flip ? Math.PI : 0,
      scale: 1,
    };
  });

  // Extra static props declared on the brief (e.g. the bowl, a hut) - optional.
  const props = (brief.props || []).map((p) => ({
    builder: p.builder,
    args: p.args || {},
    position: p.position || { x: 0, y: 0, z: 0 },
    rotationY: p.rotationY || 0,
    scale: p.scale || 1,
  }));

  // Auto-add a background hut for village_hut scenes that don't already declare
  // one - mainly benefits heuristically-inferred briefs, which have no way to
  // know a hut belongs in frame the way a hand-authored brief's `props` would.
  const hasHutProp = props.some((p) => p.builder === 'hut');
  if (setting === 'village_hut' && !hasHutProp) {
    props.push({
      builder: 'hut',
      args: {},
      position: { x: 0, y: 0, z: -260 },
      rotationY: 0,
      scale: 1.2,
    });
  }

  return {
    biome: setting,
    timeOfDay,
    actors: [...actors, ...props],
    camera: composition,
    lighting,
    palette: storyPalette.map((p) => p.hex),
  };
}

module.exports = { composeScene };
