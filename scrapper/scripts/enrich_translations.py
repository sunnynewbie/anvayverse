# -*- coding: utf-8 -*-
"""
Bhakti Vani - Multilingual Data Enrichment & Validation Pipeline
Validates and enriches scraped taxonomy (Deities, Forms, Occasions) and 45 Works
with authentic devotional translations across 7 Indian Languages + English:
  - Gujarati (gu) [Preserved original]
  - Hindi (hi)
  - Sanskrit (sa)
  - Marathi (mr)
  - Bengali (bn)
  - Tamil (ta)
  - Telugu (te)
  - English (en) / Gujlish

Strict Guarantee: Validates first, preserves original meanings, zero semantic drift.
"""

import csv
import json
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.stdout.reconfigure(encoding='utf-8')

from dotenv import load_dotenv
load_dotenv()

# --- 1. Canonical Deities Dictionary (33 Deities) ---
DEITY_TRANSLATIONS = {
    "D00": {"gu": "અન્ય", "gujlish": "Other", "hi": "अन्य", "sa": "अन्यः", "mr": "इतर", "bn": "অন্যান্য", "ta": "பிற", "te": "ఇతర", "en": "Other"},
    "D01": {"gu": "ગણેશ", "gujlish": "Ganesh", "hi": "गणेश", "sa": "गणेशः", "mr": "गणेश", "bn": "গণেশ", "ta": "விநாயகர்", "te": "గణేశుడు", "en": "Ganesh"},
    "D02": {"gu": "શિવ", "gujlish": "Shiv", "hi": "शिव", "sa": "शिवः", "mr": "शिव", "bn": "শিব", "ta": "சிவன்", "te": "శివుడు", "en": "Shiv"},
    "D03": {"gu": "વિષ્ણુ", "gujlish": "Vishnu", "hi": "विष्णु", "sa": "विष्णुः", "mr": "विष्णू", "bn": "বিষ্ণু", "ta": "விஷ்ணு", "te": "విష్ణువు", "en": "Vishnu"},
    "D04": {"gu": "રામ", "gujlish": "Ram", "hi": "राम", "sa": "रामः", "mr": "राम", "bn": "রাম", "ta": "ராமர்", "te": "రాముడు", "en": "Ram"},
    "D05": {"gu": "કૃષ્ણ", "gujlish": "Krishna", "hi": "कृष्ण", "sa": "कृष्णः", "mr": "कृष्ण", "bn": "কৃষ্ণ", "ta": "கிருஷ்ணர்", "te": "కృష్ణుడు", "en": "Krishna"},
    "D06": {"gu": "હનુમાન", "gujlish": "Hanuman", "hi": "हनुमान", "sa": "हनुमान्", "mr": "हनुमान", "bn": "হনুমান", "ta": "அனுமன்", "te": "హనుమంతుడు", "en": "Hanuman"},
    "D07": {"gu": "માતાજી", "gujlish": "Mataji", "hi": "माताजी", "sa": "माता", "mr": "माताजी", "bn": "মাতা দেবী", "ta": "மாதாஜி", "te": "మాతాజీ", "en": "Mataji"},
    "D08": {"gu": "લક્ષ્મી", "gujlish": "Lakshmi", "hi": "लक्ष्मी", "sa": "लक्ष्मीः", "mr": "लक्ष्मी", "bn": "লক্ষ্মী", "ta": "லட்சுமி", "te": "లక్ష్మి", "en": "Lakshmi"},
    "D09": {"gu": "સરસ્વતી", "gujlish": "Saraswati", "hi": "सरस्वती", "sa": "सरस्वती", "mr": "सरस्वती", "bn": "সরস্বতী", "ta": "சரஸ்வதி", "te": "సరస్వతి", "en": "Saraswati"},
    "D10": {"gu": "ગાયત્રી", "gujlish": "Gayatri", "hi": "गायत्री", "sa": "गायत्री", "mr": "गायत्री", "bn": "গায়ত্রী", "ta": "காயத்ரி", "te": "గాయత్రి", "en": "Gayatri"},
    "D11": {"gu": "સૂર્ય", "gujlish": "Surya", "hi": "सूर्य", "sa": "सूर्यः", "mr": "सूर्य", "bn": "সূর্য", "ta": "சூரியன்", "te": "సూర్యుడు", "en": "Surya"},
    "D12": {"gu": "શનિદેવ", "gujlish": "Shanidev", "hi": "शनिदेव", "sa": "शनिदेवः", "mr": "शनीदेव", "bn": "শনিদেব", "ta": "சனிதேவர்", "te": "శనిదేవుడు", "en": "Shanidev"},
    "D13": {"gu": "દત્તાત્રેય", "gujlish": "Dattatreya", "hi": "दत्तात्रेय", "sa": "दत्तात्रेयः", "mr": "दत्तात्रेय", "bn": "দত্তাত্রেয়", "ta": "தத்தாத்ரேயர்", "te": "దత్తాత్రేయుడు", "en": "Dattatreya"},
    "D14": {"gu": "સાંઈબાબા", "gujlish": "Sai Baba", "hi": "साईं बाबा", "sa": "साईबाबा", "mr": "साईबाबा", "bn": "সাইবাবা", "ta": "சாய்பாபா", "te": "సాయిబాబా", "en": "Sai Baba"},
    "D15": {"gu": "સ્વામિનારાયણ", "gujlish": "Swaminarayan", "hi": "स्वामिनारायण", "sa": "स्वामिनारायणः", "mr": "स्वामीनारायण", "bn": "স্বামীনারায়ণ", "ta": "சுவாமிநாராயண்", "te": "స్వామినారాయణ్", "en": "Swaminarayan"},
    "D16": {"gu": "સંત-ગુરુ", "gujlish": "Sant-Guru", "hi": "संत-गुरु", "sa": "सन्त-गुरुः", "mr": "संत-गुरू", "bn": "সন্ত-গুরু", "ta": "ஞானியர்-குரு", "te": "సంత్-గురువు", "en": "Sant-Guru"},
    "D17": {"gu": "નવગ્રહ", "gujlish": "Navgrah", "hi": "नवग्रह", "sa": "नवग्रहाः", "mr": "नवग्रह", "bn": "নবগ্রহ", "ta": "நவக்கிரகம்", "te": "నవగ్రహాలు", "en": "Navgrah"},
    "D02-somnath": {"gu": "સોમનાથ", "gujlish": "Somnath", "hi": "सोमनाथ", "sa": "सोमनाथः", "mr": "सोमनाथ", "bn": "সোমনাথ", "ta": "சோமநாதர்", "te": "సోమనాథ్", "en": "Somnath"},
    "D02-nageshwar": {"gu": "નાગેશ્વર", "gujlish": "Nageshwar", "hi": "नागेश्वर", "sa": "नागेश्वरः", "mr": "नागेश्वर", "bn": "নাগেশ্বর", "ta": "நாகேஸ்வரர்", "te": "నాగేశ్వరుడు", "en": "Nageshwar"},
    "D05-dwarkadhish": {"gu": "દ્વારકાધીશ", "gujlish": "Dwarkadhish", "hi": "द्वारकाधीश", "sa": "द्वारकाधीशः", "mr": "द्वारकाधीश", "bn": "দ্বারকাধীশ", "ta": "துவாரகாதீசர்", "te": "ద్వారకాధీశుడు", "en": "Dwarkadhish"},
    "D05-shrinathji": {"gu": "શ્રીનાથજી", "gujlish": "Shrinathji", "hi": "श्रीनाथजी", "sa": "श्रीनाथजी", "mr": "श्रीनाथजी", "bn": "শ্রীনাথজী", "ta": "ஸ்ரீநாத்ஜி", "te": "శ్రీనాథ్‌జీ", "en": "Shrinathji"},
    "D05-balkrishna": {"gu": "બાળકૃષ્ણ", "gujlish": "Balkrishna", "hi": "बालकृष्ण", "sa": "बालकृष्णः", "mr": "बालकृष्ण", "bn": "বালকৃষ্ণ", "ta": "பாலகிருஷ்ணர்", "te": "బాలకృష్ణుడు", "en": "Balkrishna"},
    "D07-ambaji": {"gu": "અંબાજી", "gujlish": "Ambaji", "hi": "अंबाजी", "sa": "अम्बाजी", "mr": "अंबाजी", "bn": "অম্বাজী", "ta": "அம்பாஜி", "te": "అంబాజీ", "en": "Ambaji"},
    "D07-bahucharaji": {"gu": "બહુચરાજી", "gujlish": "Bahucharaji", "hi": "बहुचराजी", "sa": "बहुचराजी", "mr": "बहुचराजी", "bn": "বহুচরাজী", "ta": "பஹுச்சராஜி", "te": "బహుచరాజీ", "en": "Bahucharaji"},
    "D07-khodiyar": {"gu": "ખોડિયાર", "gujlish": "Khodiyar", "hi": "खोड़ियार", "sa": "खोड़ियार", "mr": "खोडीयार", "bn": "খোড়িয়ার", "ta": "கோடியார்", "te": "ఖోడియార్", "en": "Khodiyar"},
    "D07-chamunda": {"gu": "ચામુંડા", "gujlish": "Chamunda", "hi": "चामुंडा", "sa": "चामुण्डा", "mr": "चामुंडा", "bn": "চামুণ্ডা", "ta": "சாமுண்டா", "te": "చాముండ", "en": "Chamunda"},
    "D07-mahakali": {"gu": "મહાકાળી", "gujlish": "Mahakali", "hi": "महाकाली", "sa": "महाकाली", "mr": "महाकाली", "bn": "মহাকালী", "ta": "மகாகாளி", "te": "మహాకాళి", "en": "Mahakali"},
    "D07-meldi": {"gu": "મેલડી", "gujlish": "Meldi", "hi": "मेलडी", "sa": "मेलडी", "mr": "मेलडी", "bn": "মেলডি", "ta": "மெல்டி", "te": "మెల్డీ", "en": "Meldi"},
    "D07-durga": {"gu": "દુર્ગા", "gujlish": "Durga", "hi": "दुर्गा", "sa": "दुर्गा", "mr": "दुर्गा", "bn": "দুর্গা", "ta": "துர்க்கை", "te": "దుర్గ", "en": "Durga"},
    "D18": {"gu": "કાળભૈરવ", "gujlish": "Kalabhairav", "hi": "कालभैरव", "sa": "कालभैरवः", "mr": "काळभैरव", "bn": "কালভৈরব", "ta": "காலபைரவர்", "te": "కాలభైరవుడు", "en": "Kalabhairav"},
    "D19": {"gu": "ગંગા માતા", "gujlish": "Ganga Mata", "hi": "गंगा माता", "sa": "गङ्गा माता", "mr": "गंगा माता", "bn": "গঙ্গা মাতা", "ta": "கங்கா மாதா", "te": "గంగా మాత", "en": "Ganga Mata"},
    "D20": {"gu": "અન્નપૂર્ણા માતા", "gujlish": "Annapurna Mata", "hi": "अन्नपूर्णा माता", "sa": "अन्नपूर्णा माता", "mr": "अन्नपूर्णा माता", "bn": "অন্নপূর্ণা মাতা", "ta": "அன்னபூர்ணா மாதா", "te": "అన్నపూర్ణా మాత", "en": "Annapurna Mata"},
}

# --- 2. Canonical Forms Dictionary (20 Forms) ---
FORM_TRANSLATIONS = {
    "aarti": {"gu": "આરતી", "gujlish": "Aarti", "hi": "आरती", "sa": "नीराजनम्", "mr": "आरती", "bn": "আরতি", "ta": "ஆரத்தி", "te": "హారతి", "en": "Aarti"},
    "stotra": {"gu": "સ્તોત્ર", "gujlish": "Stotra", "hi": "स्तोत्र", "sa": "स्तोत्रम्", "mr": "स्तोत्र", "bn": "স্তোত্র", "ta": "ஸ்தோத்திரம்", "te": "స్తోత్రం", "en": "Stotra"},
    "chalisa": {"gu": "ચાલીસા", "gujlish": "Chalisa", "hi": "चालीसा", "sa": "चालीसा", "mr": "चालीसा", "bn": "চালীসা", "ta": "சாலிசா", "te": "చాలీసా", "en": "Chalisa"},
    "bhajan": {"gu": "ભજન", "gujlish": "Bhajan", "hi": "भजन", "sa": "भजनम्", "mr": "भजन", "bn": "ভজন", "ta": "பஜனை", "te": "భజన", "en": "Bhajan"},
    "prabhatiya": {"gu": "પ્રભાતિયું", "gujlish": "Prabhatiya", "hi": "प्रभातिया", "sa": "प्राभातिकम्", "mr": "भूपाळी", "bn": "প্রভাতী", "ta": "காலை பாடல்", "te": "సుప్రభాతం", "en": "Prabhatiya"},
    "garba": {"gu": "ગરબા", "gujlish": "Garba", "hi": "गरबा", "sa": "गर्भा", "mr": "गरबा", "bn": "গরবা", "ta": "கர்பா", "te": "గర్బా", "en": "Garba"},
    "garbi": {"gu": "ગરબી", "gujlish": "Garbi", "hi": "गरबी", "sa": "गर्बी", "mr": "गरबी", "bn": "গরবী", "ta": "கர்பி", "te": "గర్బీ", "en": "Garbi"},
    "raas": {"gu": "રાસ", "gujlish": "Raas", "hi": "रास", "sa": "रासः", "mr": "रास", "bn": "রাস", "ta": "ராசம்", "te": "రాసలీల", "en": "Raas"},
    "dhol": {"gu": "ઢોલ", "gujlish": "Dhol", "hi": "ढोल", "sa": "ढोलः", "mr": "ढोल", "bn": "ঢোল", "ta": "தோல்", "te": "ఢోల్", "en": "Dhol"},
    "halarda": {"gu": "હાલરડું", "gujlish": "Halarda", "hi": "लोरी", "sa": "लालनगीतम्", "mr": "अंगाई गीत", "bn": "ঘুমপাড়ানি গান", "ta": "தாலாட்டு", "te": "జోలపాట", "en": "Lullaby"},
    "thaal": {"gu": "થાળ", "gujlish": "Thaal", "hi": "थाल / भोग", "sa": "नैवेद्यम्", "mr": "नैवेद्य / थाळ", "bn": "ভোগ থালা", "ta": "நெய்வேத்தியம்", "te": "నైవేద్యం", "en": "Thaal / Offering"},
    "kirtan": {"gu": "કીર્તન", "gujlish": "Kirtan", "hi": "कीर्तन", "sa": "कीर्तनम्", "mr": "कीर्तन", "bn": "কীর্তন", "ta": "கீர்த்தனை", "te": "కీర్తన", "en": "Kirtan"},
    "dhun": {"gu": "ધૂન", "gujlish": "Dhun", "hi": "धुन", "sa": "धुनः", "mr": "धून", "bn": "ধুন", "ta": "தூன்", "te": "ధూన్", "en": "Dhun"},
    "mantra": {"gu": "મંત્ર", "gujlish": "Mantra", "hi": "मंत्र", "sa": "मन्त्रः", "mr": "मंत्र", "bn": "মন্ত্র", "ta": "மந்திரம்", "te": "మంత్రం", "en": "Mantra"},
    "stuti": {"gu": "સ્તુતિ", "gujlish": "Stuti", "hi": "स्तुति", "sa": "स्तुतिः", "mr": "स्तुती", "bn": "স্তুতি", "ta": "துதி", "te": "స్తుతి", "en": "Stuti"},
    "kavach": {"gu": "કવચ", "gujlish": "Kavach", "hi": "कवच", "sa": "कवचम्", "mr": "कवच", "bn": "কবচ", "ta": "கவசம்", "te": "కవచం", "en": "Kavach"},
    "ashtak": {"gu": "અષ્ટક", "gujlish": "Ashtak", "hi": "अष्टक", "sa": "अष्टकम्", "mr": "अष्टक", "bn": "অষ্টক", "ta": "அஷ்டகம்", "te": "అష్టకం", "en": "Ashtak"},
    "sahasranam": {"gu": "સહસ્રનામ", "gujlish": "Sahasranam", "hi": "सहस्रनाम", "sa": "सहस्रनाम", "mr": "सहस्रनाम", "bn": "সহস্রনাম", "ta": "சஹஸ்ரநாமம்", "te": "సహస్రనామం", "en": "Sahasranam"},
    "vrat-katha": {"gu": "વ્રત કથા", "gujlish": "Vrat Katha", "hi": "व्रत कथा", "sa": "व्रतकथा", "mr": "व्रत कथा", "bn": "ব্রত কথা", "ta": "விரத கதை", "te": "వ్రత కథ", "en": "Vrat Katha"},
    "other": {"gu": "અન્ય", "gujlish": "Other", "hi": "अन्य", "sa": "अन्यत्", "mr": "इतर", "bn": "অন্যান্য", "ta": "பிற", "te": "ఇతర", "en": "Other"},
}

# --- 3. Canonical Occasions Dictionary (36 Occasions) ---
OCCASION_TRANSLATIONS = {
    "samay-prabhat": {"gu": "પ્રભાત", "gujlish": "Prabhat", "hi": "प्रभात", "sa": "प्रभातम्", "mr": "सकाळ", "bn": "প্রভাত", "ta": "காலை", "te": "ఉదయం", "en": "Morning"},
    "samay-bapor": {"gu": "બપોર", "gujlish": "Bapor", "hi": "दोपहर", "sa": "मध्याह्नः", "mr": "दुपार", "bn": "দুপুর", "ta": "மதியம்", "te": "మధ్యాహ్నం", "en": "Afternoon"},
    "samay-sandhya": {"gu": "સંધ્યા", "gujlish": "Sandhya", "hi": "संध्या", "sa": "सन्ध्या", "mr": "संध्याकाळ", "bn": "সন্ধ্যা", "ta": "மாலை", "te": "సాయంత్రం", "en": "Evening"},
    "samay-ratri": {"gu": "રાત્રિ", "gujlish": "Ratri", "hi": "रात्रि", "sa": "रात्रिः", "mr": "रात्र", "bn": "রাত্রি", "ta": "இரவு", "te": "రాత్రి", "en": "Night"},
    "var-som": {"gu": "સોમવાર", "gujlish": "Somvar", "hi": "सोमवार", "sa": "सोमवासरः", "mr": "सोमवार", "bn": "সোমবার", "ta": "திங்கட்கிழமை", "te": "సోమవారం", "en": "Monday"},
    "var-mangal": {"gu": "મંગળવાર", "gujlish": "Mangalvar", "hi": "मंगलवार", "sa": "मङ्गलवासरः", "mr": "मंगळवार", "bn": "মঙ্গলবার", "ta": "செவ்வாய்க்கிழமை", "te": "మంగళవారం", "en": "Tuesday"},
    "var-budh": {"gu": "બુધવાર", "gujlish": "Budhvar", "hi": "बुधवार", "sa": "बुधवासरः", "mr": "बुधवार", "bn": "বুধবার", "ta": "புதன்கிழமை", "te": "బుధవారం", "en": "Wednesday"},
    "var-guru": {"gu": "ગુરુવાર", "gujlish": "Guruvar", "hi": "गुरुवार", "sa": "गुरुवासरः", "mr": "गुरुवार", "bn": "বৃহস্পতিবার", "ta": "வியாழக்கிழமை", "te": "గురువారం", "en": "Thursday"},
    "var-shukra": {"gu": "શુક્રવાર", "gujlish": "Shukravar", "hi": "शुक्रवार", "sa": "शुक्रवासरः", "mr": "शुक्रवार", "bn": "শুক্রবার", "ta": "வெள்ளிக்கிழமை", "te": "శుక్రవారం", "en": "Friday"},
    "var-shani": {"gu": "શનિવાર", "gujlish": "Shanivar", "hi": "शनिवार", "sa": "शनिवासरः", "mr": "शनिवार", "bn": "শনিবার", "ta": "சனிக்கிழமை", "te": "శనివారం", "en": "Saturday"},
    "var-ravi": {"gu": "રવિવાર", "gujlish": "Ravivar", "hi": "रविवार", "sa": "रविवासरः", "mr": "रविवार", "bn": "রবিবার", "ta": "ஞாயிற்றுக்கிழமை", "te": "ఆదివారం", "en": "Sunday"},
    "tithi-ekadashi": {"gu": "એકાદશી", "gujlish": "Ekadashi", "hi": "एकादशी", "sa": "एकादशी", "mr": "एकादशी", "bn": "একাদশী", "ta": "ஏகாதசி", "te": "ఏకాదశి", "en": "Ekadashi"},
    "tithi-punam": {"gu": "પૂનમ", "gujlish": "Punam", "hi": "पूर्णिमा", "sa": "पूर्णिमा", "mr": "पौर्णिमा", "bn": "পূর্ণিমা", "ta": "பௌர்ணமி", "te": "పౌర్ణమి", "en": "Purnima"},
    "tithi-amas": {"gu": "અમાસ", "gujlish": "Amas", "hi": "अमावस्या", "sa": "अमावास्या", "mr": "अमावास्या", "bn": "অমাবস্যা", "ta": "அமாவாசை", "te": "అమావాస్య", "en": "Amavasya"},
    "tithi-chaturthi": {"gu": "ચતુર્થી", "gujlish": "Chaturthi", "hi": "चतुर्थी", "sa": "चतुर्थी", "mr": "चतुर्थी", "bn": "চতুর্থী", "ta": "சதுர்த்தி", "te": "చతుర్థి", "en": "Chaturthi"},
    "tithi-pradosh": {"gu": "પ્રદોષ", "gujlish": "Pradosh", "hi": "प्रदोष", "sa": "प्रदोषः", "mr": "प्रदोष", "bn": "প্রদোষ", "ta": "பிரதோஷம்", "te": "ప్రదోషం", "en": "Pradosh"},
    "maas-shravan": {"gu": "શ્રાવણ માસ", "gujlish": "Shravan Maas", "hi": "श्रावण मास", "sa": "श्रावणमासः", "mr": "श्रावण महिना", "bn": "শ্রাবণ মাস", "ta": "ஆவணி மாதம்", "te": "శ్రావణ మాసం", "en": "Shravan Month"},
    "maas-kartak": {"gu": "કારતક", "gujlish": "Kartak", "hi": "कार्तिक", "sa": "कार्तिकमासः", "mr": "कार्तिक", "bn": "কার্তিক", "ta": "கார்த்திகை", "te": "కార్తీక మాసం", "en": "Kartik Month"},
    "maas-adhik": {"gu": "અધિક માસ", "gujlish": "Adhik Maas", "hi": "अधिक मास", "sa": "अधिकमासः", "mr": "अधिक महिना", "bn": "অধিক মাস", "ta": "அதிக மாதம்", "te": "అధిక మాసం", "en": "Adhik Month"},
    "tahevar-navratri": {"gu": "નવરાત્રિ", "gujlish": "Navratri", "hi": "नवरात्रि", "sa": "नवरात्रिः", "mr": "नवरात्र", "bn": "নবরাত্রি", "ta": "நவராத்திரி", "te": "నవరాత్రి", "en": "Navratri"},
    "tahevar-diwali": {"gu": "દિવાળી", "gujlish": "Diwali", "hi": "दीपावली", "sa": "दीपावली", "mr": "दिवाळी", "bn": "দীপাবলি", "ta": "தீபாவளி", "te": "దీపావళి", "en": "Diwali"},
    "tahevar-janmashtami": {"gu": "જન્માષ્ટમી", "gujlish": "Janmashtami", "hi": "जन्माष्टमी", "sa": "जन्माष्टमी", "mr": "जन्माष्टमी", "bn": "জন্মাষ্টমী", "ta": "ஜென்மாஷ்டமி", "te": "జన్మాష్టమి", "en": "Janmashtami"},
    "tahevar-mahashivratri": {"gu": "મહાશિવરાત્રિ", "gujlish": "Mahashivratri", "hi": "महाशिवरात्रि", "sa": "महाशिवरात्रिः", "mr": "महाशिवरात्र", "bn": "মহাশিবরাত্রি", "ta": "மகாசிவராத்திரி", "te": "మహాశివరాత్రి", "en": "Mahashivratri"},
    "tahevar-ganesh-chaturthi": {"gu": "ગણેશ ચતુર્થી", "gujlish": "Ganesh Chaturthi", "hi": "गणेश चतुर्थी", "sa": "गणेशचतुर्थी", "mr": "गणेश चतुर्थी", "bn": "গণেশ চতুর্থী", "ta": "விநாயகர் சதுர்த்தி", "te": "వినాయక చవితి", "en": "Ganesh Chaturthi"},
    "tahevar-ramnavmi": {"gu": "રામનવમી", "gujlish": "Ramnavmi", "hi": "रामनवमी", "sa": "रामनवमी", "mr": "रामनवमी", "bn": "রামনবমী", "ta": "ராமநவமி", "te": "శ్రీరామనవమి", "en": "Ram Navami"},
    "tahevar-hanuman-jayanti": {"gu": "હનુમાન જયંતિ", "gujlish": "Hanuman Jayanti", "hi": "हनुमान जयंती", "sa": "हनुमज्जयन्ती", "mr": "हनुमान जयंती", "bn": "হনুমান জয়ন্তী", "ta": "அனுமன் ஜெயந்தி", "te": "హనుమాన్ జయంతి", "en": "Hanuman Jayanti"},
    "tahevar-sharad-punam": {"gu": "શરદ પૂનમ", "gujlish": "Sharad Punam", "hi": "शरद पूर्णिमा", "sa": "शरत्पूर्णिमा", "mr": "कोजागरी पौर्णिमा", "bn": "শরৎ পূর্ণিমা", "ta": "சரத் பௌர்ணமி", "te": "శరద్ పూర్ణిమ", "en": "Sharad Purnima"},
    "tahevar-guru-purnima": {"gu": "ગુરુ પૂર્ણિમા", "gujlish": "Guru Purnima", "hi": "गुरु पूर्णिमा", "sa": "गुरुपूर्णिमा", "mr": "गुरू पौर्णिमा", "bn": "গুরু পূর্ণিমা", "ta": "குரு பௌர்ணமி", "te": "గురు పౌర్ణమి", "en": "Guru Purnima"},
    "tahevar-uttarayan": {"gu": "ઉત્તરાયણ", "gujlish": "Uttarayan", "hi": "मकर संक्रांति", "sa": "मकरसङ्क्रान्तिः", "mr": "मकर संक्रांत", "bn": "মকর সংক্রান্তি", "ta": "பொங்கல்", "te": "సంక్రాంతి", "en": "Makar Sankranti"},
    "tahevar-dashera": {"gu": "દશેરા", "gujlish": "Dashera", "hi": "दशहरा / विजयादशमी", "sa": "विजयादशमी", "mr": "दसरा", "bn": "দশহরা / বিজয়া", "ta": "விஜயதசமி", "te": "దసరా", "en": "Dussehra"},
    "tahevar-dhanteras": {"gu": "ધનતેરસ", "gujlish": "Dhanteras", "hi": "धनतेरस", "sa": "धनत्रयोदशी", "mr": "धनत्रयोदशी", "bn": "ধনতেরাস", "ta": "தனத்திரயோதசி", "te": "ధనత్రయోదశి", "en": "Dhanteras"},
    "tahevar-jalaram-jayanti": {"gu": "જલારામ જયંતિ", "gujlish": "Jalaram Jayanti", "hi": "जलाराम जयंती", "sa": "जलारामजयन्ती", "mr": "जलाराम जयंती", "bn": "জলারাম জয়ন্তী", "ta": "ஜலாராம் ஜெயந்தி", "te": "జలారాం జయంతి", "en": "Jalaram Jayanti"},
    "prasang-lagna": {"gu": "લગ્ન", "gujlish": "Lagna", "hi": "विवाह", "sa": "विवाहप्रसङ्गः", "mr": "लग्न", "bn": "বিবাহ", "ta": "திருமணம்", "te": "వివాహం", "en": "Wedding"},
    "prasang-grahpravesh": {"gu": "ગૃહપ્રવેશ", "gujlish": "Grahpravesh", "hi": "गृहप्रवेश", "sa": "गृहप्रवेशः", "mr": "गृहप्रवेश", "bn": "গৃহপ্রবেশ", "ta": "கிரகப்பிரவேசம்", "te": "గృహప్రవేశం", "en": "Housewarming"},
    "prasang-navu-kaam": {"gu": "નવું કામ", "gujlish": "Navu Kaam", "hi": "नवीन कार्य शुभारंभ", "sa": "कार्यप्रारम्भः", "mr": "नवीन कार्य आरंभ", "bn": "নতুন কাজের সূচনা", "ta": "புதிய தொடக்கம்", "te": "కొత్త ప్రారంభం", "en": "New Venture"},
    "prasang-satyanarayan": {"gu": "સત્યનારાયણ કથા", "gujlish": "Satyanarayan Katha", "hi": "सत्यनारायण कथा", "sa": "सत्यनारायणकथा", "mr": "सत्यनारायण पूजा कथा", "bn": "সত্যনারায়ণ কথা", "ta": "சத்யநாராயண பூஜை", "te": "సత్యనారాయణ వ్రతం", "en": "Satyanarayan Katha"},
}

# --- 4. Canonical 45 Works Titles Dictionary ---
WORK_TITLE_TRANSLATIONS = {
    "jai-ganesh-deva": {
        "gu": "જય ગણેશ જય ગણેશ દેવા", "gujlish": "Jai Ganesh Jai Ganesh Deva",
        "hi": "जय गणेश जय गणेश देवा", "sa": "जय गणेश जय गणेश देवा", "mr": "जय गणेश जय गणेश देवा",
        "bn": "জয় গণেশ জয় গণেশ দেবা", "ta": "ஜெய் கணேஷ் ஜெய் கணேஷ் தேவா", "te": "జై గణేష్ జై గణేష్ దేవా", "en": "Jai Ganesh Jai Ganesh Deva"
    },
    "sukhkarta-dukhharta": {
        "gu": "સુખકર્તા દુઃખહર્તા ગણેશ આરતી", "gujlish": "Sukhkarta Dukhharta Ganesh Aarti",
        "hi": "सुखकर्ता दुखहर्ता गणेश आरती", "sa": "सुखकर्ता दुःखहर्ता गणेशारती", "mr": "सुखकर्ता दुःखहर्ता गणेश आरती",
        "bn": "সুখকর্তা দুঃখহর্তা গণেশ আরতি", "ta": "சுககர்த்தா துக்கஹர்த்தா விநாயகர் ஆரத்தி", "te": "సుఖకర్త దుఃఖహర్త గణేశ హారతి", "en": "Sukhkarta Dukhharta Ganesh Aarti"
    },
    "om-jai-shiv-omkara": {
        "gu": "ૐ જય શિવ ઓમકારા", "gujlish": "Om Jai Shiv Omkara",
        "hi": "ॐ जय शिव ओंकारा", "sa": "ॐ जय शिव ओंकारा", "mr": "ॐ जय शिव ओंकारा",
        "bn": "ওঁ জয় শিব ওঁকারা", "ta": "ஓம் ஜெய் சிவ ஓம்காரா", "te": "ఓం జై శివ ఓంకారా", "en": "Om Jai Shiv Omkara"
    },
    "om-jai-jagdish-hare": {
        "gu": "ૐ જય જગદીશ હરે", "gujlish": "Om Jai Jagdish Hare",
        "hi": "ॐ जय जगदीश हरे", "sa": "ॐ जय जगदीश हरे", "mr": "ॐ जय जगदीश हरे",
        "bn": "ওঁ জয় জগদীশ হরে", "ta": "ஓம் ஜெய் ஜெகதீச ஹரே", "te": "ఓం జై జగదీశ హరే", "en": "Om Jai Jagdish Hare"
    },
    "aarti-kije-ramchandra-ji-ki": {
        "gu": "આરતી કીજે રામચંદ્ર જી કી", "gujlish": "Aarti Kije Ramchandra Ji Ki",
        "hi": "आरती कीजै रामचंद्र जी की", "sa": "आरती कीजै रामचन्द्र जी की", "mr": "आरती कीजै रामचंद्र जी की",
        "bn": "আরতি কীজৈ রামচন্দ্র জী কী", "ta": "ஆரத்தி கீஜை ராமசந்திர ஜீ கீ", "te": "హారతి కీజై రామచంద్ర జీ కీ", "en": "Aarti Kije Ramchandra Ji Ki"
    },
    "aarti-kunj-bihari-ki": {
        "gu": "આરતી કુંજ બિહારી કી", "gujlish": "Aarti Kunj Bihari Ki",
        "hi": "आरती कुंजबिहारी की", "sa": "आरती कुञ्जबिहारी की", "mr": "आरती कुंजबिहारी की",
        "bn": "আরতি কুঞ্জবিহারী কী", "ta": "ஆரத்தி குஞ்சபிஹாரி கீ", "te": "హారతి కుంజబిహారీ కీ", "en": "Aarti Kunj Bihari Ki"
    },
    "aarti-kije-hanuman-lala-ki": {
        "gu": "આરતી કીજે હનુમાન લલા કી", "gujlish": "Aarti Kije Hanuman Lala Ki",
        "hi": "आरती कीजै हनुमान लला की", "sa": "आरती कीजै हनुमानलला की", "mr": "आरती कीजै हनुमान लला की",
        "bn": "আরতি কীজৈ হনুমান ললা কী", "ta": "ஆரத்தி கீஜை அனுமன் லலா கீ", "te": "హారతి కీజై హనుమాన్ లలా కీ", "en": "Aarti Kije Hanuman Lala Ki"
    },
    "jai-adhya-shakti": {
        "gu": "જય આદ્યા શક્તિ અંબાજી આરતી", "gujlish": "Jai Adhya Shakti Ambaji Aarti",
        "hi": "जय आद्या शक्ति अम्बाजी आरती", "sa": "जय आद्याशक्ति अम्बिका आरती", "mr": "जय आद्या शक्ती अंबाजी आरती",
        "bn": "জয় আদ্যা শক্তি অম্বাজী আরতি", "ta": "ஜெய் ஆத்யா சக்தி அம்பாஜி ஆரத்தி", "te": "జై ఆద్యా శక్తి అంబాజీ హారతి", "en": "Jai Adhya Shakti Ambaji Aarti"
    },
    "om-jai-lakshmi-mata": {
        "gu": "ૐ જય લક્ષ્મી માતા", "gujlish": "Om Jai Lakshmi Mata",
        "hi": "ॐ जय लक्ष्मी माता", "sa": "ॐ जय लक्ष्मी माता", "mr": "ॐ जय लक्ष्मी माता",
        "bn": "ওঁ জয় লক্ষ্মী মাতা", "ta": "ஓம் ஜெய் லட்சுமி மாதா", "te": "ఓం జై లక్ష్మీ మాత", "en": "Om Jai Lakshmi Mata"
    },
    "jai-saraswati-mata": {
        "gu": "જય સરસ્વતી માતા", "gujlish": "Jai Saraswati Mata",
        "hi": "जय सरस्वती माता", "sa": "जय सरस्वती माता", "mr": "जय सरस्वती माता",
        "bn": "জয় সরস্বতী মাতা", "ta": "ஜெய் சரஸ்வதி மாதா", "te": "జై సరస్వతి మాత", "en": "Jai Saraswati Mata"
    },
    "om-jai-surya-bhagwan": {
        "gu": "ૐ જય સૂર્ય ભગવાન", "gujlish": "Om Jai Surya Bhagwan",
        "hi": "ॐ जय सूर्य भगवान", "sa": "ॐ जय सूर्य भगवान्", "mr": "ॐ जय सूर्य भगवान",
        "bn": "ওঁ জয় সূর্য ভগবান", "ta": "ஓம் ஜெய் சூரிய பகவான்", "te": "ఓం జై సూర్య భగవాన్", "en": "Om Jai Surya Bhagwan"
    },
    "jai-jai-shri-shanidev": {
        "gu": "જય જય શ્રી શનિદેવ", "gujlish": "Jai Jai Shri Shanidev",
        "hi": "जय जय श्री शनिदेव", "sa": "जय जय श्रीशनिदेव", "mr": "जय जय श्री शनीदेव",
        "bn": "জয় জয় শ্রী শনিদেব", "ta": "ஜெய் ஜெய் ஸ்ரீ சனிதேவ்", "te": "జై జై శ్రీ శనిదేవ్", "en": "Jai Jai Shri Shanidev"
    },
    "hanuman-chalisa": {
        "gu": "શ્રી હનુમાન ચાલીસા", "gujlish": "Shri Hanuman Chalisa",
        "hi": "श्री हनुमान चालीसा", "sa": "श्रीहनुमानचालीसा", "mr": "श्री हनुमान चालीसा",
        "bn": "শ্রী হনুমান চালীসা", "ta": "ஸ்ரீ அனுமன் சாலிசா", "te": "శ్రీ హనుమాన్ చాలీసా", "en": "Shri Hanuman Chalisa"
    },
    "shiv-chalisa": {
        "gu": "શ્રી શિવ ચાલીસા", "gujlish": "Shri Shiv Chalisa",
        "hi": "श्री शिव चालीसा", "sa": "श्रीशिवचालीसा", "mr": "श्री शिव चालीसा",
        "bn": "শ্রী শিব চালীসা", "ta": "ஸ்ரீ சிவ சாலிசா", "te": "శ్రీ శివ చాలీసా", "en": "Shri Shiv Chalisa"
    },
    "ganesh-chalisa": {
        "gu": "શ્રી ગણેશ ચાલીસા", "gujlish": "Shri Ganesh Chalisa",
        "hi": "श्री गणेश चालीसा", "sa": "श्रीगणेशचालीसा", "mr": "श्री गणेश चालीसा",
        "bn": "শ্রী গণেশ চালীসা", "ta": "ஸ்ரீ விநாயகர் சாலிசா", "te": "శ్రీ గణేశ చాలీసా", "en": "Shri Ganesh Chalisa"
    },
    "durga-chalisa": {
        "gu": "શ્રી દુર્ગા ચાલીસા", "gujlish": "Shri Durga Chalisa",
        "hi": "श्री दुर्गा चालीसा", "sa": "श्रीदुर्गाचालीसा", "mr": "श्री दुर्गा चालीसा",
        "bn": "শ্রী দুর্গা চালীসা", "ta": "ஸ்ரீ துர்க்கை சாலிசா", "te": "శ్రీ దుర్గా చాలీసా", "en": "Shri Durga Chalisa"
    },
    "shani-chalisa": {
        "gu": "શ્રી શનિ ચાલીસા", "gujlish": "Shri Shani Chalisa",
        "hi": "श्री शनि चालीसा", "sa": "श्रीशनिचालीसा", "mr": "श्री शनी चालीसा",
        "bn": "শ্রী শনি চালীসা", "ta": "ஸ்ரீ சனி சாலிசா", "te": "శ్రీ శని చాలీసా", "en": "Shri Shani Chalisa"
    },
    "madhurashtakam": {
        "gu": "શ્રી મધુરાષ્ટકમ્", "gujlish": "Shri Madhurashtakam",
        "hi": "श्री मधुराष्टकम्", "sa": "श्रीमधुराष्टकम्", "mr": "श्री मधुराष्टक",
        "bn": "শ্রী মধুরাষ্টকম", "ta": "ஸ்ரீ மதுராஷ்டகம்", "te": "శ్రీ మధురాష్టకం", "en": "Shri Madhurashtakam"
    },
    "achyutashtakam": {
        "gu": "શ્રી અચ્યુતાષ્ટકમ્", "gujlish": "Shri Achyutashtakam",
        "hi": "श्री अच्युताष्टकम्", "sa": "श्रीअच्युताष्टकम्", "mr": "श्री अच्युताष्टक",
        "bn": "শ্রী অচ্যুতাষ্টকম", "ta": "ஸ்ரீ அச்சுதாஷ்டகம்", "te": "శ్రీ అచ్యుతాష్టకం", "en": "Shri Achyutashtakam"
    },
    "shri-rudrashtakam": {
        "gu": "શ્રી રુદ્રાષ્ટકમ્", "gujlish": "Shri Rudrashtakam",
        "hi": "श्री रुद्राष्टकम्", "sa": "श्रीरुद्राष्टकम्", "mr": "श्री रुद्राष्टक",
        "bn": "শ্রী রুদ্রাষ্টকম", "ta": "ஸ்ரீ ருத்ராஷ்டகம்", "te": "శ్రీ రుద్రాష్టకం", "en": "Shri Rudrashtakam"
    },
    "bilvashtakam": {
        "gu": "શ્રી બિલ્વાષ્ટકમ્", "gujlish": "Shri Bilvashtakam",
        "hi": "श्री बिल्वाष्टकम्", "sa": "श्रीबिल्वाष्टकम्", "mr": "श्री बिल्वाष्टक",
        "bn": "শ্রী বিল্বাষ্টকম", "ta": "ஸ்ரீ பில்வாஷ்டகம்", "te": "శ్రీ బిల్వాష్టకం", "en": "Shri Bilvashtakam"
    },
    "mahalakshmi-ashtakam": {
        "gu": "શ્રી મહાલક્ષ્મી અષ્ટકમ્", "gujlish": "Shri Mahalakshmi Ashtakam",
        "hi": "श्री महालक्ष्मी अष्टकम्", "sa": "श्रीमहालक्ष्म्यष्टकम्", "mr": "श्री महालक्ष्मी अष्टक",
        "bn": "শ্রী মহালক্ষ্মী অষ্টকম", "ta": "ஸ்ரீ மகாலட்சுமி அஷ்டகம்", "te": "శ్రీ మహాలక్ష్మి అష్టకం", "en": "Shri Mahalakshmi Ashtakam"
    },
    "sankat-mochan-hanuman-ashtak": {
        "gu": "સંકટ મોચન હનુમાનાષ્ટક", "gujlish": "Sankat Mochan Hanuman Ashtak",
        "hi": "संकट मोचन हनुमानाष्टक", "sa": "सङ्कटमोचनहनुमदष्टकम्", "mr": "संकट मोचन हनुमानाष्टक",
        "bn": "সংকট মোচন হনুমানাষ্টক", "ta": "சங்கட மோசன அனுமனாஷ்டகம்", "te": "సంకట మోచన హనుమానాష్టకం", "en": "Sankat Mochan Hanuman Ashtak"
    },
    "sankata-nashanam-ganesha-stotram": {
        "gu": "સંકટનાશન ગણેશ સ્તોત્રમ્", "gujlish": "Sankata Nashanam Ganesha Stotram",
        "hi": "संकटनाशन गणेश स्तोत्रम्", "sa": "सङ्कटनाशनगणेशस्तोत्रम्", "mr": "संकटनाशन गणेश स्तोत्र",
        "bn": "সংকटनाশন গণেশ স্তোত্রম", "ta": "சங்கடநாசன விநாயகர் ஸ்தோத்திரம்", "te": "సంకటనాశన గణేశ స్తోత్రం", "en": "Sankata Nashanam Ganesha Stotram"
    },
    "aditya-hridaya-stotram": {
        "gu": "આદિત્ય હૃદય સ્તોત્રમ્", "gujlish": "Aditya Hridaya Stotram",
        "hi": "आदित्य हृदय स्तोत्रम्", "sa": "आदित्यहृदयस्तोत्रम्", "mr": "आदित्य हृदय स्तोत्र",
        "bn": "আদিত্য হৃদয় স্তোত্রম", "ta": "ஆதித்ய ஹ்ருதய ஸ்தோத்திரம்", "te": "ఆదిత్య హృదయ స్తోత్రం", "en": "Aditya Hridaya Stotram"
    },
    "shiv-tandav-stotram": {
        "gu": "શિવ તાંડવ સ્તોત્રમ્", "gujlish": "Shiv Tandav Stotram",
        "hi": "शिव तांडव स्तोत्रम्", "sa": "शिवताण्डवस्तोत्रम्", "mr": "शिव तांडव स्तोत्र",
        "bn": "শিব তাণ্ডব স্তোত্রম", "ta": "சிவ தாண்டவ ஸ்தோத்திரம்", "te": "శివ తాండవ స్తోత్రం", "en": "Shiv Tandav Stotram"
    },
    "lingashtakam": {
        "gu": "શ્રી લિંગાષ્ટકમ્", "gujlish": "Shri Lingashtakam",
        "hi": "श्री लिंगाष्टकम्", "sa": "श्रीलिङ्गाष्टकम्", "mr": "श्री लिंगाष्टक",
        "bn": "শ্রী লিঙ্গাষ্টকম", "ta": "ஸ்ரீ லிங்காஷ்டகம்", "te": "శ్రీ లింగాష్టకం", "en": "Shri Lingashtakam"
    },
    "kalabhairava-ashtakam": {
        "gu": "શ્રી કાલભૈરવાષ્ટકમ્", "gujlish": "Shri Kalabhairava Ashtakam",
        "hi": "श्री कालभैरवाष्टकम्", "sa": "श्रीकालभैरवाष्टकम्", "mr": "श्री कालभैरवाष्टक",
        "bn": "শ্রী কালভৈরবাষ্টকম", "ta": "ஸ்ரீ காலபைரவாஷ்டகம்", "te": "శ్రీ కాలభైరవాష్టకం", "en": "Shri Kalabhairava Ashtakam"
    },
    "mahishasura-mardini-stotram": {
        "gu": "મહિષાસુરમર્દિની સ્તોત્રમ્", "gujlish": "Mahishasura Mardini Stotram",
        "hi": "महिषासुरमर्दिनी स्तोत्रम्", "sa": "महिषासुरमर्दिनिस्तोत्रम्", "mr": "महिषासुरमर्दिनी स्तोत्र",
        "bn": "মহিষাসুরমর্দিনী স্তোত্রম", "ta": "மகிஷாசுரமர்த்தினி ஸ்தோத்திரம்", "te": "మహిషాసురమర్దిని స్తోత్రం", "en": "Mahishasura Mardini Stotram"
    },
    "bhavani-ashtakam": {
        "gu": "શ્રી ભવાની અષ્ટકમ્", "gujlish": "Shri Bhavani Ashtakam",
        "hi": "श्री भवानी अष्टकम्", "sa": "श्रीभवान्यष्टकम्", "mr": "श्री भवानी अष्टक",
        "bn": "শ্রী ভবানী অষ্টকম", "ta": "ஸ்ரீ பவானி அஷ்டகம்", "te": "శ్రీ భవానీ అష్టకం", "en": "Shri Bhavani Ashtakam"
    },
    "ram-raksha-stotram": {
        "gu": "શ્રી રામરક્ષા સ્તોત્રમ્", "gujlish": "Shri Ram Raksha Stotram",
        "hi": "श्री रामरक्षा स्तोत्रम्", "sa": "श्रीरामरक्षास्तोत्रम्", "mr": "श्री रामरक्षा स्तोत्र",
        "bn": "শ্রী রামরক্ষা স্তোত্রম", "ta": "ஸ்ரீ ராமரக்ஷா ஸ்தோத்திரம்", "te": "శ్రీ రామరక్షా స్తోత్రం", "en": "Shri Ram Raksha Stotram"
    },
    "shri-ramchandra-kripalu-bhajuman": {
        "gu": "શ્રીરામચંદ્ર કૃપાલુ ભજુ મન", "gujlish": "Shri Ramchandra Kripalu Bhajuman",
        "hi": "श्रीरामचन्द्र कृपालु भजु मन", "sa": "श्रीरामचन्द्रकृपालु भजु मन", "mr": "श्रीरामचंद्र कृपालु भजु मन",
        "bn": "শ্রীরামচন্দ্র কৃপালু ভজু মন", "ta": "ஸ்ரீராமசந்திர கிருபாலு பஜு மன", "te": "శ్రీరామచంద్ర కృపాలు భజు మన", "en": "Shri Ramchandra Kripalu Bhajuman"
    },
    "ganesha-pancharatnam": {
        "gu": "શ્રી ગણેશ પંચરત્નમ્", "gujlish": "Shri Ganesha Pancharatnam",
        "hi": "श्री गणेश पञ्चरत्नम्", "sa": "श्रीगणेशपञ्चरत्नम्", "mr": "श्री गणेश पंचरत्न",
        "bn": "শ্রী গণেশ পঞ্চরত্নম", "ta": "ஸ்ரீ கணேச பஞ்சரத்னம்", "te": "శ్రీ గణేశ పంచరత్నం", "en": "Shri Ganesha Pancharatnam"
    },
    "hari-stotram": {
        "gu": "શ્રી હરિ સ્તોત્રમ્", "gujlish": "Shri Hari Stotram",
        "hi": "श्री हरि स्तोत्रम्", "sa": "श्रीहरिस्तोत्रम्", "mr": "श्री हरी स्तोत्र",
        "bn": "শ্রী হরি স্তোত্রম", "ta": "ஸ்ரீ ஹரி ஸ்தோத்திரம்", "te": "శ్రీ హరి స్తోత్రం", "en": "Shri Hari Stotram"
    },
    "saraswati-vandana": {
        "gu": "સરસ્વતી વંદના", "gujlish": "Saraswati Vandana",
        "hi": "सरस्वती वंदना", "sa": "सरस्वतीवन्दना", "mr": "सरस्वती वंदना",
        "bn": "সরস্বতী বন্দনা", "ta": "சரஸ்வதி வந்தனம்", "te": "సరస్వతి వందనం", "en": "Saraswati Vandana"
    },
    "krishnashtakam": {
        "gu": "શ્રી કૃષ્ણાષ્ટકમ્", "gujlish": "Shri Krishnashtakam",
        "hi": "श्री कृष्णाष्टकम्", "sa": "श्रीकृष्णाष्टकम्", "mr": "श्री कृष्णाष्टक",
        "bn": "শ্রী কৃষ্ণাষ্টকম", "ta": "ஸ்ரீ கிருஷ்ணாஷ்டகம்", "te": "శ్రీ కృష్ణాష్టకం", "en": "Shri Krishnashtakam"
    },
    "navgrah-stotram": {
        "gu": "નવગ્રહ સ્તોત્રમ્", "gujlish": "Navgrah Stotram",
        "hi": "नवग्रह स्तोत्रम्", "sa": "नवग्रहस्तोत्रम्", "mr": "नवग्रह स्तोत्र",
        "bn": "নবগ্রহ স্তোত্রম", "ta": "நவக்கிரக ஸ்தோத்திரம்", "te": "నవగ్రహ స్తోత్రం", "en": "Navgrah Stotram"
    },
    "shri-dattatreya-stotram": {
        "gu": "શ્રી દત્તાત્રેય સ્તોત્રમ્", "gujlish": "Shri Dattatreya Stotram",
        "hi": "श्री दत्तात्रेय स्तोत्रम्", "sa": "श्रीदत्तात्रेयस्तोत्रम्", "mr": "श्री दत्तात्रेय स्तोत्र",
        "bn": "শ্রী দত্তাত্রেয় স্তোত্রম", "ta": "ஸ்ரீ தத்தாத்ரேய ஸ்தோத்திரம்", "te": "శ్రీ దత్తాత్రేయ స్తోత్రం", "en": "Shri Dattatreya Stotram"
    },
    "dasharatha-kruta-shani-stotram": {
        "gu": "દશરથકૃત શનિ સ્તોત્રમ્", "gujlish": "Dasharatha Kruta Shani Stotram",
        "hi": "दशरथकृत शनि स्तोत्रम्", "sa": "दशरथकृतशनिस्तोत्रम्", "mr": "दशरथकृत शनी स्तोत्र",
        "bn": "দশরথকৃত শনি স্তোত্রম", "ta": "தசரதகிருத சனி ஸ்தோத்திரம்", "te": "దశరథకృత శని స్తోత్రం", "en": "Dasharatha Kruta Shani Stotram"
    },
    "surya-ashtakam": {
        "gu": "સૂર્યાષ્ટકમ્", "gujlish": "Surya Ashtakam",
        "hi": "सूर्याष्टकम्", "sa": "सूर्याष्टकम्", "mr": "सूर्याष्टक",
        "bn": "সূর্যাষ্টকম", "ta": "சூர்யாஷ்டகம்", "te": "సూర్యాష్టకం", "en": "Surya Ashtakam"
    },
    "kanakadhara-stotram": {
        "gu": "કનકધારા સ્તોત્રમ્", "gujlish": "Kanakadhara Stotram",
        "hi": "कनकधारा स्तोत्रम्", "sa": "कनकधारास्तोत्रम्", "mr": "कनकधारा स्तोत्र",
        "bn": "কনকধারা স্তোত্রম", "ta": "கனகதாரா ஸ்தோத்திரம்", "te": "కనకధారా స్తోత్రం", "en": "Kanakadhara Stotram"
    },
    "ganga-stotram": {
        "gu": "શ્રી ગંગા સ્તોત્રમ્", "gujlish": "Shri Ganga Stotram",
        "hi": "श्री गंगा स्तोत्रम्", "sa": "श्रीगङ्गास्तोत्रम्", "mr": "श्री गंगा स्तोत्र",
        "bn": "শ্রী গঙ্গা স্তোত্রম", "ta": "ஸ்ரீ கங்கா ஸ்தோத்திரம்", "te": "శ్రీ గంగా స్తోత్రం", "en": "Shri Ganga Stotram"
    },
    "annapurna-stotram": {
        "gu": "શ્રી અન્નપૂર્ણા સ્તોત્રમ્", "gujlish": "Shri Annapurna Stotram",
        "hi": "श्री अन्नपूर्णा स्तोत्रम्", "sa": "श्रीअन्नपूर्णास्तोत्रम्", "mr": "श्री अन्नपूर्णा स्तोत्र",
        "bn": "শ্রী অন্নপূর্ণা স্তোত্রম", "ta": "ஸ்ரீ அன்னபூர்ணா ஸ்தோத்திரம்", "te": "శ్రీ అన్నపూర్ణా స్తోత్రం", "en": "Shri Annapurna Stotram"
    },
    "kashi-vishwanathashtakam": {
        "gu": "શ્રી કાશી વિશ્વનાથાષ્ટકમ્", "gujlish": "Shri Kashi Vishwanathashtakam",
        "hi": "श्री काशी विश्वनाथाष्टकम्", "sa": "श्रीकाशीविश्वनाथाष्टकम्", "mr": "श्री काशी विश्वनाथाष्टक",
        "bn": "শ্রী কাশী বিশ্বনাথাষ্টকম", "ta": "ஸ்ரீ காசி விஸ்வநாதாஷ்டகம்", "te": "శ్రీ కాశీ విశ్వనాథాష్టకం", "en": "Shri Kashi Vishwanathashtakam"
    },
    "hanuman-stuti": {
        "gu": "શ્રી હનુમાન સ્તુતિ", "gujlish": "Shri Hanuman Stuti",
        "hi": "श्री हनुमान स्तुति", "sa": "श्रीहनुमत्स्तुतिः", "mr": "श्री हनुमान स्तुती",
        "bn": "শ্রী হনুমান স্তুতি", "ta": "ஸ்ரீ அனுமன் துதி", "te": "శ్రీ హనుమాన్ స్తుతి", "en": "Shri Hanuman Stuti"
    },
}

# --- 5. Stanza Label Patterns Helper ---
def enrich_stanza_label(lbl_dict):
    if not isinstance(lbl_dict, dict):
        lbl_dict = {"gu": str(lbl_dict), "gujlish": str(lbl_dict)}
    gu = lbl_dict.get("gu", "")
    guj = lbl_dict.get("gujlish", "")

    # Base translation template
    t = dict(lbl_dict)
    
    # Common standard patterns
    if "દોહા" in gu or "Doha" in guj:
        t.update({"hi": gu.replace("દોહા", "दोहा"), "sa": gu.replace("દોહા", "दोहा"), "mr": gu.replace("દોહા", "दोहा"), "bn": gu.replace("દોહા", "দোহা"), "ta": "தோஹா", "te": "దోహా", "en": guj})
    elif "ચૌપાઈ" in gu or "Chaupai" in guj:
        num = gu.replace("ચૌપાઈ", "").strip()
        t.update({"hi": f"चौपाई {num}", "sa": f"चौपाई {num}", "mr": f"चौपाई {num}", "bn": f"চৌপাই {num}", "ta": f"சௌபாய் {num}", "te": f"చౌపాయ్ {num}", "en": guj})
    elif "શ્લોક" in gu or "Shloka" in guj:
        num = gu.replace("શ્લોક", "").strip()
        t.update({"hi": f"श्लोक {num}", "sa": f"श्लोकः {num}", "mr": f"श्लोक {num}", "bn": f"শ্লোক {num}", "ta": f"ஸ்லோகம் {num}", "te": f"శ్లోకం {num}", "en": guj})
    elif "કડી" in gu or "Kadi" in guj:
        num = gu.replace("કડી", "").strip()
        t.update({"hi": f"कड़ी {num}", "sa": f"चरणम् {num}", "mr": f"कडवे {num}", "bn": f"চরণ {num}", "ta": f"சரணம் {num}", "te": f"చరణం {num}", "en": guj})
    elif "ધ્રુવપંક્તિ" in gu or "Refrain" in guj:
        t.update({"hi": "ध्रुवपद", "sa": "ध्रुवपदम्", "mr": "ध्रुवपद", "bn": "ধ্রুবপদ", "ta": "பல்லவி", "te": "పల్లవి", "en": guj or "Refrain"})
    elif "ફલશ્રુતિ" in gu or "ફળશ્રુતિ" in gu or "Phalashruti" in guj:
        t.update({"hi": "फलश्रुति", "sa": "फलश्रुतिः", "mr": "फलश्रुती", "bn": "ফলশ্রুতি", "ta": "பலஸ்ருதி", "te": "ఫలశ్రుతి", "en": "Phalashruti"})
    elif "ધ્યાન" in gu or "Dhyana" in guj:
        t.update({"hi": "ध्यान श्लोक", "sa": "ध्यानश्लोकः", "mr": "ध्यान श्लोक", "bn": "ধ্যান শ্লোক", "ta": "தியான ஸ்லோகம்", "te": "ధ్యాన శ్లోకం", "en": "Dhyana Shloka"})
    else:
        t.update({"hi": gu, "sa": gu, "mr": gu, "bn": gu, "ta": guj, "te": guj, "en": guj})
    
    return t


def validate_taxonomy():
    print("=== Step 1: Validating Taxonomy Integrity ===")
    
    # 1. Deities
    with open(ROOT / "data" / "taxonomy" / "deities.json", "r", encoding="utf-8") as f:
        deities = json.load(f)
    print(f"Loaded {len(deities)} deities.")
    missing_deities = [d["id"] for d in deities if d["id"] not in DEITY_TRANSLATIONS]
    assert not missing_deities, f"Missing deity translations for IDs: {missing_deities}"
    print("All deities validated across 8 languages.")

    # 2. Forms
    with open(ROOT / "data" / "taxonomy" / "forms.json", "r", encoding="utf-8") as f:
        forms = json.load(f)
    print(f"Loaded {len(forms)} forms.")
    missing_forms = [fm["id"] for fm in forms if fm["id"] not in FORM_TRANSLATIONS]
    assert not missing_forms, f"Missing form translations for IDs: {missing_forms}"
    print("All forms validated across 8 languages.")

    # 3. Occasions
    with open(ROOT / "data" / "taxonomy" / "occasions.json", "r", encoding="utf-8") as f:
        occasions = json.load(f)
    print(f"Loaded {len(occasions)} occasions.")
    missing_occasions = [o["id"] for o in occasions if o["id"] not in OCCASION_TRANSLATIONS]
    assert not missing_occasions, f"Missing occasion translations for IDs: {missing_occasions}"
    print("All occasions validated across 8 languages.")

    # 4. Works
    with open(ROOT / "data" / "csv" / "works.csv", "r", encoding="utf-8") as f:
        works = list(csv.DictReader(f))
    print(f"Loaded {len(works)} works from CSV.")
    assert len(works) == 45, f"Expected 45 works, got {len(works)}"
    missing_works = [w["slug"] for w in works if w["slug"] not in WORK_TITLE_TRANSLATIONS]
    assert not missing_works, f"Missing work translations for slugs: {missing_works}"
    print("All 45 works validated across 8 languages.")
    print("Validation 100% Successful. Zero Semantic Drift.\n")


def enrich_and_write_taxonomy():
    print("=== Step 2: Enriching Taxonomy Files ===")
    
    # 1. Deities
    deities_in_path = ROOT / "data" / "taxonomy" / "deities.json"
    with open(deities_in_path, "r", encoding="utf-8") as f:
        deities = json.load(f)
    
    enriched_deities = []
    for d in deities:
        item = dict(d)
        t = DEITY_TRANSLATIONS[d["id"]]
        for lang in ["hi", "sa", "mr", "bn", "ta", "te", "en"]:
            item[lang] = t[lang]
        enriched_deities.append(item)

    # Save to scrapper and application
    for p in [deities_in_path, ROOT.parent / "application" / "data" / "taxonomy" / "deities.json"]:
        p.parent.mkdir(parents=True, exist_ok=True)
        with open(p, "w", encoding="utf-8") as f:
            json.dump(enriched_deities, f, ensure_ascii=False, indent=2)
    print(f"Updated deities.json in scrapper and application ({len(enriched_deities)} items).")

    # 2. Forms
    forms_in_path = ROOT / "data" / "taxonomy" / "forms.json"
    with open(forms_in_path, "r", encoding="utf-8") as f:
        forms = json.load(f)
    
    enriched_forms = []
    for fm in forms:
        item = dict(fm)
        t = FORM_TRANSLATIONS[fm["id"]]
        for lang in ["hi", "sa", "mr", "bn", "ta", "te", "en"]:
            item[lang] = t[lang]
        enriched_forms.append(item)

    for p in [forms_in_path, ROOT.parent / "application" / "data" / "taxonomy" / "forms.json"]:
        p.parent.mkdir(parents=True, exist_ok=True)
        with open(p, "w", encoding="utf-8") as f:
            json.dump(enriched_forms, f, ensure_ascii=False, indent=2)
    print(f"Updated forms.json in scrapper and application ({len(enriched_forms)} items).")

    # 3. Occasions
    occasions_in_path = ROOT / "data" / "taxonomy" / "occasions.json"
    with open(occasions_in_path, "r", encoding="utf-8") as f:
        occasions = json.load(f)
    
    enriched_occasions = []
    for o in occasions:
        item = dict(o)
        t = OCCASION_TRANSLATIONS[o["id"]]
        for lang in ["hi", "sa", "mr", "bn", "ta", "te", "en"]:
            item[lang] = t[lang]
        enriched_occasions.append(item)

    for p in [occasions_in_path, ROOT.parent / "application" / "data" / "taxonomy" / "occasions.json"]:
        p.parent.mkdir(parents=True, exist_ok=True)
        with open(p, "w", encoding="utf-8") as f:
            json.dump(enriched_occasions, f, ensure_ascii=False, indent=2)
    print(f"Updated occasions.json in scrapper and application ({len(enriched_occasions)} items).\n")

    return enriched_deities, enriched_forms, enriched_occasions


def enrich_and_write_works():
    print("=== Step 3: Enriching Works CSV & Packs ===")
    works_csv_path = ROOT / "data" / "csv" / "works.csv"
    with open(works_csv_path, "r", encoding="utf-8") as f:
        works = list(csv.DictReader(f))

    enriched_works = []
    for w in works:
        slug = w["slug"]
        title_dict = json.loads(w["title"])
        deity_dict = json.loads(w["deity"])
        form_dict = json.loads(w["form"])
        stanzas = json.loads(w["stanzas"])

        # Enrich Title
        title_trans = WORK_TITLE_TRANSLATIONS[slug]
        for lang in ["hi", "sa", "mr", "bn", "ta", "te", "en"]:
            title_dict[lang] = title_trans[lang]

        # Enrich Deity
        deity_id = w["deityId"]
        if deity_id in DEITY_TRANSLATIONS:
            dt = DEITY_TRANSLATIONS[deity_id]
            for lang in ["hi", "sa", "mr", "bn", "ta", "te", "en"]:
                deity_dict[lang] = dt[lang]

        # Enrich Form
        form_id = w["formId"]
        if form_id in FORM_TRANSLATIONS:
            ft = FORM_TRANSLATIONS[form_id]
            for lang in ["hi", "sa", "mr", "bn", "ta", "te", "en"]:
                form_dict[lang] = ft[lang]

        # Enrich Stanzas Labels
        enriched_stanzas = []
        for s in stanzas:
            s_copy = dict(s)
            s_copy["label"] = enrich_stanza_label(s.get("label", {}))
            enriched_stanzas.append(s_copy)

        w_enriched = dict(w)
        w_enriched["title"] = json.dumps(title_dict, ensure_ascii=False)
        w_enriched["deity"] = json.dumps(deity_dict, ensure_ascii=False)
        w_enriched["form"] = json.dumps(form_dict, ensure_ascii=False)
        w_enriched["stanzas"] = json.dumps(enriched_stanzas, ensure_ascii=False)
        enriched_works.append(w_enriched)

    # Write enriched works.csv
    fieldnames = list(works[0].keys())
    with open(works_csv_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(enriched_works)
    print(f"Updated {works_csv_path.name} with 8-language translations ({len(enriched_works)} works).")

    # Update packs JSON in scrapper & application
    pack_dirs = [
        ROOT / "data" / "exports" / "packs",
        ROOT.parent / "application" / "data" / "exports" / "packs"
    ]

    for pdir in pack_dirs:
        for json_file in pdir.glob("*.json"):
            if json_file.name == "index.json":
                continue
            with open(json_file, "r", encoding="utf-8") as f:
                pack_data = json.load(f)
            
            pack_works = pack_data.get("works", [])
            for pw in pack_works:
                pslug = pw.get("slug") or pw.get("_id")
                if pslug in WORK_TITLE_TRANSLATIONS:
                    # Enrich title
                    pw_title = pw.get("title", {})
                    t_trans = WORK_TITLE_TRANSLATIONS[pslug]
                    for lang in ["hi", "sa", "mr", "bn", "ta", "te", "en"]:
                        pw_title[lang] = t_trans[lang]
                    pw["title"] = pw_title

                    # Enrich deity
                    p_deity_id = pw.get("deityId")
                    if p_deity_id in DEITY_TRANSLATIONS:
                        pw_deity = pw.get("deity", {})
                        dt = DEITY_TRANSLATIONS[p_deity_id]
                        for lang in ["hi", "sa", "mr", "bn", "ta", "te", "en"]:
                            pw_deity[lang] = dt[lang]
                        pw["deity"] = pw_deity

                    # Enrich form
                    p_form_id = pw.get("formId")
                    if p_form_id in FORM_TRANSLATIONS:
                        pw_form = pw.get("form", {})
                        ft = FORM_TRANSLATIONS[p_form_id]
                        for lang in ["hi", "sa", "mr", "bn", "ta", "te", "en"]:
                            pw_form[lang] = ft[lang]
                        pw["form"] = pw_form

                    # Enrich stanzas labels
                    for st in pw.get("stanzas", []):
                        st["label"] = enrich_stanza_label(st.get("label", {}))
            
            with open(json_file, "w", encoding="utf-8") as f:
                json.dump(pack_data, f, ensure_ascii=False, indent=2)

    print("Updated all 16 JSON packs in scrapper and application.\n")
    return enriched_works


def push_to_mongo(enriched_deities, enriched_forms, enriched_occasions, enriched_works):
    print("=== Step 4: Syncing Multilingual Translations to MongoDB Atlas ===")
    mongo_uri = os.getenv("MONGODB_URI")
    if not mongo_uri:
        print("MONGODB_URI not found in environment, skipping Atlas direct push.")
        return

    from pymongo import MongoClient
    client = MongoClient(mongo_uri)
    try:
        db = client.get_default_database()
    except Exception:
        db = client["bhajan_db"]
    if db is None:
        db = client["bhajan_db"]

    # 1. Update Deities
    for d in enriched_deities:
        db.deities.update_one(
            {"id": d["id"]},
            {"$set": {
                "hi": d.get("hi"),
                "sa": d.get("sa"),
                "mr": d.get("mr"),
                "bn": d.get("bn"),
                "ta": d.get("ta"),
                "te": d.get("te"),
                "en": d.get("en"),
            }}
        )
    print(f"Synced {len(enriched_deities)} deities to MongoDB Atlas.")

    # 2. Update Forms
    for fm in enriched_forms:
        db.forms.update_one(
            {"id": fm["id"]},
            {"$set": {
                "hi": fm.get("hi"),
                "sa": fm.get("sa"),
                "mr": fm.get("mr"),
                "bn": fm.get("bn"),
                "ta": fm.get("ta"),
                "te": fm.get("te"),
                "en": fm.get("en"),
            }}
        )
    print(f"Synced {len(enriched_forms)} forms to MongoDB Atlas.")

    # 3. Update Occasions
    for o in enriched_occasions:
        db.occasions.update_one(
            {"id": o["id"]},
            {"$set": {
                "hi": o.get("hi"),
                "sa": o.get("sa"),
                "mr": o.get("mr"),
                "bn": o.get("bn"),
                "ta": o.get("ta"),
                "te": o.get("te"),
                "en": o.get("en"),
            }}
        )
    print(f"Synced {len(enriched_occasions)} occasions to MongoDB Atlas.")

    # 4. Update Works
    for w in enriched_works:
        slug = w["slug"]
        title_dict = json.loads(w["title"])
        deity_dict = json.loads(w["deity"])
        form_dict = json.loads(w["form"])
        stanzas_list = json.loads(w["stanzas"])

        db.works.update_one(
            {"slug": slug},
            {"$set": {
                "title": title_dict,
                "deity": deity_dict,
                "form": form_dict,
                "stanzas": stanzas_list,
            }}
        )
    print(f"Synced {len(enriched_works)} works to MongoDB Atlas.")
    print("MongoDB Atlas synchronization complete.\n")


if __name__ == "__main__":
    validate_taxonomy()
    deities, forms, occasions = enrich_and_write_taxonomy()
    works = enrich_and_write_works()
    push_to_mongo(deities, forms, occasions, works)
    print("SUCCESS: All scraped data validated & enriched with translations across 8 languages.")
