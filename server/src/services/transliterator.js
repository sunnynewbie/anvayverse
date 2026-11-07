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

// Simple phonetic map for Roman / IAST to Devanagari / Gujarati
const VOWELS = {
  'a': 'अ', 'aa': 'आ', 'ā': 'आ', 'i': 'इ', 'ii': 'ई', 'ī': 'ई',
  'u': 'उ', 'uu': 'ऊ', 'ū': 'ऊ', 'e': 'ए', 'ee': 'ऐ', 'ai': 'ऐ',
  'o': 'ओ', 'oo': 'औ', 'au': 'औ', 'am': 'अं', 'aha': 'अः'
};

const MATRAS = {
  'a': '', 'aa': 'ा', 'ā': 'ा', 'i': 'ि', 'ii': 'ी', 'ī': 'ी',
  'u': 'ु', 'uu': 'ू', 'ū': 'ू', 'e': 'े', 'ee': 'ै', 'ai': 'ै',
  'o': 'ो', 'oo': 'ौ', 'au': 'ौ'
};

const CONSONANTS = {
  'k': 'क', 'kh': 'ख', 'g': 'ग', 'gh': 'घ', 'ng': 'ङ',
  'ch': 'च', 'chh': 'छ', 'j': 'ज', 'jh': 'झ', 'ny': 'ञ',
  't': 'त', 'th': 'थ', 'd': 'द', 'dh': 'ध', 'n': 'न',
  'p': 'प', 'ph': 'फ', 'f': 'फ', 'b': 'ब', 'bh': 'भ', 'm': 'म',
  'y': 'य', 'r': 'र', 'l': 'ल', 'v': 'व', 'w': 'व',
  'sh': 'श', 'shh': 'ष', 's': 'स', 'h': 'ह',
  'gy': 'ज्ञ', 'tr': 'त्र', 'ksh': 'क्ष'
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
      const rel = code - SCRIPT_BASES.gu;
      const targetCode = targetBase + rel;

      if (lang === 'ta') {
        // Validate Tamil code point or fallback to Devanagari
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
    code === 0x0BD7
  );
}

/**
 * Phonetic transliteration from English/IAST text into Devanagari.
 */
function englishToDevanagari(text) {
  if (!text) return '';
  // Normalized word-by-word converter with regex matching
  const tokens = text.split(/(\s+|[.,!?:;()\-]+)/);
  return tokens.map(token => {
    if (!token || /^\s+$/.test(token) || /^[.,!?:;()\-]+$/.test(token)) {
      return token;
    }
    return transliterateWordToDeva(token);
  }).join('');
}

function transliterateWordToDeva(word) {
  let lower = word.toLowerCase();
  let out = '';
  let i = 0;

  while (i < lower.length) {
    // 1. Try 3-letter consonant
    const three = lower.substr(i, 3);
    const two = lower.substr(i, 2);
    const one = lower.substr(i, 1);

    let cons = null;
    let consLen = 0;

    if (CONSONANTS[three]) {
      cons = CONSONANTS[three];
      consLen = 3;
    } else if (CONSONANTS[two]) {
      cons = CONSONANTS[two];
      consLen = 2;
    } else if (CONSONANTS[one]) {
      cons = CONSONANTS[one];
      consLen = 1;
    }

    if (cons) {
      out += cons;
      i += consLen;

      // Check following vowel
      const nextTwo = lower.substr(i, 2);
      const nextOne = lower.substr(i, 1);

      if (MATRAS[nextTwo] !== undefined) {
        out += MATRAS[nextTwo];
        i += 2;
      } else if (MATRAS[nextOne] !== undefined) {
        out += MATRAS[nextOne];
        i += 1;
      } else if (i < lower.length && CONSONANTS[lower.substr(i, 1)]) {
        // Virama (halant) between consecutive consonants
        out += '्';
      }
    } else {
      // Independent vowel
      if (VOWELS[two]) {
        out += VOWELS[two];
        i += 2;
      } else if (VOWELS[one]) {
        out += VOWELS[one];
        i += 1;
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
 * @param {string} text - Canonical English or Gujarati text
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
  // If text has Gujarati characters, transliterate from Gujarati
  if (/[\u0A80-\u0AFF]/.test(text)) {
    result = transliterateFromGujarati(text, lang);
  } else {
    // English/Roman text -> First convert to Devanagari, then to other scripts if needed
    const deva = englishToDevanagari(text);
    if (lang === 'hi' || lang === 'sa' || lang === 'mr') {
      result = deva;
    } else {
      // Devanagari to Gujarati, Bengali, Telugu, Tamil
      const gujEquivalent = devaToGujarati(deva);
      result = transliterateFromGujarati(gujEquivalent, lang);
    }
  }

  if (cache.size > LRU_CACHE_LIMIT) {
    const firstKey = cache.keys().next().value;
    cache.delete(firstKey);
  }
  cache.set(cacheKey, result);

  return result;
}

function devaToGujarati(devaText) {
  let out = '';
  for (let i = 0; i < devaText.length; i++) {
    const code = devaText.charCodeAt(i);
    if (code >= 0x0901 && code <= 0x0970) {
      const rel = code - SCRIPT_BASES.deva;
      out += String.fromCharCode(SCRIPT_BASES.gu + rel);
    } else {
      out += devaText[i];
    }
  }
  return out;
}

/**
 * Builds a full multilingual Label object on demand from a single English text.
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
};
