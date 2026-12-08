// Heuristic brief inference: for the hundreds of scenes that only have the old
// thin illustrationBriefs ({assetId, altText, prompt} - mostly just the scene
// title, not real scene content), this derives a composer-compatible brief by
// keyword-matching the segment's actual narrative paragraph text instead.
// This is explicitly an approximation (per the user's chosen tradeoff), not a
// substitute for hand-authored briefs like the golden-bowl pilot.

const ANIMAL_KEYWORDS = [
  ['pigeon', 'pigeon'], ['dove', 'pigeon'],
  ['mouse', 'mouse'], ['rat', 'mouse'],
  ['crow', 'crow'], ['raven', 'crow'],
  ['owl', 'owl'],
  ['jackal', 'jackal'], ['fox', 'jackal'],
  ['lion', 'lion'],
  ['tiger', 'tiger'],
  ['deer', 'deer'], ['stag', 'deer'], ['antelope', 'deer'],
  ['elephant', 'elephant'],
  ['donkey', 'donkey'],
  ['monkey', 'monkey'], ['ape', 'monkey'],
  ['tortoise', 'tortoise'], ['turtle', 'tortoise'],
  ['crab', 'crab'],
  ['cat', 'cat'],
  ['goat', 'goat'],
  ['snake', 'snake'], ['serpent', 'snake'],
  ['camel', 'camel'],
  ['fish', 'fish'],
  ['dog', 'dog'],
  ['frog', 'frog'],
  ['swan', 'swan'], ['goose', 'swan'], ['geese', 'swan'],
  ['buffalo', 'buffalo'], ['bull', 'buffalo'], ['ox', 'buffalo'],
];

const HUMAN_ROLE_KEYWORDS = [
  ['king', 'king'], ['prince', 'king'], ['minister', 'merchant'],
  ['merchant', 'merchant'], ['trader', 'merchant'], ['hawker', 'hawker'],
  ['fowler', 'hunter'], ['hunter', 'hunter'], ['trapper', 'hunter'],
  ['brahmin', 'brahmin'], ['priest', 'brahmin'], ['ascetic', 'brahmin'], ['hermit', 'brahmin'],
  ['grandmother', 'grandmother'], ['grandfather', 'grandfather'],
  ['boy', 'granddaughter'], ['girl', 'granddaughter'], ['child', 'granddaughter'],
  ['farmer', 'merchant'], ['traveler', 'merchant'], ['traveller', 'merchant'],
  ['thief', 'hunter'], ['weaver', 'merchant'], ['washerman', 'merchant'],
  ['bodhisatta', 'bodhisatta'],
];

const SETTING_KEYWORDS = [
  [/palace|throne|court\b|king's/i, 'palace'],
  [/river|stream|bank of the/i, 'river'],
  [/pond|lake/i, 'pond'],
  [/ocean|sea\b|shore/i, 'ocean'],
  [/desert|sand dune/i, 'desert'],
  [/hut|village|home|house|courtyard/i, 'village_hut'],
];

const MOOD_KEYWORDS = [
  [/danger|trap|fear|flee|attack|captur|net\b|prison|hunt|threat/i, 'tense'],
  [/victor|triumph|escape|freed|saved|outwit/i, 'triumphant'],
  [/death|grief|sorrow|mourn|wept|tragic/i, 'somber'],
  [/laugh|joy|celebrat|feast|wedding|delight/i, 'joyful'],
];

const TIME_KEYWORDS = [
  [/night|moonlit|dark(ness)?/i, 'night'],
  [/dawn|morning|sunrise/i, 'dawn'],
];

function matchFirst(text, table, fallback) {
  for (const [pattern, value] of table) {
    if (typeof pattern === 'string') {
      if (text.includes(pattern)) return value;
    } else if (pattern.test(text)) {
      return value;
    }
  }
  return fallback;
}

// Word-boundary keyword test: a plain .includes() lets "owl" match inside
// "fowler", "crow" match inside "crowd", "cat" match inside "vacation", etc.
function hasWord(text, keyword) {
  return new RegExp(`\\b${keyword}\\b`, 'i').test(text);
}

function ageForRole(text, role) {
  if (role === 'grandmother' || role === 'grandfather') return 'elderly';
  if (role === 'granddaughter') return 'child';
  return 'adult';
}

function extractCharacters(text) {
  const lower = text.toLowerCase();
  const found = [];
  const seenSpecies = new Set();
  for (const [kw, species] of ANIMAL_KEYWORDS) {
    if (hasWord(lower, kw) && !seenSpecies.has(species)) {
      seenSpecies.add(species);
      found.push({ type: 'animal', species });
      if (found.length >= 3) break;
    }
  }
  if (found.length < 3) {
    const seenRoles = new Set();
    for (const [kw, role] of HUMAN_ROLE_KEYWORDS) {
      if (hasWord(lower, kw) && !seenRoles.has(role)) {
        seenRoles.add(role);
        found.push({ type: 'human', role, age: ageForRole(lower, role) });
        if (found.length >= 3) break;
      }
    }
  }
  if (found.length === 0) {
    found.push({ type: 'human', role: 'default', age: 'adult' });
  }
  return found;
}

function compositionForCount(count) {
  if (count <= 1) return 'medium';
  if (count === 2) return 'two_shot';
  return 'wide';
}

function placementForCount(count) {
  if (count <= 1) return 'center';
  if (count === 2) return 'left_right_facing';
  return 'left';
}

// text: the richest available scene description (narrative paragraph preferred
// over the thin altText/prompt, which is often just the scene's title).
function inferBrief(text) {
  const characters = extractCharacters(text);
  return {
    moment: text.slice(0, 200),
    setting: matchFirst(text, SETTING_KEYWORDS, 'forest'),
    composition: compositionForCount(characters.length),
    placement_hint: placementForCount(characters.length),
    mood: matchFirst(text, MOOD_KEYWORDS, 'peaceful'),
    time_of_day: matchFirst(text, TIME_KEYWORDS, 'day'),
    characters,
  };
}

module.exports = { inferBrief };
