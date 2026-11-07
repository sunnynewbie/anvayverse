# -*- coding: utf-8 -*-
import re

DEVA_TO_GUJ_OFFSET = 0x0180

def deva_to_gujarati(text):
    out = []
    for ch in text:
        code = ord(ch)
        if 0x0900 <= code <= 0x097F:
            target = code + DEVA_TO_GUJ_OFFSET
            # Handle special cases if any
            if target in (0x0A8E, 0x0A92):
                out.append(ch)
            else:
                out.append(chr(target))
        else:
            out.append(ch)
    return "".join(out)

# Standard Sanskrit IAST mapping
VOWELS = {
    'अ': 'a', 'आ': 'ā', 'इ': 'i', 'ई': 'ī', 'उ': 'u', 'ऊ': 'ū',
    'ऋ': 'ṛ', 'ॠ': 'ṝ', 'ऌ': 'ḷ', 'ॡ': 'ḹ',
    'ए': 'e', 'ऐ': 'ai', 'ओ': 'o', 'औ': 'au',
}

MATRAS = {
    'ा': 'ā', 'ि': 'i', 'ी': 'ī', 'ु': 'u', 'ू': 'ū',
    'ृ': 'ṛ', 'ॄ': 'ṝ', 'ॢ': 'ḷ', 'ॣ': 'ḹ',
    'े': 'e', 'ै': 'ai', 'ो': 'o', 'ौ': 'au',
}

CONSONANTS = {
    'क': 'k', 'ख': 'kh', 'ग': 'g', 'घ': 'gh', 'ङ': 'ṅ',
    'च': 'c', 'छ': 'ch', 'ज': 'j', 'झ': 'jh', 'ञ': 'ñ',
    'ट': 'ṭ', 'ठ': 'ṭh', 'ड': 'ḍ', 'ढ': 'ḍh', 'ण': 'ṇ',
    'त': 't', 'थ': 'th', 'द': 'd', 'ध': 'dh', 'न': 'n',
    'प': 'p', 'फ': 'ph', 'ब': 'b', 'भ': 'bh', 'म': 'm',
    'य': 'y', 'र': 'r', 'ल': 'l', 'व': 'v',
    'श': 'ś', 'ष': 'ṣ', 'स': 's', 'ह': 'h',
}

MODIFIERS = {
    'ं': 'ṃ',
    'ः': 'ḥ',
    'ँ': 'm̐',
    'ऽ': "'",
    '।': '|',
    '॥': '||',
    'ॐ': 'om'
}

VIRAMA = '्'

def deva_to_iast(text):
    res = []
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        if c in VOWELS:
            res.append(VOWELS[c])
            i += 1
        elif c in CONSONANTS:
            base = CONSONANTS[c]
            if i + 1 < n and text[i+1] == VIRAMA:
                res.append(base)
                i += 2
            elif i + 1 < n and text[i+1] in MATRAS:
                res.append(base + MATRAS[text[i+1]])
                i += 2
            else:
                res.append(base + 'a')
                i += 1
        elif c in MODIFIERS:
            res.append(MODIFIERS[c])
            i += 1
        elif c in (' ', '\n', '\t', ',', '.', '-', '!', '?', '(', ')', ':', ';', '0','1','2','3','4','5','6','7','8','9','०','१','२','३','४','५','६','૭','૮','૯'):
            res.append(c)
            i += 1
        else:
            res.append(c)
            i += 1
    return "".join(res)

sample = "शुक्लाम्बरधरं विष्णुं शशिवर्णं चतुर्भुजम् ।\nप्रसन्नवदनं ध्यायेत् सर्वविघ्नोपशान्तये ॥"
print("Devanagari:")
print(sample)
print("\nGujarati:")
print(deva_to_gujarati(sample))
print("\nIAST:")
print(deva_to_iast(sample))
