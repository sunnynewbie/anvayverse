# -*- coding: utf-8 -*-
import sys

CONSONANTS = {
    'क': 'k', 'ख': 'kh', 'ग': 'g', 'घ': 'gh', 'ङ': 'ṅ',
    'च': 'c', 'छ': 'ch', 'ज': 'j', 'झ': 'jh', 'ञ': 'ñ',
    'ट': 'ṭ', 'ठ': 'ṭh', 'ड': 'ḍ', 'ढ': 'ḍh', 'ण': 'ṇ',
    'त': 't', 'थ': 'th', 'द': 'd', 'ध': 'dh', 'न': 'n',
    'प': 'p', 'फ': 'ph', 'ब': 'b', 'भ': 'bh', 'म': 'm',
    'य': 'y', 'र': 'r', 'ल': 'l', 'व': 'v',
    'श': 'ś', 'ष': 'ṣ', 'स': 's', 'ह': 'h',
    'ळ': 'ḻ'
}

VOWELS = {
    'अ': 'a', 'आ': 'ā', 'इ': 'i', 'ई': 'ī', 'उ': 'u', 'ऊ': 'ū',
    'ऋ': 'ṛ', 'ॠ': 'ṝ', 'ऌ': 'ḷ', 'ॡ': 'ḹ',
    'ए': 'e', 'ऐ': 'ai', 'ओ': 'o', 'औ': 'au'
}

MATRAS = {
    'ा': 'ā', 'ि': 'i', 'ी': 'ī', 'ु': 'u', 'ू': 'ū',
    'ृ': 'ṛ', 'ॄ': 'ṝ', 'ॢ': 'ḷ', 'ॣ': 'ḹ',
    'े': 'e', 'ै': 'ai', 'ो': 'o', 'ौ': 'au'
}

OTHERS = {
    'ं': 'ṃ', 'ः': 'ḥ', 'ँ': 'm̐', 'ऽ': "'", '।': '|', '॥': '||',
    'ॐ': 'oṃ'
}

def deva_to_gujarati(text):
    res = []
    for c in text:
        code = ord(c)
        if c == 'ॐ':
            res.append('ૐ')
        elif c in ['।', '॥']:
            res.append(c)
        elif 0x0901 <= code <= 0x0939 or 0x093C <= code <= 0x094D or 0x0950 <= code <= 0x0954:
            target = code + 0x180
            res.append(chr(target))
        elif 0x0966 <= code <= 0x096F:  # digits
            res.append(chr(code + 0x180))
        else:
            res.append(c)
    return ''.join(res)

def deva_to_iast(text):
    res = []
    n = len(text)
    i = 0
    while i < n:
        c = text[i]
        if c in CONSONANTS:
            base = CONSONANTS[c]
            if i + 1 < n:
                nxt = text[i + 1]
                if nxt == '्':  # virama
                    res.append(base)
                    i += 2
                    continue
                elif nxt in MATRAS:
                    res.append(base + MATRAS[nxt])
                    i += 2
                    continue
            res.append(base + 'a')
            i += 1
        elif c in VOWELS:
            res.append(VOWELS[c])
            i += 1
        elif c in OTHERS:
            res.append(OTHERS[c])
            i += 1
        elif c == '्':
            i += 1
        elif 0x0966 <= ord(c) <= 0x096F:
            res.append(str(ord(c) - 0x0966))
            i += 1
        else:
            res.append(c)
            i += 1
    return ''.join(res)

if __name__ == '__main__':
    samples = [
        'ॐ नमः शिवाय ।',
        'कृष्णाय वासुदेवाय हरये परमात्मने ।',
        'प्रणम्य शिरसा देवं गौरीपुत्रं विनायकम् ।',
        'मुदाकरात्तमोदकं सदाविमुक्तिसाधकम् ॥'
    ]
    for s in samples:
        print('Deva:', s)
        print('Guj: ', deva_to_gujarati(s))
        print('IAST:', deva_to_iast(s))
        print('-' * 40)
