/**
 * High-performance Indic Unicode Script Transliterator for ANVAY API.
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
          // In standard modern Indic orthography (Hindi, Gujarati, Marathi),
          // final consonants retain their inherent vowel and DO NOT take a virama (halant)
          // (e.g. 'ram' -> 'राम', 'ganesh' -> 'गणेश', 'shiv' -> 'शिव', 'bhajan' -> 'भजन').
          if (cons === 'म' && lower.endsWith('m')) {
            out += '्';
          }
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

// Comprehensive authoritative dictionary for Indic sacred, liturgical, and devotional terminology.
const CANONICAL_TERMS = {
  // Deities
  'ganesh': { gu: 'ગણેશ', hi: 'गणेश', sa: 'गणेशः', mr: 'गणेश', bn: 'গণেশ', ta: 'விநாயகர்', te: 'గణేశుడు', en: 'Ganesh', gujlish: 'Ganesh' },
  'ganesha': { gu: 'ગણેશ', hi: 'गणेश', sa: 'गणेशः', mr: 'गणेश', bn: 'গণেশ', ta: 'விநாயகர்', te: 'గణేశుడు', en: 'Ganesha', gujlish: 'Ganesha' },
  'ganapati': { gu: 'ગણપતિ', hi: 'गणपति', sa: 'गणपतिः', mr: 'गणपती', bn: 'গণপতি', ta: 'கணபதி', te: 'గణపతి', en: 'Ganapati', gujlish: 'Ganapati' },
  'shiv': { gu: 'શિવ', hi: 'शिव', sa: 'शिवः', mr: 'शिव', bn: 'শিব', ta: 'சிவன்', te: 'శివుడు', en: 'Shiv', gujlish: 'Shiv' },
  'shiva': { gu: 'શિવ', hi: 'शिव', sa: 'शिवः', mr: 'शिव', bn: 'শিব', ta: 'சிவன்', te: 'శివుడు', en: 'Shiva', gujlish: 'Shiva' },
  'mahadev': { gu: 'મહાદેવ', hi: 'महादेव', sa: 'महादेवः', mr: 'महादेव', bn: 'মহাদেব', ta: 'மகாதேவர்', te: 'మహాదేవుడు', en: 'Mahadev', gujlish: 'Mahadev' },
  'vishnu': { gu: 'વિષ્ણુ', hi: 'विष्णु', sa: 'विष्णुः', mr: 'विष्णु', bn: 'বিষ্ণু', ta: 'விஷ்ணு', te: 'విష్ణువు', en: 'Vishnu', gujlish: 'Vishnu' },
  'ram': { gu: 'રામ', hi: 'राम', sa: 'रामः', mr: 'राम', bn: 'রাম', ta: 'ராமர்', te: 'రాముడు', en: 'Ram', gujlish: 'Ram' },
  'rama': { gu: 'રામ', hi: 'राम', sa: 'रामः', mr: 'राम', bn: 'রাম', ta: 'ராமர்', te: 'రాముడు', en: 'Rama', gujlish: 'Rama' },
  'ramchandra': { gu: 'રામચંદ્ર', hi: 'रामचंद्र', sa: 'रामचन्द्रः', mr: 'रामचंद्र', bn: 'রামচন্দ্র', ta: 'ராமசந்திரர்', te: 'రామచంద్ర', en: 'Ramchandra', gujlish: 'Ramchandra' },
  'krishna': { gu: 'કૃષ્ણ', hi: 'कृष्ण', sa: 'कृष्णः', mr: 'कृष्ण', bn: 'কৃষ্ণ', ta: 'கிருஷ்ணர்', te: 'కృష్ణుడు', en: 'Krishna', gujlish: 'Krishna' },
  'balkrishna': { gu: 'બાળકૃષ્ણ', hi: 'बालकृष्ण', sa: 'बालकृष्णः', mr: 'बालकृष्ण', bn: 'বালকৃষ্ণ', ta: 'பாலகிருஷ்ணர்', te: 'బాలకృష్ణుడు', en: 'Balkrishna', gujlish: 'Balkrishna' },
  'hanuman': { gu: 'હનુમાન', hi: 'हनुमान', sa: 'हनुमान्', mr: 'हनुमान', bn: 'হনুমান', ta: 'அனுமன்', te: 'హనుమంతుడు', en: 'Hanuman', gujlish: 'Hanuman' },
  'mataji': { gu: 'માતાજી', hi: 'माताजी', sa: 'माताजी', mr: 'माताजी', bn: 'মাতাজী', ta: 'மாதாஜி', te: 'మాతాజీ', en: 'Mataji', gujlish: 'Mataji' },
  'lakshmi': { gu: 'લક્ષ્મી', hi: 'लक्ष्मी', sa: 'लक्ष्मीः', mr: 'लक्ष्मी', bn: 'লক্ষ্মী', ta: 'லட்சுமி', te: 'లక్ష్మి', en: 'Lakshmi', gujlish: 'Lakshmi' },
  'saraswati': { gu: 'સરસ્વતી', hi: 'सरस्वती', sa: 'सरस्वती', mr: 'સરસ્વતી', bn: 'সরস্বতী', ta: 'சரஸ்வதி', te: 'సరస్వతి', en: 'Saraswati', gujlish: 'Saraswati' },
  'gayatri': { gu: 'ગાયત્રી', hi: 'गायत्री', sa: 'ગાયત્રી', mr: 'गायत्री', bn: 'গায়ত্রী', ta: 'காயத்ரி', te: 'గాయత్రి', en: 'Gayatri', gujlish: 'Gayatri' },
  'surya': { gu: 'સૂર્ય', hi: 'सूर्य', sa: 'सूर्यः', mr: 'सूर्य', bn: 'সূর্য', ta: 'சூரியன்', te: 'సూర్యుడు', en: 'Surya', gujlish: 'Surya' },
  'shanidev': { gu: 'શનિદેવ', hi: 'शनિદેવ', sa: 'शनिदेवः', mr: 'शनिदेव', bn: 'শনিদেব', ta: 'சனிபகவான்', te: 'శనిదేవుడు', en: 'Shanidev', gujlish: 'Shanidev' },
  'dattatreya': { gu: 'દત્તાત્રેય', hi: 'दत्तात्रेय', sa: 'दत्तात्रेयः', mr: 'दत्तात्रेय', bn: 'দত্তাত্রেয়', ta: 'தத்தாத்ரேயர்', te: 'దత్తాత్రేయ', en: 'Dattatreya', gujlish: 'Dattatreya' },
  'saibaba': { gu: 'સાંઈબાબા', hi: 'साईं बाबा', sa: 'साईं बाबा', mr: 'साईं बाबा', bn: 'সাইঁ বাবা', ta: 'சாயி பாபா', te: 'సాయి బాబా', en: 'Sai Baba', gujlish: 'Sai Baba' },
  'swaminarayan': { gu: 'સ્વામિનારાયણ', hi: 'स्वामिनारायण', sa: 'स्वामिनारायणः', mr: 'स्वामिनारायण', bn: 'স্বামীনারায়ণ', ta: 'சுவாமிநாராயண்', te: 'స్వామినారాయణ్', en: 'Swaminarayan', gujlish: 'Swaminarayan' },
  'sant-guru': { gu: 'સંત-ગુરુ', hi: 'संत-गुरु', sa: 'सन्त-गुरुः', mr: 'संत-गुरु', bn: 'সন্ত-গুরু', ta: 'சந்த்-குரு', te: 'సంత్-గురు', en: 'Sant-Guru', gujlish: 'Sant-Guru' },
  'navgrah': { gu: 'નવગ્રહ', hi: 'नवग्रह', sa: 'नवग्रहः', mr: 'नवग्रह', bn: 'নবগ্রহ', ta: 'நவகிரகங்கள்', te: 'నవగ్రహాలు', en: 'Navgrah', gujlish: 'Navgrah' },
  'somnath': { gu: 'સોમનાથ', hi: 'सोमनाथ', sa: 'सोमनाथः', mr: 'सोमनाथ', bn: 'সোমনাথ', ta: 'சோமநாதர்', te: 'సోమనాథ్', en: 'Somnath', gujlish: 'Somnath' },
  'nageshwar': { gu: 'નાગેશ્વર', hi: 'नाગेश्वर', sa: 'नाગेश्वरः', mr: 'नागेश्वर', bn: 'নাগেশ্বর', ta: 'நாகேஸ்வரர்', te: 'నాగేశ్వర్', en: 'Nageshwar', gujlish: 'Nageshwar' },
  'dwarkadhish': { gu: 'દ્વારકાધીશ', hi: 'द्वारकाधीश', sa: 'द्वारकाधीशः', mr: 'द्वारकाधीश', bn: 'দ্বারকাধীশ', ta: 'துவாரகாதீசர்', te: 'ద్వారకాధీశ', en: 'Dwarkadhish', gujlish: 'Dwarkadhish' },
  'shrinathji': { gu: 'શ્રીનાથજી', hi: 'श्रीनाथजी', sa: 'श्रीनाथजी', mr: 'श्रीनाथजी', bn: 'শ্রীনাথজী', ta: 'ஸ்ரீநாத்ஜி', te: 'శ్రీనాథ్ జీ', en: 'Shrinathji', gujlish: 'Shrinathji' },
  'ambaji': { gu: 'અંબાજી', hi: 'अम्बाजी', sa: 'अम्बाजी', mr: 'अम्बाजी', bn: 'অম্বাজী', ta: 'அம்பாஜி', te: 'అంబాజీ', en: 'Ambaji', gujlish: 'Ambaji' },
  'khodiyar': { gu: 'ખોડિયાર', hi: 'खोड़ियार', sa: 'खोड़ियार', mr: 'खोडीयार', bn: 'খোড়িয়ার', ta: 'கோடியார்', te: 'ఖోడియార్', en: 'Khodiyar', gujlish: 'Khodiyar' },
  'chamunda': { gu: 'ચામુંડા', hi: 'चामुण्डा', sa: 'चामुण्डा', mr: 'चामुंडा', bn: 'চামুণ্ডা', ta: 'சாமுண்டா', te: 'చాముండ', en: 'Chamunda', gujlish: 'Chamunda' },
  'mahakali': { gu: 'મહાકાળી', hi: 'महाकाली', sa: 'महाकाली', mr: 'महाकाली', bn: 'মহাকালী', ta: 'மகாகாளி', te: 'మహాకాళి', en: 'Mahakali', gujlish: 'Mahakali' },
  'bahucharaji': { gu: 'બહુચરાજી', hi: 'बहुचराजी', sa: 'बहुचराजी', mr: 'बहुचराजी', bn: 'বহুচরাজী', ta: 'பகுசராஜி', te: 'బహుచరాజీ', en: 'Bahucharaji', gujlish: 'Bahucharaji' },
  'meldi': { gu: 'મેલડી માતા', hi: 'मेलड़ी माता', sa: 'मेलडीमाता', mr: 'मेलडी माता', bn: 'মেলডি মাতা', ta: 'மேல்டி மாதா', te: 'మేల్డి మాత', en: 'Meldi Mata', gujlish: 'Meldi Mata' },
  'parvati': { gu: 'પાર્વતી', hi: 'पार्वती', sa: 'पार्वती', mr: 'पार्वती', bn: 'পার্বতী', ta: 'பார்வதி', te: 'పార్వతి', en: 'Parvati', gujlish: 'Parvati' },
  'durga': { gu: 'દુર્ગા', hi: 'दुर्गा', sa: 'दुर्गा', mr: 'दुर्गा', bn: 'দুর্গা', ta: 'துர்க்கை', te: 'దుర్గ', en: 'Durga', gujlish: 'Durga' },
  'ganga': { gu: 'ગંગા', hi: 'गंगा', sa: 'गङ्गा', mr: 'गंगा', bn: 'গঙ্গা', ta: 'கங்கை', te: 'గంగ', en: 'Ganga', gujlish: 'Ganga' },
  'yamuna': { gu: 'યમુના', hi: 'यमुना', sa: 'यमुना', mr: 'यमुना', bn: 'যমুনা', ta: 'யமுனை', te: 'యమున', en: 'Yamuna', gujlish: 'Yamuna' },
  'annapurna': { gu: 'અન્નપૂર્ણા', hi: 'अन्नपूर्णा', sa: 'अन्नपूर्णा', mr: 'अन्नपूर्णा', bn: 'অন্নপূর্ণা', ta: 'அன்னபூர்ணா', te: 'అన్నపూర్ణ', en: 'Annapurna', gujlish: 'Annapurna' },
  'kalabhairav': { gu: 'કાળભૈરવ', hi: 'कालभैरव', sa: 'कालभैरवः', mr: 'कालभैरव', bn: 'কালভৈরব', ta: 'காலபைரவர்', te: 'కాలభైరవ', en: 'Kalabhairav', gujlish: 'Kalabhairav' },
  'bhairav': { gu: 'ભૈરવ', hi: 'भैरव', sa: 'भैरवः', mr: 'भैरव', bn: 'ভৈরব', ta: 'பைரவர்', te: 'భైరవ', en: 'Bhairav', gujlish: 'Bhairav' },

  // Forms / Genres
  'aarti': { gu: 'આરતી', hi: 'आरती', sa: 'नीराजनम्', mr: 'आरती', bn: 'আরতি', ta: 'ஆரத்தி', te: 'హారతి', en: 'Aarti', gujlish: 'Aarti' },
  'chalisa': { gu: 'ચાલીસા', hi: 'चालीसा', sa: 'चालीसा', mr: 'चालीसा', bn: 'চল্লিশা', ta: 'சாலிசா', te: 'చాలీసా', en: 'Chalisa', gujlish: 'Chalisa' },
  'stotra': { gu: 'સ્તોત્ર', hi: 'स्तोत्र', sa: 'स्तोत्रम्', mr: 'स्तोत्र', bn: 'স্তোত্র', ta: 'ஸ்தோத்ரம்', te: 'స్తోత్రం', en: 'Stotra', gujlish: 'Stotra' },
  'stotram': { gu: 'સ્તોત્રમ્', hi: 'स्तोत्रम्', sa: 'स्तोत्रम्', mr: 'स्तोत्र', bn: 'স্তোত্রম', ta: 'ஸ்தோத்ரம்', te: 'స్తోత్రం', en: 'Stotram', gujlish: 'Stotram' },
  'ashtak': { gu: 'અષ્ટક', hi: 'अष्टक', sa: 'अष्टकम्', mr: 'अष्टक', bn: 'অষ্টক', ta: 'அஷ்டகம்', te: 'అష్టకం', en: 'Ashtak', gujlish: 'Ashtak' },
  'ashtaka': { gu: 'અષ્ટક', hi: 'अष्टक', sa: 'अष्टकम्', mr: 'अष्टक', bn: 'অষ্টক', ta: 'அஷ்டகம்', te: 'అష్టకం', en: 'Ashtaka', gujlish: 'Ashtaka' },
  'bhajan': { gu: 'ભજન', hi: 'भजन', sa: 'भजनम्', mr: 'भजन', bn: 'ভজন', ta: 'பஜனை', te: 'భజన', en: 'Bhajan', gujlish: 'Bhajan' },
  'prabhatiya': { gu: 'પ્રભાતિયું', hi: 'प्रभातिया', sa: 'प्रभातिया', mr: 'प्रभातिया', bn: 'প্রভাতিয়া', ta: 'பிரபாதியா', te: 'ప్రభాతీయా', en: 'Prabhatiya', gujlish: 'Prabhatiya' },
  'garba': { gu: 'ગરબા', hi: 'गरबा', sa: 'ગરબા', mr: 'गरबा', bn: 'গরবা', ta: 'கர்பா', te: 'గర్బా', en: 'Garba', gujlish: 'Garba' },
  'garbi': { gu: 'ગરબી', hi: 'ગરબી', sa: 'ગરબી', mr: 'ગરબી', bn: 'গরবী', ta: 'கர்பி', te: 'గర్బీ', en: 'Garbi', gujlish: 'Garbi' },
  'raas': { gu: 'રાસ', hi: 'रास', sa: 'रास', mr: 'રાસ', bn: 'রাস', ta: 'ராஸ்', te: 'రాస్', en: 'Raas', gujlish: 'Raas' },
  'dhol': { gu: 'ઢોલ', hi: 'ढोल', sa: 'ढोल', mr: 'ढोल', bn: 'ঢোল', ta: 'டோல்', te: 'ధోల్', en: 'Dhol', gujlish: 'Dhol' },
  'dhun': { gu: 'ધૂન', hi: 'धुन', sa: 'धुन', mr: 'धुन', bn: 'ধুন', ta: 'துன்', te: 'ధున్', en: 'Dhun', gujlish: 'Dhun' },
  'kavach': { gu: 'કવચ', hi: 'कवच', sa: 'कवचम्', mr: 'कवच', bn: 'কবচ', ta: 'கவசம்', te: 'కవచం', en: 'Kavach', gujlish: 'Kavach' },
  'kavacham': { gu: 'કવચમ્', hi: 'कवचम्', sa: 'कवचम्', mr: 'कवच', bn: 'কবচ', ta: 'கவசம்', te: 'కవచం', en: 'Kavacham', gujlish: 'Kavacham' },
  'bavani': { gu: 'બાવની', hi: 'बावनी', sa: 'बावनी', mr: 'बावनी', bn: 'বাওনী', ta: 'பாவனி', te: 'బావనీ', en: 'Bavani', gujlish: 'Bavani' },
  'mantra': { gu: 'મંત્ર', hi: 'मंत्र', sa: 'मन्त्रम्', mr: 'मंत्र', bn: 'মন্ত্র', ta: 'மந்திரம்', te: 'మంత్రం', en: 'Mantra', gujlish: 'Mantra' },
  'namavali': { gu: 'નામાવલી', hi: 'नामावली', sa: 'नामावली', mr: 'नामावली', bn: 'নামাবলী', ta: 'நாமாவளி', te: 'నామావళి', en: 'Namavali', gujlish: 'Namavali' },
  'pancharatnam': { gu: 'પંચરત્નમ્', hi: 'पञ्चरत्नम्', sa: 'पञ्चरत्नम्', mr: 'पंचरत्न', bn: 'পঞ্চরত্ন', ta: 'பஞ்சரத்னம்', te: 'పంచరత్నం', en: 'Pancharatnam', gujlish: 'Pancharatnam' },
  'shloka': { gu: 'શ્લોક', hi: 'श्लोक', sa: 'श्लोकः', mr: 'श्लोक', bn: 'শ্লোক', ta: 'ஸ்லோகம்', te: 'శ్లోకం', en: 'Shloka', gujlish: 'Shloka' },
  'stuti': { gu: 'સ્તુતિ', hi: 'સ્તુતિ', sa: 'સ્તુતિઃ', mr: 'સ્તુતી', bn: 'স্তুতি', ta: 'ஸ்துதி', te: 'స్తుతి', en: 'Stuti', gujlish: 'Stuti' },

  // Common Devotional Words
  'shri': { gu: 'શ્રી', hi: 'श्री', sa: 'श्री', mr: 'श्री', bn: 'শ্রী', ta: 'ஸ்ரீ', te: 'శ్రీ', en: 'Shri', gujlish: 'Shri' },
  'shree': { gu: 'શ્રી', hi: 'श्री', sa: 'श्री', mr: 'श्री', bn: 'শ্রী', ta: 'ஸ்ரீ', te: 'శ్రీ', en: 'Shree', gujlish: 'Shree' },
  'om': { gu: 'ૐ', hi: 'ॐ', sa: 'ॐ', mr: 'ॐ', bn: 'ওঁ', ta: 'ஓம்', te: 'ఓం', en: 'Om', gujlish: 'Om' },
  'aum': { gu: 'ૐ', hi: 'ॐ', sa: 'ॐ', mr: 'ॐ', bn: 'ওঁ', ta: 'ஓம்', te: 'ఓం', en: 'Aum', gujlish: 'Aum' },
  'jai': { gu: 'જય', hi: 'जय', sa: 'जय', mr: 'जय', bn: 'জয়', ta: 'ஜெய்', te: 'జై', en: 'Jai', gujlish: 'Jai' },
  'jaya': { gu: 'જય', hi: 'जय', sa: 'जय', mr: 'जय', bn: 'জয়', ta: 'ஜெய்', te: 'జై', en: 'Jaya', gujlish: 'Jaya' },
  'deva': { gu: 'દેવ', hi: 'देव', sa: 'देवः', mr: 'देव', bn: 'দেব', ta: 'தேவர்', te: 'దేవుడు', en: 'Deva', gujlish: 'Deva' },
  'dev': { gu: 'દેવ', hi: 'देव', sa: 'देवः', mr: 'देव', bn: 'দেব', ta: 'தேவர்', te: 'దేవుడు', en: 'Dev', gujlish: 'Dev' },
  'devi': { gu: 'દેવી', hi: 'देवी', sa: 'देवी', mr: 'देवी', bn: 'দেবী', ta: 'தேவி', te: 'దేవి', en: 'Devi', gujlish: 'Devi' },
  'sukhkarta': { gu: 'સુખકર્તા', hi: 'सुखकर्ता', sa: 'सुખકર્તા', mr: 'सुખકર્તા', bn: 'সুখকর্তা', ta: 'சுககர்த்தா', te: 'సుఖకర్త', en: 'Sukhkarta', gujlish: 'Sukhkarta' },
  'dukhharta': { gu: 'દુઃખહર્તા', hi: 'दुखहर्ता', sa: 'दुःखहर्ता', mr: 'दुःखहर्ता', bn: 'দুঃখহর্তা', ta: 'துக்கஹர்த்தா', te: 'దుఃఖహర్త', en: 'Dukhharta', gujlish: 'Dukhharta' },
  'sankata': { gu: 'સંકટ', hi: 'संकट', sa: 'सङ्कट', mr: 'संकट', bn: 'সংকট', ta: 'சங்கட', te: 'సంకట', en: 'Sankata', gujlish: 'Sankata' },
  'nashanam': { gu: 'નાશનમ્', hi: 'नाશનમ્', sa: 'नाशनम्', mr: 'नाशन', bn: 'নাশনম', ta: 'நாசனம்', te: 'నాశనం', en: 'Nashanam', gujlish: 'Nashanam' },
  'hare': { gu: 'હરે', hi: 'हरे', sa: 'हरे', mr: 'हरे', bn: 'হরে', ta: 'ஹரே', te: 'హరే', en: 'Hare', gujlish: 'Hare' },
  'jagdish': { gu: 'જગદીશ', hi: 'जगदीश', sa: 'जगदीशः', mr: 'जगदीश', bn: 'জগদীশ', ta: 'ஜெகதீசர்', te: 'జగదీశ', en: 'Jagdish', gujlish: 'Jagdish' },
  'omkara': { gu: 'ઓમકારા', hi: 'ओंकारा', sa: 'ॐकारः', mr: 'ओंकारा', bn: 'ওঁকারা', ta: 'ஓம்காரா', te: 'ఓంకారా', en: 'Omkara', gujlish: 'Omkara' },
  'kije': { gu: 'કીજે', hi: 'कीजै', sa: 'क्रियताम्', mr: 'करावी', bn: 'কীজৈ', ta: 'கீஜை', te: 'కీజై', en: 'Kije', gujlish: 'Kije' },
  'ji': { gu: 'જી', hi: 'जी', sa: 'महोदय', mr: 'जी', bn: 'জী', ta: 'ஜீ', te: 'జీ', en: 'Ji', gujlish: 'Ji' },
  'ki': { gu: 'કી', hi: 'की', sa: 'की', mr: 'ची', bn: 'কী', ta: 'கீ', te: 'కీ', en: 'Ki', gujlish: 'Ki' },
  'ko': { gu: 'કો', hi: 'को', sa: 'प्रति', mr: 'स', bn: 'কো', ta: 'கோ', te: 'కో', en: 'Ko', gujlish: 'Ko' },
  'ka': { gu: 'કા', hi: 'का', sa: 'स्य', mr: 'चा', bn: 'কা', ta: 'கா', te: 'కా', en: 'Ka', gujlish: 'Ka' },
  'ke': { gu: 'કે', hi: 'के', sa: 'स्य', mr: 'चे', bn: 'কে', ta: 'கே', te: 'కే', en: 'Ke', gujlish: 'Ke' },

  // Occasions
  'chaturthi': { gu: 'ચતુર્થી', hi: 'ચતુર્થી', sa: 'ચતુર્થી', mr: 'ચતુર્થી', bn: 'চতুর্থী', ta: 'சதுர்த்தி', te: 'చతుర్థి', en: 'Chaturthi', gujlish: 'Chaturthi' },
  'ekadashi': { gu: 'એકાદશી', hi: 'एकादशी', sa: 'एकादशी', mr: 'एकादशी', bn: 'একাদশী', ta: 'ஏகாதசி', te: 'ఏకాదశి', en: 'Ekadashi', gujlish: 'Ekadashi' },
  'shivratri': { gu: 'શિવરાત્રિ', hi: 'शिवरात्रि', sa: 'शिवरात्रिः', mr: 'शिवरात्री', bn: 'শিবরাত্রি', ta: 'சிவராத்திரி', te: 'శివరాత్రి', en: 'Shivratri', gujlish: 'Shivratri' },
  'janmashtami': { gu: 'જન્માષ્ટમી', hi: 'जन्माष्टमी', sa: 'जन्माष्टमी', mr: 'जन्माष्टमी', bn: 'জন্মাষ্টমী', ta: 'ஜென்மாஷ்டமி', te: 'జన్మాష్టమి', en: 'Janmashtami', gujlish: 'Janmashtami' },
  'navratri': { gu: 'નવરાત્રિ', hi: 'नवरात्रि', sa: 'नवरात्रिः', mr: 'नवरात्री', bn: 'নবরাত্রি', ta: 'நவராத்திரி', te: 'నవరాత్రి', en: 'Navratri', gujlish: 'Navratri' },
  'diwali': { gu: 'દિવાળી', hi: 'दीपावली', sa: 'दीपावली', mr: 'दिवाळी', bn: 'দীপাবলি', ta: 'தீபாவளி', te: 'దీపావళి', en: 'Diwali', gujlish: 'Diwali' },
  'holi': { gu: 'હોળી', hi: 'होली', sa: 'होली', mr: 'होळी', bn: 'হোলি', ta: 'ஹோலி', te: 'హోలీ', en: 'Holi', gujlish: 'Holi' },
  'ram navami': { gu: 'રામનવમી', hi: 'રામનવમી', sa: 'रामनवमी', mr: 'રામનવમી', bn: 'রামনবমী', ta: 'ராமநவமி', te: 'రామనవమి', en: 'Ram Navami', gujlish: 'Ram Navami' },
  'hanuman jayanti': { gu: 'હનુમાન જયંતિ', hi: 'हनुमान जयंती', sa: 'हनुमज्जयन्ती', mr: 'हनुमान जयंती', bn: 'হনুমান জয়ন্তী', ta: 'ஹனுமன் ஜெயந்தி', te: 'హనుమాన్ జయంతి', en: 'Hanuman Jayanti', gujlish: 'Hanuman Jayanti' },
  'ganesh chaturthi': { gu: 'ગણેશ ચતુર્થી', hi: 'गणेश चतुर्थी', sa: 'गणेशचतुर्थी', mr: 'गणेश चतुर्थी', bn: 'গণেশ চতুর্থী', ta: 'விநாயகர் சதுர்த்தி', te: 'వినాయక చవితి', en: 'Ganesh Chaturthi', gujlish: 'Ganesh Chaturthi' },
  'housewarming': { gu: 'ગૃહપ્રવેશ', hi: 'गृहप्रवेश', sa: 'गृहप्रवेशः', mr: 'गृहप्रवेश', bn: 'গৃহপ্রবেশ', ta: 'கிரகப்பிரவேசம்', te: 'గృహప్రవేశం', en: 'Housewarming', gujlish: 'Grahpravesh' },
  'wedding': { gu: 'લગ્ન', hi: 'विवाह', sa: 'विवाहः', mr: 'विवाह', bn: 'বিবাহ', ta: 'திருமணம்', te: 'వివాహం', en: 'Wedding', gujlish: 'Lagna' },
  'new venture': { gu: 'નવું કામ', hi: 'नवीन कार्य शुभारंभ', sa: 'નૂતનકાર્યમ્', mr: 'नवीन कार्य', bn: 'নতুন কাজ', ta: 'புதிய தொடக்கம்', te: 'కొత్త పని', en: 'New Venture', gujlish: 'Navu Kaam' },
  'satyanarayan katha': { gu: 'સત્યનારાયણ કથા', hi: 'सत्यनारायण कथा', sa: 'સત્યનારાયણકથા', mr: 'सत्यनारायण कथा', bn: 'সত্যনারায়ণ কথা', ta: 'சத்தியநாராயண கதை', te: 'సత్యనారాయణ కథ', en: 'Satyanarayan Katha', gujlish: 'Satyanarayan Katha' },
  'adhik month': { gu: 'અધિક માસ', hi: 'अधिक मास', sa: 'અધિકમાસઃ', mr: 'अधिक महिना', bn: 'অধিক মাস', ta: 'அதிக மாதம்', te: 'అధిక మాసం', en: 'Adhik Month', gujlish: 'Adhik Maas' },
  'kartik month': { gu: 'કારતક', hi: 'कार्तिक', sa: 'કારતિકઃ', mr: 'कार्तिक', bn: 'কার্তিক', ta: 'கார்த்திகை', te: 'కార్తీక', en: 'Kartik Month', gujlish: 'Kartak' },
  'shravan month': { gu: 'શ્રાવણ માસ', hi: 'श्रावण मास', sa: 'श्रावणमासः', mr: 'श्रावण महिना', bn: 'শ্রাবণ মাস', ta: 'ஆவணி மாதம்', te: 'శ్రావణ మాసం', en: 'Shravan Month', gujlish: 'Shravan Maas' },
  'refrain': { gu: 'ધ્રુવપંક્તિ', hi: 'ध्रुवपद', sa: 'ધ્રુવપદમ્', mr: 'ध्रुवपद', bn: 'ধ্রুবপদ', ta: 'பல்லவி', te: 'పల్లవి', en: 'Refrain', gujlish: 'Refrain' },
  'stanza': { gu: 'કડી', hi: 'कड़ी', sa: 'ચરણમ્', mr: 'कडवे', bn: 'चरण', ta: 'சரணம்', te: 'చరణం', en: 'Stanza', gujlish: 'Kadi' }
};

/**
 * Builds a full multilingual Label object on demand from a single English/Gujlish text.
 * { en, gu, gujlish, hi, sa, mr, bn, ta, te }
 */
function buildLocalizedLabel(englishText) {
  if (!englishText) {
    return { en: '', gu: '', gujlish: '', hi: '', sa: '', mr: '', bn: '', ta: '', te: '' };
  }

  const en = String(englishText).trim();
  const lower = en.toLowerCase();

  // 1. Exact match in canonical dictionary
  if (CANONICAL_TERMS[lower]) {
    const term = CANONICAL_TERMS[lower];
    return {
      en,
      gujlish: term.gujlish || en,
      gu: term.gu,
      hi: term.hi,
      sa: term.sa || term.hi,
      mr: term.mr || term.hi,
      bn: term.bn || term.hi,
      ta: term.ta || term.hi,
      te: term.te || term.hi,
    };
  }

  // 2. Tokenize by space/punctuation and translate token by token
  const tokens = en.split(/(\s+|[.,!?:;()\-–—|॥।]+)/);
  const guTokens = [];
  const hiTokens = [];
  const saTokens = [];
  const mrTokens = [];
  const bnTokens = [];
  const taTokens = [];
  const teTokens = [];

  for (const tok of tokens) {
    if (!tok || /^\s+$/.test(tok) || /^[.,!?:;()\-–—|॥।]+$/.test(tok)) {
      guTokens.push(tok);
      hiTokens.push(tok);
      saTokens.push(tok);
      mrTokens.push(tok);
      bnTokens.push(tok);
      taTokens.push(tok);
      teTokens.push(tok);
      continue;
    }

    const tokLower = tok.toLowerCase();
    if (CANONICAL_TERMS[tokLower]) {
      const match = CANONICAL_TERMS[tokLower];
      guTokens.push(match.gu);
      hiTokens.push(match.hi);
      saTokens.push(match.sa || match.hi);
      mrTokens.push(match.mr || match.hi);
      bnTokens.push(match.bn || match.hi);
      taTokens.push(match.ta || match.hi);
      teTokens.push(match.te || match.hi);
    } else {
      guTokens.push(transliterate(tok, 'gu'));
      hiTokens.push(transliterate(tok, 'hi'));
      saTokens.push(transliterate(tok, 'sa'));
      mrTokens.push(transliterate(tok, 'mr'));
      bnTokens.push(transliterate(tok, 'bn'));
      taTokens.push(transliterate(tok, 'ta'));
      teTokens.push(transliterate(tok, 'te'));
    }
  }

  return {
    en,
    gujlish: en,
    gu: guTokens.join(''),
    hi: hiTokens.join(''),
    sa: saTokens.join(''),
    mr: mrTokens.join(''),
    bn: bnTokens.join(''),
    ta: taTokens.join(''),
    te: teTokens.join(''),
  };
}

module.exports = {
  transliterate,
  buildLocalizedLabel,
  transliterateFromGujarati,
  transliterateFromDevanagari,
  englishToDevanagari,
};
