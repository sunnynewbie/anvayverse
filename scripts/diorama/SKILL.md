---
name: katha-diorama-scene
description: Draw story characters and illustrate KATHA / ANVAY Story World scenes as paper-cut dioramas, in code only (SVG puppets staged in three.js, no image generation model). Use this skill whenever the user wants a character designed, added, fixed or restyled, a scene illustration rendered or re-rendered, a character sheet, set pieces or backgrounds, or consistent art for Panchatantra, Jataka, Hitopadesha or Vikram and Betaal stories, even if they only say "draw the characters", "make an image for this scene", "the jackal looks wrong" or "add a new animal".
---

# KATHA paper diorama scenes

Every picture is built from code, so a character looks the same in every scene and a
fix to one shape fixes every image that uses it. The code lives in `scripts/diorama/`
of the ANVAY (bhajan_scapper) repository.

## Files

| File | What it holds |
|---|---|
| `paper.js` | Drawing primitives, outline and paper rim, expressive eyes |
| `quadrupeds.js`, `elephant.js`, `birds.js`, `creatures.js`, `humans.js` | One rig per body plan |
| `cast.js` | The cast: one entry per character (the place to add or recolour) |
| `sets.js` | Backgrounds and props |
| `scenes.js` | Proof scenes: who stands where, in which light |
| `stories/<story>.json` | Real story scenes, one file per story, with the app's image name in `asset` |
| `render-sheets.js` | Contact sheets, plus one SVG and `puppet.json` per character |
| `render-scenes.js`, `diorama-page.js` | three.js staging, 1920×1080 output |

Generated files go to `scripts/diorama/out/` (ignored by git; re-render any time).

## Commands

Run from `scripts/diorama/`. Needs `three`, `esbuild`, `puppeteer`, `sharp`. In a git
worktree without its own `node_modules`, point `NODE_PATH` at the main checkout's.

```bash
node render-sheets.js                    # all sheets + exported puppets
node render-sheets.js --only jackal,king # large view with every mood and pose
node render-scenes.js                    # proof scenes from scenes.js
node render-scenes.js stories/blue-jackal.json  # a story: full webp/jpg, thumb, lqip.json
```

## Drawing rules

- Feet stand on `y = 0`, up is negative, the character faces right. Scenes mirror with `flip`.
- A **piece** is one sheet of paper: `mass` shapes share one outline, `detail` sits on top.
  Name pieces by body part and give moving ones a `pivot`, so they can be posed later.
- Only flat fills and strokes. No gradients or filters.
- Make a character recognisable by silhouette first (ears, tail, horns, headgear), colour second.
- A story variant is a recolour or one feature on an existing entry (`{ ...JACKAL, coat }`).
  Keeping the base shared is what keeps the cast consistent.

## Adding a character

1. Check `cast.js` first; many roles already exist under another name.
2. Add an entry using the closest rig. Add a new feature to the rig only if no
   combination of numbers, colours and existing features gets there.
3. Render with `--only <id>` and **look at the image**. Check silhouette, seams at neck
   and hips, whether each mood is visible (especially on dark coats), and each pose.
4. Re-render all sheets, since a rig change touches every character on that rig.

## Illustrating a scene

1. Read the scene text. Pick the single moment that shows what happens, not a line-up.
2. List the actors by `cast.js` id, each with `mood` and `pose` taken from the text.
3. Add a spec to `scenes.js`: `theme` (`forest`, `night`, `court`), `frame` (width seen
   at depth 0, about 860), and `items` with `x`, `z` (negative is farther), `y`, `scale`, `flip`.
4. Compose in depth: far hills near `z -600`, trees `-350`, actors `-100..100`, grass `+150`.
   Keep faces uncovered, leave the lower edge calm for captions, and turn the actors
   toward each other.
5. Render, look, adjust. A character id that does not exist is an error on purpose;
   silently dropping an actor produces a picture that contradicts the story.

Useful item options: `parts: ["ear", "head"]` shows only those pieces (a character in water or
behind a window), `silhouette: "#241636"` makes a distant shape, `rot` tilts, `flipY` + `squash`
make a reflection, `flat: true` lays a drawing on the ground, and `main: true` reports how much
of the frame the character fills (aim for a third or more).

For a violent moment, illustrate the instant before it (the howl that gives the jackal away, not
the attack that follows).

## Poses and moods

Moods: `neutral happy scared angry sly sad`. Mammals pose `stand sit bow walk run howl`; birds
`stand fly`; people and divine beings `stand namaste speak bow cheer kneel run`; mammals also
`bray` (standing, head up), `offer plead` (sitting with one or both paws raised) and `lie limp` (on the ground, awake or
playing dead); the elephant
`stand bow trumpet`. Reptiles, fish and insects have moods only.

## Current limits

- People have a running pose but no walking pose, and no lying pose; a sleeper is a standing
  puppet turned with `rot`, which looks stiff. Only mammals can lie down.
- Shared props are placed by hand (the geese's stick lines up with their beaks by trial).
- Sets cover forest, banyan, river, lake, cave, well, dry lake bed, village huts, dyer's
  courtyard, cremation ground, palace court, a home interior, a temple building site and a
  crop field. Check the exports of `sets.js` before drawing a new one; roads still need drawing.
- Story renders go to `out/scenes/`. Put them in the app only after the images are approved:
  `python scripts/diorama/install.py scripts/diorama/stories/<story>.json` (from the repo root).
  It keeps file names and refreshes each manifest record's blur placeholder by file path.
- All 39 Panchatantra and 82 Jataka scenes have a story file (Jataka: `jataka-*.json`).
  Hitopadesha is done too (`hitopadesha-*.json`, 48 scenes).
