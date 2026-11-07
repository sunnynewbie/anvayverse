/**
 * High-performance Indic Unicode Script Transliterator for Bhakti Vani API.
 * Transliterates Roman/IAST or Brahmi-derived scripts (Gujarati/Devanagari)
 * into target Indian languages (Gujarati, Hindi, Sanskrit, Marathi, Bengali, Telugu, Tamil).
 */

const LRU_CACHE_LIMIT = 5000;
const cache = new Map();

// Base Unicode points for Indic scripts
const SCRIPT_BASES = {
  deva: 0x0900,
  bn: 0x0980,
  gu: 0x0A80,
  ta: 0x0B80,
  te: 0x0C00,
};

// Full phonetic and IAST vowel map to Devanagari
const VOWELS = {
  'om': 'ॐ', 'oṃ': 'ॐ', 'oṁ': 'ॐ', 'aum': 'ॐ',
  'a': 'अ', 'aa': 'आ', 'ā': 'आ',
  'i': 'इ', 'ii': 'ई', 'ī': 'ई',
  'u': 'उ', 'uu': 'ऊ', 'ū': 'ऊ',
  'ṛ': 'ऋ', 'ri': 'ऋ', 'ṝ': 'ॠ',
  'ḷ': 'ऌ', 'ḹ': 'ॡ',
  'e': 'ए', 'ai': 'ऐ', 'ee': 'ऐ',
  'o': 'ओ', 'oo': 'औ', 'au': 'औ',
  'aṃ': 'अं', 'aṁ': 'अं', 'am': 'अं',
  'aḥ': 'अः', 'aha': 'अः'
};

// Dependent vowel signs (Matras in Devanagari)
const MATRAS = {
  '': '',
  'a': '',
  'aa': '\u093E', 'ā': '\u093E',
  'i': '\u093F', 'ii': '\u0940', 'ī': '\u0940',
  'u': '\u0941', 'uu': '\u0942', 'ū': '\u0942',
  'ṛ': '\u0943', 'ri': '\u0943', 'ṝ': '\u0944',
  'ḷ': '\u0962', 'ḹ': '\u0963',
  'e': '\u0947',
  'ai': '\u0948', 'ee': '\u0948',
  'o': '\u094B',
  'au': '\u094C', 'oo': '\u094C'
};

// Full consonants mapping for English, Gujlish, and scholarly IAST
const CONSONANTS = {
  // 4 & 3 letters conjuncts
  'cch': 'च्छ',
  'ksh': 'क्ष', 'kṣh': 'क्ष', 'kṣ': 'क्ष',
  'shh': 'ष', 'chh': 'छ', 'jny': 'ज्ञ', 'dny': 'ज्ञ',
  'jñ': 'ज्ञ', 'shr': 'श्र', 'śr': 'श्र', 'tr': 'त्र',
  'gy': 'ज्ञ',

  // 2 letters
  'kh': 'ख', 'gh': 'घ', 'ng': 'ङ', 'ṅ': 'ङ',
  'ch': 'च', 'jh': 'झ', 'ny': 'ञ', 'ñ': 'ञ',
  'ṭh': 'ठ', 'ḍh': 'ढ', 'th': 'थ', 'dh': 'ध',
  'ph': 'फ', 'bh': 'भ', 'sh': 'श',

  // 1 letter
  'k': 'क', 'g': 'ग', 'c': 'च', 'j': 'ज',
  'ṭ': 'ट', 'ḍ': 'ड', 'ṇ': 'ण', 't': 'त',
  'd': 'द', 'n': 'न', 'p': 'प', 'f': 'फ',
  'b': 'ब', 'm': 'म', 'y': 'य', 'r': 'र',
  'l': 'ल', 'v': 'व', 'w': 'व', 'ś': 'श',
  'ṣ': 'ष', 's': 'स', 'h': 'ह', 'ḻ': 'ळ',
  'z': 'ज़'
};

/**
 * Transliterate Gujarati Unicode characters to another Indic script (Devanagari, Bengali, Telugu, Tamil).
 */
function transliterateFromGujarati(text, targetLang) {
  if (!text) return '';
  const lang = targetLang.toLowerCase();
  if (lang === 'gu') return text;

  let targetBase = SCRIPT_BASES.deva;
  if (lang === 'bn') targetBase = SCRIPT_BASES.bn;
  else if (lang === 'te') targetBase = SCRIPT_BASES.te;
  else if (lang === 'ta') targetBase = SCRIPT_BASES.ta;

  let result = '';
  for (let i = 0; i < text.length; i++) {
    const code = text.charCodeAt(i);
    // Gujarati block: U+0A81 to U+0AF0
    if (code >= 0x0A81 && code <= 0x0AF0) {
      // Map Gujarati Om (0x0AD0) to Devanagari Om (0x0950) if target is Deva
      if (code === 0x0AD0 && targetBase === SCRIPT_BASES.deva) {
        result += '\u0950';
        continue;
      }
      const rel = code - SCRIPT_BASES.gu;
      const targetCode = targetBase + rel;

      if (lang === 'ta') {
        if (isValidTamilCode(targetCode)) {
          result += String.fromCharCode(targetCode);
        } else {
          result += String.fromCharCode(SCRIPT_BASES.deva + rel);
        }
      } else {
        result += String.fromCharCode(targetCode);
      }
    } else {
      result += text[i];
    }
  }
  return result;
}

/**
 * Transliterate Devanagari Unicode characters to Gujarati or another Indic script.
 */
function transliterateFromDevanagari(text, targetLang) {
  if (!text) return '';
  const lang = targetLang.toLowerCase();
  if (lang === 'hi' || lang === 'sa' || lang === 'mr') return text;

  let targetBase = SCRIPT_BASES.gu;
  if (lang === 'bn') targetBase = SCRIPT_BASES.bn;
  else if (lang === 'te') targetBase = SCRIPT_BASES.te;
  else if (lang === 'ta') targetBase = SCRIPT_BASES.ta;

  let result = '';
  for (let i = 0; i < text.length; i++) {
    const code = text.charCodeAt(i);

    // Preserve sacred danda (।) and double danda (॥)
    if (code === 0x0964 || code === 0x0965) {
      result += text[i];
      continue;
    }

    // Map Devanagari Om (0x0950) to Gujarati Om (0x0AD0)
    if (code === 0x0950 && targetBase === SCRIPT_BASES.gu) {
      result += '\u0AD0';
      continue;
    }

    // Devanagari block: U+0901 to U+0970
    if (code >= 0x0901 && code <= 0x0970) {
      const rel = code - SCRIPT_BASES.deva;
      const targetCode = targetBase + rel;

      if (lang === 'ta') {
        if (isValidTamilCode(targetCode)) {
          result += String.fromCharCode(targetCode);
        } else {
          result += text[i];
        }
      } else {
        result += String.fromCharCode(targetCode);
      }
    } else {
      result += text[i];
    }
  }
  return result;
}

function isValidTamilCode(code) {
  return (
    (code >= 0x0B82 && code <= 0x0B83) ||
    (code >= 0x0B85 && code <= 0x0B8A) ||
    (code >= 0x0B8E && code <= 0x0B90) ||
    (code >= 0x0B92 && code <= 0x0B95) ||
    (code >= 0x0B99 && code <= 0x0B9A) ||
    code === 0x0B9C ||
    code === 0x0B9E ||
    code === 0x0B9F ||
    (code >= 0x0BA3 && code <= 0x0BA4) ||
    (code >= 0x0BA8 && code <= 0x0BAA) ||
    (code >= 0x0BAE && code <= 0x0BB9) ||
    (code >= 0x0BBE && code <= 0x0BC2) ||
    (code >= 0x0BC6 && code <= 0x0BC8) ||
    (code >= 0x0BCA && code <= 0x0BCD) ||
    code === 0x0BD0 ||
    code === 0x0BD7
  );
}

/**
 * Phonetic & scholarly transliteration from English/IAST text into Devanagari.
 */
function englishToDevanagari(text) {
  if (!text) return '';
  const tokens = text.split(/(\s+|[.,!?:;()\-–—|॥।]+)/);
  return tokens.map(token => {
    if (!token || /^\s+$/.test(token) || /^[.,!?:;()\-–—|॥।]+$/.test(token)) {
      if (token === '|') return '।';
      if (token === '||') return '॥';
      return token;
    }
    return transliterateWordToDeva(token);
  }).join('');
}

function transliterateWordToDeva(word) {
  let lower = word.toLowerCase();

  // Handle leading OM
  if (lower === 'om' || lower === 'oṃ' || lower === 'oṁ' || lower === 'aum') {
    return 'ॐ';
  }

  let out = '';
  let i = 0;

  while (i < lower.length) {
    const ch = lower[i];

    // Check special punctuation and signs
    if (ch === '\'' || ch === '’') {
      out += 'ऽ';
      i++;
      continue;
    }
    if (ch === 'ṃ' || ch === 'ṁ') {
      out += 'ं';
      i++;
      continue;
    }
    if (ch === 'ḥ') {
      out += 'ः';
      i++;
      continue;
    }

    // Try matching consonants (greedy: 3, then 2, then 1)
    let cons = null;
    let consLen = 0;
    for (const len of [3, 2, 1]) {
      if (i + len <= lower.length) {
        const sub = lower.substr(i, len);
        if (CONSONANTS[sub]) {
          cons = CONSONANTS[sub];
          consLen = len;
          break;
        }
      }
    }

    if (cons) {
      out += cons;
      i += consLen;

      // Check following vowel/matra
      let matra = null;
      let matraLen = 0;
      for (const len of [3, 2, 1]) {
        if (i + len <= lower.length) {
          const sub = lower.substr(i, len);
          if (MATRAS[sub] !== undefined) {
            matra = MATRAS[sub];
            matraLen = len;
            break;
          }
        }
      }

      if (matra !== null && matraLen > 0) {
        out += matra;
        i += matraLen;
        // Check if immediately followed by anusvara/visarga
        if (i < lower.length) {
          if (lower[i] === 'ṃ' || lower[i] === 'ṁ') {
            out += 'ं';
            i++;
          } else if (lower[i] === 'ḥ') {
            out += 'ः';
            i++;
          }
        }
      } else {
        // Consonant not followed by a vowel
        let nextIsCons = false;
        for (const len of [3, 2, 1]) {
          if (i + len <= lower.length && CONSONANTS[lower.substr(i, len)]) {
            nextIsCons = true;
            break;
          }
        }

        if (nextIsCons) {
          out += '्';
        } else if (i === lower.length) {
          // Final consonant at end of word in IAST/Sanskrit (e.g. 'vināyakam', 'jagat')
          out += '्';
        } else if (lower[i] === 'ṃ' || lower[i] === 'ṁ') {
          out += 'ं';
          i++;
        } else if (lower[i] === 'ḥ') {
          out += 'ः';
          i++;
        }
      }
    } else {
      // Independent vowel
      let vow = null;
      let vowLen = 0;
      for (const len of [3, 2, 1]) {
        if (i + len <= lower.length) {
          const sub = lower.substr(i, len);
          if (VOWELS[sub]) {
            vow = VOWELS[sub];
            vowLen = len;
            break;
          }
        }
      }

      if (vow) {
        out += vow;
        i += vowLen;
        if (i < lower.length) {
          if (lower[i] === 'ṃ' || lower[i] === 'ṁ') {
            out += 'ं';
            i++;
          } else if (lower[i] === 'ḥ') {
            out += 'ः';
            i++;
          }
        }
      } else {
        out += word[i];
        i++;
      }
    }
  }

  return out;
}

/**
 * Main public entrypoint:
 * Transliterates text into the target locale.
 *
 * @param {string} text - Canonical English, IAST, Devanagari, or Gujarati text
 * @param {string} targetLang - Target language code ('en', 'gu', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'gujlish')
 * @returns {string} Transliterated text
 */
function transliterate(text, targetLang = 'en') {
  if (!text) return '';
  const lang = targetLang.toLowerCase();
  if (lang === 'en' || lang === 'gujlish') return text;

  const cacheKey = `${lang}:${text}`;
  if (cache.has(cacheKey)) {
    return cache.get(cacheKey);
  }

  let result = text;

  // 1. If text contains Roman / English / IAST Latin letters, convert words via englishToDevanagari
  if (/[a-zA-Z\u0100-\u024F\u1E00-\u1EFF]/.test(text)) {
    const deva = englishToDevanagari(text);
    if (lang === 'hi' || lang === 'sa' || lang === 'mr') {
      result = deva;
    } else {
      result = transliterateFromDevanagari(deva, lang);
    }
  }
  // 2. If text is Gujarati, transliterate directly via Brahmi mapping
  else if (/[\u0A80-\u0AFF]/.test(text)) {
    result = transliterateFromGujarati(text, lang);
  }
  // 3. If text is Devanagari, transliterate directly via Brahmi mapping
  else if (/[\u0900-\u097F]/.test(text)) {
    result = transliterateFromDevanagari(text, lang);
  }

  if (cache.size > LRU_CACHE_LIMIT) {
    const firstKey = cache.keys().next().value;
    cache.delete(firstKey);
  }
  cache.set(cacheKey, result);

  return result;
}

/**
 * Builds a full multilingual Label object on demand from a single English/Gujlish text.
 * { en, gu, gujlish, hi, sa, mr, bn, ta, te }
 */
function buildLocalizedLabel(englishText) {
  if (!englishText) {
    return { en: '', gu: '', gujlish: '', hi: '', sa: '', mr: '', bn: '', ta: '', te: '' };
  }

  const en = englishText;
  const gu = transliterate(englishText, 'gu');
  const hi = transliterate(englishText, 'hi');
  const sa = transliterate(englishText, 'sa');
  const mr = transliterate(englishText, 'mr');
  const bn = transliterate(englishText, 'bn');
  const ta = transliterate(englishText, 'ta');
  const te = transliterate(englishText, 'te');

  return {
    en,
    gujlish: en,
    gu,
    hi,
    sa,
    mr,
    bn,
    ta,
    te,
  };
}

module.exports = {
  transliterate,
  buildLocalizedLabel,
  transliterateFromGujarati,
  transliterateFromDevanagari,
  englishToDevanagari,
};
