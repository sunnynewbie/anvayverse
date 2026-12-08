'use strict';
/*
 * The full cast of the four story worlds. One entry = one puppet.
 * { id, name, group, build(opts) -> pieces, worlds, note }
 */
const { quadruped } = require('./quadrupeds');
const { elephant } = require('./elephant');
const { bird } = require('./birds');
const creatures = require('./creatures');
const { human, SKIN } = require('./humans');
const { piece, tube, oval } = require('./paper');

const CAST = [];
const add = (group, kind) => (id, name, spec, note = '', defaults = {}) =>
  CAST.push({ id, name, group, note, spec, build: (o = {}) => kind(spec, { ...defaults, ...Object.fromEntries(Object.entries(o).filter(([, v]) => v !== undefined)) }) });

// ---- mammals ----------------------------------------------------------------
const mammal = add('mammals', quadruped);

const LION = { len: 108, girth: 60, leg: 54, legW: 20, neck: 30, head: 28, muzzle: 20, muzzleW: 28, ears: 'round', tail: 'tuft', coat: '#D9A04A', belly: '#F6E3B8', accent: '#8C4A1E', maneColor: '#9A4F20', features: ['mane', 'whiskers'] };
const TIGER = { len: 112, girth: 58, leg: 52, legW: 20, neck: 30, head: 27, muzzle: 18, muzzleW: 27, ears: 'round', tail: 'long', coat: '#E07B27', belly: '#FBEBD0', features: ['stripes', 'whiskers'] };
const JACKAL = { len: 86, girth: 42, leg: 54, legW: 12, neck: 32, head: 20, muzzle: 27, muzzleW: 15, ears: 'pointed', tail: 'brush', coat: '#B8854A', belly: '#EFDCB4', accent: '#4A2F1C' };
const DOG = { len: 86, girth: 46, leg: 48, legW: 13, neck: 30, head: 22, muzzle: 20, muzzleW: 19, ears: 'leaf', tail: 'curly-bush', coat: '#C99356', belly: '#F4E2C2' };
const CAT = { len: 66, girth: 36, leg: 32, legW: 10, neck: 22, neckAngle: 55, head: 21, muzzle: 6, muzzleW: 17, drop: 5, ears: 'pointed', tail: 'curl', coat: '#8C8478', belly: '#EDE6DA', iris: '#3D6B2E', nose: '#B4544A', features: ['whiskers', 'stripes'] };
const MOUSE = { len: 46, girth: 34, leg: 16, legW: 8, neck: 12, neckAngle: 30, head: 18, muzzle: 15, muzzleW: 10, drop: 6, ears: 'round', tail: 'long', coat: '#9A8E86', belly: '#E9E0D6', inner: '#E7A8A0', nose: '#C4706A', features: ['whiskers'] };
const DEER = { len: 80, girth: 40, leg: 66, legW: 11, neck: 44, neckAngle: 60, head: 18, muzzle: 21, muzzleW: 13, ears: 'leaf', tail: 'scut', foot: 'hoof', coat: '#B87A42', belly: '#F2DFBC' };
const HORSE = { len: 104, girth: 54, leg: 70, legW: 16, neck: 50, neckAngle: 58, head: 21, muzzle: 30, muzzleW: 20, drop: 16, ears: 'pointed', tail: 'flow', foot: 'hoof', coat: '#8A5230', belly: '#B98A60', maneColor: '#3A2417', features: ['horsemane'] };
const DONKEY = { len: 88, girth: 50, leg: 52, legW: 14, neck: 32, neckAngle: 48, head: 22, muzzle: 28, muzzleW: 22, drop: 14, ears: 'long', tail: 'tuft', foot: 'hoof', coat: '#8F8A86', belly: '#E6E0D4', accent: '#3F3A38', sag: 0.08 };
const BULL = { len: 114, girth: 70, leg: 48, legW: 20, neck: 26, neckAngle: 30, head: 25, muzzle: 22, muzzleW: 30, drop: 12, ears: 'leaf', tail: 'tuft', foot: 'hoof', coat: '#EADCC2', belly: '#F7EEDD', accent: '#6B4A32', nose: '#5A463A', features: ['horns', 'hump'] };
const MONKEY = { len: 56, girth: 40, leg: 38, legW: 12, neck: 20, neckAngle: 68, head: 23, muzzle: 8, muzzleW: 22, drop: 9, ears: 'round', tail: 'curl', coat: '#9A6A44', belly: '#E8C79C', face: '#EDC4A0', inner: '#E0A58A', features: ['faceMask'] };

mammal('lion', 'Lion', LION, 'Bhasuraka, Pingalaka');
mammal('lion-king', 'Lion king with a crown', { ...LION, features: ['mane', 'whiskers', 'crown'] }, 'Pingalaka');
mammal('tiger', 'Tiger', TIGER);
mammal('tiger-old-bangle', 'Old tiger with gold bangle', { ...TIGER, coat: '#C98A52', sag: 0.06, features: ['stripes', 'whiskers', 'bangle'] }, 'Hitopadesha');
mammal('tiger-old', 'Old tiger', { ...TIGER, coat: '#C98A52', sag: 0.06 }, 'Hitopadesha');
mammal('leopard', 'Leopard', { ...TIGER, len: 100, girth: 50, head: 24, muzzleW: 23, coat: '#E3AE4C', features: ['rosettes', 'whiskers'] });
mammal('jackal', 'Jackal', JACKAL, 'Gomukha');
mammal('jackal-hungry', 'Hungry jackal', { ...JACKAL, girth: 33, legW: 10, features: ['ribs'] }, 'Gomukha');
mammal('jackal-blue', 'Blue jackal', { ...JACKAL, coat: '#2F5FB0', belly: '#7FA8E0', accent: '#16305E' }, 'Chandaraka');
mammal('jackal-blue-king', 'Blue jackal as king', { ...JACKAL, coat: '#2F5FB0', belly: '#7FA8E0', accent: '#16305E', features: ['crown', 'garland'] }, 'King Kakudruma');
mammal('dog', 'Dog', DOG);
mammal('dog-watch', 'Watchdog', { ...DOG, girth: 52, coat: '#7A5236', belly: '#D9BC93', ears: 'pointed', collar: '#B4232C' });
mammal('cat', 'Cat', CAT);
mammal('cat-sleek', 'Sleek well-fed cat', { ...CAT, girth: 47, head: 23 }, 'Hitopadesha');
mammal('cat-thin', 'Thin hungry cat', { ...CAT, girth: 25, legW: 8, head: 19, features: ['whiskers', 'ribs'] }, 'Hitopadesha');
mammal('mouse', 'Mouse', MOUSE, 'Hiranyaka');
mammal('hare', 'Hare', { len: 52, girth: 40, leg: 26, legW: 11, neck: 18, neckAngle: 62, head: 19, muzzle: 8, muzzleW: 15, drop: 6, ears: 'long', tail: 'puff', coat: '#C7AE8C', belly: '#F6ECDC', inner: '#E8A89A', nose: '#B4544A', features: ['whiskers'] });
mammal('mongoose', 'Mongoose', { len: 84, girth: 28, leg: 18, legW: 9, neck: 22, neckAngle: 50, head: 16, muzzle: 18, muzzleW: 10, ears: 'round', tail: 'brush', coat: '#9B7B52', belly: '#D9C29A', accent: '#4F3A22', iris: '#6B1F12' }, 'Devasarman’s pet');
mammal('mongoose-stained', 'Mongoose after the fight', { len: 84, girth: 28, leg: 18, legW: 9, neck: 22, neckAngle: 50, head: 16, muzzle: 18, muzzleW: 10, ears: 'round', tail: 'brush', coat: '#9B7B52', belly: '#D9C29A', accent: '#4F3A22', iris: '#6B1F12', features: ['stained'] }, 'Devasarman’s pet');
mammal('otter', 'Otter', { len: 90, girth: 34, leg: 18, legW: 12, neck: 22, neckAngle: 45, head: 19, muzzle: 8, muzzleW: 19, ears: 'round', tail: 'long', coat: '#6E4A30', belly: '#D9BE98', features: ['whiskers'] });
mammal('monkey', 'Monkey', MONKEY, 'Raktamukha');
mammal('monkey-king', 'Monkey king', { ...MONKEY, girth: 50, head: 26, coat: '#B97B34', face: '#E5A88A', features: ['faceMask', 'garland', 'tilak'] }, 'Jataka');
mammal('monkey-king-bridge', 'Monkey king as a bridge', { ...MONKEY, len: 80, girth: 44, leg: 70, neckAngle: 20, head: 26, coat: '#B97B34', face: '#E5A88A', features: ['faceMask', 'garland', 'tilak'] }, 'Jataka', { pose: 'stretch' });
mammal('monkey-devadatta', 'Devadatta, the jealous monkey', { ...MONKEY, coat: '#5E504C', belly: '#B9A494', face: '#C99A8A' }, 'Jataka');
mammal('bear', 'Bear', { len: 100, girth: 74, leg: 38, legW: 25, neck: 24, neckAngle: 38, head: 28, muzzle: 18, muzzleW: 23, ears: 'round', tail: 'scut', coat: '#4E3A30', belly: '#8A6A54', features: ['shaggy'] });
mammal('boar', 'Boar', { len: 90, girth: 62, leg: 28, legW: 15, neck: 16, neckAngle: 12, head: 25, muzzle: 28, muzzleW: 20, drop: 14, ears: 'pointed', tail: 'long', foot: 'hoof', coat: '#5E4A40', belly: '#8A7264', nose: '#C08A80', features: ['shaggy', 'tusks'] });
mammal('buffalo', 'Buffalo', { ...BULL, coat: '#4A4448', belly: '#6A6266', accent: '#241F22', hornColor: '#B9AE98', features: ['buffaloHorns'] });
mammal('buffalo-fierce', 'Bad-tempered buffalo', { ...BULL, coat: '#2A2024', belly: '#4A3A3E', accent: '#120E10', hornColor: '#D9CBA8', iris: '#B4231C', features: ['buffaloHorns'] }, 'Jataka (Mahisa)', { mood: 'angry' });
mammal('bull', 'Bull', BULL, 'Sanjivaka');
mammal('bull-sanjivaka', 'Sanjivaka the bull', { ...BULL, features: ['horns', 'hump', 'garland'] }, 'Hitopadesha');
mammal('horse', 'Horse', HORSE);
mammal('horse-cloud', 'White cloud horse', { ...HORSE, coat: '#F4F1EA', belly: '#FFFFFF', maneColor: '#A9C4E4', accent: '#A9C4E4', hoof: '#6E7E9A', features: ['horsemane', 'saddle'] }, 'Jataka (Valahassa)');
mammal('horse-dun', 'Dun horse', { ...HORSE, coat: '#C99A5A', belly: '#F0D8A8', maneColor: '#5A3418' });
mammal('horse-black', 'Black horse', { ...HORSE, coat: '#3A3038', belly: '#5E525A', maneColor: '#16121A', hoof: '#6E625A' });
mammal('horse-grey', 'Grey horse', { ...HORSE, coat: '#A8A8B0', belly: '#DADADE', maneColor: '#5A5A66' });
mammal('donkey', 'Donkey', DONKEY, 'Uddhata');
mammal('donkey-lionskin', 'Donkey in lion skin', { ...DONKEY, coat: '#D9A04A', belly: '#F6E3B8', maneColor: '#9A4F20', accent: '#8C4A1E', features: ['mane'] }, 'long ears give it away');
mammal('goat', 'Goat', { len: 72, girth: 46, leg: 40, legW: 11, neck: 28, neckAngle: 52, head: 19, muzzle: 19, muzzleW: 14, ears: 'leaf', tail: 'scut', foot: 'hoof', coat: '#E8DFD2', belly: '#FBF6EC', hornColor: '#8A6A48', features: ['horns', 'goatee'] });
mammal('deer-doe', 'Doe', DEER);
mammal('deer-doe-expecting', 'Doe expecting a fawn', { ...DEER, girth: 56, sag: 0.1 }, 'Jataka (Banyan Deer)');
mammal('deer-stag', 'Stag', { ...DEER, features: ['antlers', 'spots'] });
mammal('deer-golden', 'Golden banyan deer', { ...DEER, coat: '#E8A81E', belly: '#FFE7A6', hornColor: '#FFF0C0', features: ['antlers', 'spots'] }, 'Jataka');
mammal('antelope', 'Antelope', { ...DEER, leg: 70, coat: '#6A4A32', belly: '#F4EBDA', hornColor: '#4A3A2C', features: ['horns'] });

add('mammals', elephant)('elephant', 'Elephant', {});
add('mammals', elephant)('elephant-royal', 'Royal elephant', { royal: true, coat: '#9A949E' }, 'court processions');

// ---- birds ------------------------------------------------------------------
const aviary = add('birds', bird);
const GOOSE = { rx: 46, ry: 28, tilt: -6, leg: 18, neck: 38, neckAngle: 72, neckW: 16, head: 15, beak: 'flat', beakLen: 20, tail: 'short', coat: '#F4F0E6', wing: '#DCD5C4', beakColor: '#E8852A', curve: -8 };
aviary('crow', 'Crow', { coat: '#2E2C36', wing: '#1F1D27', belly: '#4A4756', beakColor: '#4A4448', legColor: '#3A3438', beakLen: 20 });
aviary('pigeon', 'Pigeon', { coat: '#8E96A8', wing: '#6E7688', neckColor: '#6E8A80', beakLen: 11, beakColor: '#4A4448', legColor: '#C4544A', collar: '#4E8A6E', neck: 10 });
aviary('pigeon-king', 'Pigeon king', { coat: '#C4C9D6', wing: '#8E96A8', beakLen: 11, beakColor: '#4A4448', legColor: '#C4544A', collar: '#E8B438', neck: 12, features: ['crest'], crestColor: '#6E7688' }, 'Chitragriva');
aviary('goose', 'Goose', GOOSE, 'Sankata, Vikata');
aviary('swan-king', 'Swan king', { ...GOOSE, neck: 50, collar: '#E8B438', features: ['crest'], crestColor: '#E8B438', curve: -14 }, 'Hiranyagarbha');
aviary('mallard-golden', 'Golden mallard', { ...GOOSE, neck: 22, coat: '#EBB326', wing: '#C98A14', belly: '#FFE48A', headColor: '#F6C93E', beakColor: '#D9601E' }, 'Jataka');
aviary('crane', 'Crane', { rx: 36, ry: 21, tilt: -20, leg: 66, neck: 44, neckW: 12, head: 12, beak: 'long', beakLen: 36, tail: 'short', coat: '#EEEDEA', wing: '#A8AEB8', legColor: '#7A6A5A', curve: -12, features: ['redcap'] });
aviary('heron', 'Heron', { rx: 36, ry: 21, tilt: -24, leg: 58, neck: 40, neckW: 11, head: 12, beak: 'long', beakLen: 34, tail: 'short', coat: '#8FA4B8', wing: '#5E7288', belly: '#E4EAF0', legColor: '#B99A4A', curve: -16, features: ['crest'], crestColor: '#2E3A48' });
aviary('chakravaka', 'Chakravaka minister', { ...GOOSE, neck: 24, coat: '#D9702A', wing: '#8A4A1E', belly: '#F2A55A', headColor: '#F4E2B8', beakColor: '#3A3438', legColor: '#4A4448', collar: '#2E2420', tail: 'wedge' }, 'Sarvajna');
aviary('sarus', 'Sarus crane general', { rx: 40, ry: 24, tilt: -20, leg: 74, neck: 54, neckW: 13, head: 13, beak: 'long', beakLen: 32, tail: 'short', coat: '#AEB6C2', wing: '#7E8896', headColor: '#C4382E', legColor: '#C4605A', curve: -12 }, 'Hitopadesha');
aviary('peacock', 'Peacock', { rx: 34, ry: 24, tilt: -22, leg: 38, neck: 36, neckW: 13, head: 13, beak: 'cone', beakLen: 13, tail: 'train', tailLen: 104, coat: '#1B5FA8', wing: '#8A6A3A', belly: '#2E7FC0', mask: '#F4EEDC', beakColor: '#C9A26A', legColor: '#8A7260', features: ['crest'], crestColor: '#1B5FA8' }, 'Chitravarna');
aviary('parrot', 'Parrot', { rx: 30, ry: 22, tilt: -34, leg: 14, neck: 6, head: 17, beak: 'hook', beakLen: 17, tail: 'long', tailLen: 62, coat: '#3F9B3A', wing: '#2A7A30', belly: '#9ACB4A', beakColor: '#D9382A', legColor: '#C98A7A', collar: '#B4232C' }, 'Vikram & Betaal');
aviary('myna', 'Myna', { rx: 30, ry: 21, leg: 22, neck: 6, head: 15, beakLen: 14, coat: '#6A4636', headColor: '#221C1E', wing: '#4A3028', mask: '#F2C12E', beakColor: '#F2B01E', legColor: '#E8A82A' }, 'Vikram & Betaal');
aviary('vulture', 'Vulture', { rx: 42, ry: 32, tilt: -30, leg: 22, neck: 28, neckAngle: 40, neckW: 12, neckColor: '#D9A08A', head: 14, headColor: '#D9A08A', beak: 'hook', beakLen: 20, coat: '#5A4838', wing: '#3F3228', beakColor: '#B9A06A', legColor: '#9A8A6A' });
aviary('vulture-minister', 'Vulture minister', { rx: 42, ry: 32, tilt: -30, leg: 24, neck: 30, neckAngle: 40, neckW: 12, neckColor: '#D9A08A', head: 14, headColor: '#D9A08A', beak: 'hook', beakLen: 20, coat: '#5A4838', wing: '#3F3228', beakColor: '#B9A06A', legColor: '#9A8A6A', collar: '#E8B438' }, 'Duradarshin');
aviary('vulture-blind', 'Old blind vulture', { rx: 42, ry: 32, tilt: -30, leg: 22, neck: 28, neckAngle: 40, neckW: 12, neckColor: '#CFA89A', head: 14, headColor: '#CFA89A', beak: 'hook', beakLen: 20, coat: '#6E6258', wing: '#52483F', beakColor: '#B9A06A', legColor: '#9A8A6A', collar: '#E4DED2' }, 'Jaradgava', { mood: 'closed' });
aviary('hawk', 'Hawk', { rx: 34, ry: 24, tilt: -38, leg: 24, neck: 8, head: 16, beak: 'hook', beakLen: 16, coat: '#8A5A32', wing: '#5E3A20', belly: '#EFDCB4', beakColor: '#4A3A30', legColor: '#E8B02A', features: ['bars'] });
aviary('woodpecker', 'Woodpecker', { rx: 28, ry: 20, tilt: -48, leg: 14, neck: 8, head: 15, beak: 'chisel', beakLen: 28, tail: 'wedge', coat: '#2E2A2E', wing: '#4A444A', belly: '#F4EEDC', mask: '#F4EEDC', beakColor: '#6A5A50', features: ['redcap'] });
aviary('quail', 'Quail', { rx: 30, ry: 24, tilt: -4, leg: 12, neck: 4, head: 14, beakLen: 10, tail: 'short', tailLen: 24, coat: '#9A7448', beakColor: '#5A4A3C', features: ['speckle', 'crest'], crestColor: '#3A2A1C' });
aviary('quail-king', 'Quail king', { rx: 30, ry: 24, tilt: -4, leg: 12, neck: 4, head: 14, beakLen: 10, tail: 'short', tailLen: 24, coat: '#B4864A', collar: '#E8B438', beakColor: '#5A4A3C', features: ['speckle', 'crest'], crestColor: '#E8B438' }, 'Jataka (Sammodamana)');
aviary('partridge', 'Partridge', { rx: 34, ry: 27, tilt: -8, leg: 16, neck: 8, head: 15, beakLen: 11, tail: 'short', coat: '#A8825E', headColor: '#C4703A', belly: '#E4D4B4', beakColor: '#B4402C', legColor: '#C4543A', features: ['bars', 'speckle'] });

// ---- reptiles, water, insects -----------------------------------------------
const wild = 'reptiles-water-insects';
add(wild, creatures.snake)('snake', 'Snake', {});
add(wild, creatures.snake)('snake-old', 'Old weak serpent', { coat: '#8A8A62', belly: '#E4DCB4' }, 'Mandavisha');
add(wild, creatures.snake)('snake-strong', 'Serpent grown strong', { coat: '#46702A', belly: '#E8CC6A' }, 'Mandavisha');
add(wild, creatures.snake)('cobra', 'Cobra', { coat: '#5A4A34', belly: '#E8D49A', hood: true });
add(wild, creatures.snake)('serpent-black', 'Black serpent', { coat: '#2E2A34', belly: '#8A8494', hood: true, gem: true });
add(wild, creatures.snake)('serpent-slain', 'Slain serpent', { coat: '#2E2A34', belly: '#8A8494', limp: true }, 'Loyal Mongoose', { mood: 'closed' });
add(wild, creatures.crocodile)('crocodile', 'Crocodile', {}, 'Karalamukha');
add(wild, creatures.tortoise)('tortoise', 'Turtle / tortoise', {}, 'Kambugriva');
add(wild, creatures.frog)('frog', 'Frog', {});
add(wild, creatures.frog)('frog-king', 'Frog king', { coat: '#5E8A2E', crown: true });
add(wild, creatures.crab)('crab', 'Crab', {});
add(wild, creatures.fish)('fish-planner', 'Fish: the planner', { coat: '#3E86B0' }, 'Anagatavidhata');
add(wild, creatures.fish)('fish-quick', 'Fish: the quick one', { coat: '#D9822E', belly: '#FBE3B8' }, 'Pratyutpannamati');
add(wild, creatures.fish)('fish-fatalist', 'Fish: the fatalist', { coat: '#7A7A8A', belly: '#D4D4DC' });
add(wild, creatures.bee)('bee', 'Bee', {});
add(wild, creatures.ant)('ant', 'Ant', {});

// ---- humans -----------------------------------------------------------------
const people = add('people', human);
const W = '#F7EFDF';
// court
people('king', 'King', { dress: 'jama', top: '#8E2A36', bottom: '#8E2A36', drape: '#E8B438', head: 'crown', beard: 'moustache', jewels: true, item: 'sword' });
people('vikramaditya', 'King Vikramaditya', { dress: 'dhoti', skin: SKIN.warm, top: '#2E3A7A', bottom: '#E8B438', drape: '#B4232C', head: 'crown', beard: 'moustache', jewels: true, item: 'sword', features: ['tilak'] });
people('queen', 'Queen', { dress: 'sari', skin: SKIN.fair, top: '#6A2A6E', bottom: '#8E3A8A', drape: '#C4559A', hair: 'bun', head: 'crown', jewels: true, features: ['bindi', 'married', 'veil'] });
people('prince', 'Prince', { dress: 'jama', top: '#1F6B63', bottom: '#1F6B63', drape: '#E8B438', head: 'turban', headColor: '#E8B438', jewels: true, item: 'bow' }, 'Vajramukuta, Jimutavahana');
people('princess', 'Princess', { dress: 'sari', skin: SKIN.fair, top: '#C4356A', bottom: '#E86A8A', drape: '#F2A51A', hair: 'long', head: 'flowers', jewels: true, item: 'lotus', features: ['bindi'] }, 'Padmavati');
people('minister', 'Minister', { build: 'old', dress: 'jama', top: '#3E5A4A', bottom: '#3E5A4A', drape: '#E4D4B4', head: 'turban', headColor: '#6A2A6E', beard: 'long', beardColor: '#CFC8BC', hairColor: '#8A827A', jewels: true, item: 'scroll' });
people('soldier', 'Soldier / guard', { dress: 'jama', top: '#6A4A38', bottom: '#8E2A36', head: 'helmet', beard: 'moustache', item: 'spear' }, 'Viravara, Shudraka');
people('caravan-master', 'Caravan master (Bodhisatta)', { dress: 'jama', top: '#E8852A', bottom: '#E8852A', drape: '#F7EFDF', head: 'turban', headColor: '#F7EFDF', beard: 'short', item: 'staff', features: ['halo', 'tilak'] }, 'Jataka (Sandy Road)');
people('appraiser', 'Royal appraiser (Bodhisatta)', { dress: 'jama', top: '#F4ECD8', bottom: '#F4ECD8', drape: '#E8852A', head: 'turban', headColor: '#E8852A', beard: 'short', features: ['halo', 'tilak'] }, 'Jataka (Tandulanali)');
people('appraiser-fool', 'Foolish new appraiser', { skin: SKIN.deep, bottom: '#C9B48A', drape: '#8E2A36', head: 'turban', headColor: '#D9382A', beard: 'moustache', jewels: true, trim: '#8A5A32' }, 'Jataka (Tandulanali)', { mood: 'sly' });
people('horse-dealer', 'Horse dealer from the north', { dress: 'jama', top: '#2E5A8A', bottom: '#2E5A8A', drape: '#C4552A', head: 'turban', headColor: '#D9A22E', beard: 'long', item: 'stick' }, 'Jataka (Tandulanali)');
people('castaway-leader', 'Merchant leader', { dress: 'dhoti', bottom: '#E4D4B4', drape: '#2D5E3E', head: 'turban', headColor: '#C4552A', beard: 'short' }, 'Jataka (Valahassa)');
people('castaway-blue', 'Shipwrecked merchant', { skin: SKIN.deep, bottom: '#C9B48A', drape: '#2E6A8A', head: 'wrap', headColor: '#3E7AA0', beard: 'moustache' }, 'Jataka (Valahassa)');
people('castaway-plum', 'Shipwrecked merchant', { bottom: '#E8DCC0', drape: '#7A3A6E', head: 'wrap', headColor: '#8A4A7E' }, 'Jataka (Valahassa)');
people('traveller', 'Traveller', { top: '#2E6A7A', bottom: '#E4D4B4', drape: '#C4552A', head: 'turban', headColor: '#E8B438', beard: 'moustache', item: 'staff', trim: '#8A5A32' }, 'Hitopadesha');
people('brahmin-old', 'Old beggar brahmin', { build: 'old', bottom: '#B9AE98', drape: '#8A7A5A', trim: '#8A7A5A', hair: 'bun', hairColor: '#D4CEC6', beard: 'long', beardColor: '#E4DED2', item: 'staff', features: ['sacredThread', 'wrinkles', 'noflower'] }, 'Sakka in disguise', { mood: 'sad' });
people('archer', 'Archer', { dress: 'jama', top: '#6A4A38', bottom: '#8E2A36', head: 'helmet', beard: 'moustache', item: 'bow' }, 'Jataka (Great Monkey King)');
people('warrior', 'Warrior', { dress: 'dhoti', top: '#4A4A58', bottom: '#B4232C', head: 'turban', headColor: '#B4232C', beard: 'short', item: 'sword' });
people('servant', 'Servant', { bottom: '#C9B48A', head: 'wrap', headColor: '#8A7A5A', item: 'pot', trim: '#8A5A32' });
// town and village
people('brahmin', 'Brahmin', { bottom: W, drape: '#F2A51A', hair: 'bun', item: 'staff', features: ['sacredThread', 'tilak', 'noflower'] }, 'Devasarman');
people('brahmin-poor', 'Poor Brahmin', { bottom: W, drape: '#F2A51A', hair: 'bun', features: ['sacredThread', 'tilak', 'noflower'] }, 'Svabhavakripana');
people('merchant', 'Merchant', { dress: 'jama', top: '#2D5E3E', bottom: '#2D5E3E', drape: '#E8B438', head: 'turban', headColor: '#C4552A', beard: 'moustache', item: 'sack', build: 'adult' });
people('hawker', 'Hawker', { top: '#C4792E', bottom: '#E4D4B4', head: 'turban', headColor: '#2E5AA0', beard: 'short', item: 'sack' }, 'Seriva');
people('seriva', 'Seriva the honest hawker', { top: '#F2A51A', bottom: W, drape: '#2D8A66', head: 'turban', headColor: W, beard: 'short', item: 'sack', features: ['halo', 'tilak'] }, 'Jataka (Golden Bowl)', { mood: 'happy' });
people('farmer', 'Farmer', { skin: SKIN.deep, bottom: '#E4D4B4', head: 'wrap', headColor: '#4E7A3A', beard: 'moustache', item: 'stick', trim: '#4E7A3A' });
people('washerman', 'Washerman', { top: '#E4EAF0', bottom: '#8FA4B8', head: 'wrap', headColor: '#E4EAF0', beard: 'moustache', item: 'cloth', trim: '#3D6FB4' });
people('potter', 'Potter', { skin: SKIN.deep, bottom: '#B4653A', head: 'wrap', headColor: '#E4D4B4', item: 'pot', features: ['apron'] });
people('weaver', 'Weaver', { top: '#8E5A9A', bottom: W, head: 'turban', headColor: '#E8852A', item: 'cloth', trim: '#8E5A9A' });
people('carpenter', 'Carpenter', { top: '#8A6A45', bottom: '#C9B48A', head: 'wrap', headColor: '#B4232C', beard: 'short', item: 'axe' });
people('potter-scarred', 'Potter with the scar', { skin: SKIN.deep, bottom: '#B4653A', drape: '#C9B48A', beard: 'moustache', trim: '#8A5A32', features: ['scar'] }, 'Hitopadesha');
people('potter-honoured', 'Potter dressed as a captain', { skin: SKIN.deep, dress: 'jama', top: '#6A2A6E', bottom: '#6A2A6E', drape: '#E8B438', beard: 'moustache', jewels: true, features: ['scar'] }, 'Hitopadesha');
people('hunter', 'Hunter / fowler', { skin: SKIN.deep, dress: 'skirt-short', bottom: '#6A7A3A', hair: 'matted', head: 'wrap', headColor: '#8A3A24', beard: 'short', item: 'net' });
people('fisherman', 'Fisherman', { skin: SKIN.deep, dress: 'skirt-short', bottom: '#3D6FB4', head: 'wrap', headColor: '#E4D4B4', beard: 'moustache', item: 'net' });
people('cowherd', 'Cowherd', { bottom: '#E8B438', drape: '#2E5AA0', head: 'turban', headColor: '#B4232C', item: 'flute' });
people('gardener', 'Gardener', { top: '#6C9B4A', bottom: W, head: 'wrap', headColor: '#F2A51A', item: 'herbs' });
people('physician', 'Physician', { build: 'old', top: W, bottom: W, drape: '#2D5E3E', head: 'turban', headColor: W, beard: 'long', beardColor: '#CFC8BC', hairColor: '#8A827A', item: 'herbs', features: ['tilak'] });
people('thief', 'Thief / rogue', { top: '#2E2A3A', bottom: '#4A3A4A', head: 'wrap', headColor: '#221C2A', beard: 'moustache', item: 'sack', trim: '#6A5A6A' }, '', { mood: 'sly' });
people('rogue-second', 'Second rogue', { skin: SKIN.deep, top: '#7A3A2A', bottom: '#C9B48A', head: 'turban', headColor: '#2E5A4A', beard: 'short', trim: '#8A5A32' }, 'Hitopadesha', { mood: 'sly' });
people('rogue-third', 'Third rogue', { bottom: '#3E5A7A', drape: '#B4782E', head: 'wrap', headColor: '#6A2A4A', hair: 'long', beard: 'moustache', trim: '#8A5A32' }, 'Hitopadesha', { mood: 'sly' });
people('scholar', 'Young scholar', { bottom: '#E8852A', drape: W, hair: 'bun', item: 'scroll', features: ['sacredThread', 'tilak', 'noflower'] });
people('scholar-second', 'Second scholar', { top: '#2E6A8A', bottom: '#8E2A36', drape: '#E8B438', head: 'turban', headColor: '#2D5E3E', item: 'scroll', features: ['tilak'] }, 'The Lion-Makers');
people('scholar-third', 'Third scholar', { skin: SKIN.fair, bottom: '#6A2A6E', drape: '#F2A51A', hair: 'long', beard: 'short', features: ['sacredThread', 'tilak'] }, 'The Lion-Makers');
people('subuddhi', 'Subuddhi, the sensible friend', { skin: SKIN.deep, top: '#C9B48A', bottom: '#4E7A3A', head: 'wrap', headColor: '#B4532E', trim: '#8A5A32' }, 'The Lion-Makers');
// renunciants
people('ascetic', 'Ascetic', { dress: 'dhoti', bottom: '#D9701E', drape: '#D9701E', hair: 'matted', head: 'jata', beard: 'long', item: 'mala', features: ['tilak'] });
people('hermit', 'Hermit', { build: 'old', bottom: '#8A5A32', drape: '#A8743E', hair: 'bun', beard: 'long', beardColor: '#DDD6CA', hairColor: '#BDB4A8', item: 'bowl', features: ['wrinkles', 'noflower'] });
people('sage', 'Sage', { bottom: '#E8A82A', drape: '#D9701E', hair: 'matted', head: 'jata', beard: 'long', beardColor: '#F2EEE6', hairColor: '#CFC8BC', item: 'staff', features: ['sacredThread', 'tilak', 'wrinkles'] });
people('sorcerer', 'Yogi / sorcerer', { skin: SKIN.deep, dress: 'dhoti', bottom: '#221C2A', drape: '#4A1F5A', hair: 'wild', beard: 'long', item: 'trident', features: ['skulls', 'tilak'] }, 'Vikram & Betaal', { mood: 'sly' });
people('bodhisatta', 'Bodhisatta', { bottom: '#E8852A', drape: '#F2A51A', hair: 'bun', jewels: false, features: ['halo', 'noflower'] }, 'Jataka', { pose: 'namaste' });
// family
people('wife', 'Wife / mother', { dress: 'sari', top: '#B4232C', bottom: '#D9532E', drape: '#E8852A', hair: 'bun', features: ['bindi', 'married', 'veil'] });
people('karala', 'Karala, the clever townswoman', { dress: 'sari', top: '#2E7A5A', bottom: '#2E7A5A', drape: '#F2A51A', hair: 'bun', features: ['bindi', 'married'] }, 'Hitopadesha');
people('maiden', 'Maiden / daughter', { dress: 'sari', skin: SKIN.fair, top: '#2E6A8A', bottom: '#3E96A8', drape: '#9AD0C4', hair: 'long', head: 'flowers', features: ['bindi'] });
people('grandmother', 'Grandmother', { build: 'old', dress: 'sari', top: '#6A5A7A', bottom: '#8A7A9A', drape: '#B4A8C0', hair: 'bun', hairColor: '#D4CEC6', item: 'stick', features: ['wrinkles', 'veil', 'noflower'] });
people('widow', 'Widow', { dress: 'sari', top: '#E4DED2', bottom: '#F2EDE2', drape: '#F7F3EA', trim: '#B9B0A0', hair: 'bun', features: ['veil', 'noflower'] }, '', { mood: 'sad' });
people('girl', 'Girl', { build: 'child', dress: 'sari', top: '#E8B438', bottom: '#D6618A', drape: '#E8B438', hair: 'long', head: 'flowers', features: ['bindi'] }, '', { mood: 'happy' });
people('boy', 'Boy', { build: 'child', bottom: '#2E8A6A', head: 'none', hair: 'short', drape: '#F2A51A' }, '', { mood: 'happy' });

// ---- divine and supernatural -------------------------------------------------
const other = add('divine-supernatural', human);
other('betaal', 'Betaal (vetala)', { skin: '#9FC4BC', dress: 'smoke', hair: 'wild', hairColor: '#E8F0EC', features: ['glowEyes', 'fangs', 'bones'] }, 'Vikram & Betaal', { mood: 'sly' });
CAST.push({
  id: 'betaal-hanging', name: 'Betaal hanging', group: 'divine-supernatural', note: 'from the siras tree',
  build: (o = {}) => {
    const body = human({ skin: '#9FC4BC', dress: 'smoke', hair: 'wild', hairColor: '#E8F0EC', features: ['glowEyes', 'fangs', 'bones'] }, { mood: 'sly', ...o });
    for (const p of body) p.transform = 'rotate(180 0 -100)';
    return [piece('branch', [tube([[-96, -206], [-30, -196], [40, -202], [100, -190]], [22, 18, 15, 7], '#6B4426'), tube([[40, -202], [62, -226], [84, -232]], [9, 6, 3], '#6B4426')],
      [[-80, -222], [70, -232], [90, -184], [-60, -184]].map(([x, y]) => oval(x, y, 16, 9, '#3F6B3A', -24))), ...body];
  },
});
other('rakshasa', 'Demon / rakshasa', { build: 'big', skin: '#4E7A5A', dress: 'skirt-short', bottom: '#8A2A24', hair: 'wild', hairColor: '#B4402C', jewels: true, item: 'stick', features: ['horns', 'fangs', 'glowEyes', 'moustache'] }, '', { mood: 'angry' });
other('yaksha', 'Yaksha / yakkha', { build: 'big', skin: '#B4703A', bottom: '#2D5E3E', drape: '#E8B438', hair: 'bun', head: 'mukut', beard: 'moustache', jewels: true, features: ['fangs', 'noflower'] });
other('yakkhini-disguised', 'Yakkhini in disguise', { dress: 'sari', skin: SKIN.fair, top: '#4A1F4A', bottom: '#6A2A5A', drape: '#B4356A', hair: 'long', head: 'flowers', jewels: true, features: ['bindi', 'glowEyes'] }, 'red eyes are the tell', { mood: 'sly' });
other('yakkha-disguised', 'Yakkha disguised as a traveller', { dress: 'dhoti', skin: SKIN.deep, bottom: '#2E7A72', drape: '#7AC0B4', hair: 'long', jewels: true, item: 'lotus', features: ['garland', 'glowEyes', 'noflower'] }, 'Jataka (Apannaka): wet hair, lotus garland, red eyes', { mood: 'sly' });
other('tree-sprite', 'Tree sprite', { dress: 'sari', skin: SKIN.fair, top: '#3F7F4A', bottom: '#6EA84E', drape: '#B9D87A', hair: 'long', head: 'flowers', jewels: true, features: ['halo', 'garland', 'bindi'] }, 'Jataka (Mahisa)');
other('goddess', 'Goddess (Devi / Durga)', { dress: 'sari', skin: SKIN.fair, top: '#B4232C', bottom: '#C4332B', drape: '#E8B438', hair: 'long', head: 'mukut', jewels: true, item: 'trident', features: ['halo', 'fourArms', 'bindi', 'garland'] });
other('indra', 'Indra / Sakka', { dress: 'jama', skin: SKIN.fair, top: '#2E5AA0', bottom: '#2E5AA0', drape: '#E8B438', head: 'mukut', beard: 'moustache', jewels: true, item: 'vajra', features: ['halo', 'tilak'] });
other('shiva', 'Shiva', { skin: '#8FB0C4', dress: 'skirt-short', bottom: '#D9A04A', hair: 'matted', head: 'jata', item: 'trident', features: ['halo', 'thirdEye', 'crescent', 'tigerSkin', 'garland'] });
other('naga', 'Naga', { dress: 'coil', bottom: '#3F7F63', head: 'mukut', beard: 'moustache', jewels: true, features: ['nagaHood'] }, 'Jimutavahana story', { pose: 'namaste' });
other('garuda', 'Garuda', { build: 'big', skin: '#D9922E', bottom: '#B4232C', drape: '#2D5E3E', hair: 'bun', head: 'mukut', jewels: true, features: ['wings', 'beak', 'noflower'] });

module.exports = { CAST };
