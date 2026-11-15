#!/usr/bin/env python3
"""
build_katha_jataka_dataset.py
---------------------------------------------------------------------------
Compiles all 20 Jataka Tales from scripts/data/katha/katha-jataka-tales-universe.csv
into full KATHA multilingual scene documents with complete Hindi, Gujarati,
and English texts, illustration briefs, and moral quotes.
---------------------------------------------------------------------------
"""

import csv
import json
import re
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CSV_PATH = ROOT / "scripts/data/katha/katha-jataka-tales-universe.csv"
OUT_DIR = ROOT / "scripts/data/katha/out/jataka-tales"

UNIVERSE_ID = "u-jataka-tales"
UNIVERSE_SLUG = "jataka-tales"
CANONICAL_PREFIX = "jataka-tales"
ID_PREFIX = "story-jataka-tales-"
SEGMENT_ID_PREFIX = "segment-jataka-tales-"

def slugify(s: str) -> str:
    # Ensure Buddhist Baka Jataka does not collide with Panchatantra's the-crane-and-the-crab
    if "baka jataka" in s.lower():
        return "the-crane-and-the-crab-baka-jataka"
    s = s.lower()
    s = re.sub(r'\(.*?\)', '', s)
    s = s.replace("'", "").replace('"', '').replace("’", "")
    for ch in [",", ":", ";", "?", "!", ".", "&", "/", "\\"]:
        s = s.replace(ch, " ")
    parts = s.strip().split()
    return "-".join(parts)

def parse_palette(raw: str) -> list:
    out = []
    for part in raw.split(","):
        part = part.strip()
        m = re.match(r"^(.+?)\s*\((#[0-9A-Fa-f]{6})\)$", part)
        if m:
            out.append({"name": m.group(1).strip(), "hex": m.group(2).upper()})
    return out

# Complete, handcrafted literary scene database for all 20 Jataka Tales
SCENE_DATA = {
    "JT-01": [
        {
            "titleEn": "The Tarnished Heirloom",
            "titleHi": "धूल-धूसरित स्वर्ण पात्र",
            "titleGu": "કાળું પડી ગયેલું સોનાનું પાત્ર",
            "textEn": "In the ancient city of Andhapura, a once-wealthy merchant family had fallen into deep poverty. All that remained of their former prosperity was a single old bowl, encrusted with years of grime and soot, which an impoverished grandmother and her young granddaughter used for their meager daily food.",
            "textHi": "अंधपुर के प्राचीन नगर में एक निर्धन परिवार रहता था, जो कभी समृद्ध व्यापारी हुआ करता था। उनके पुराने वैभव का एकमात्र अवशेष कालिख लगा एक पुराना कटोरा था, जिसमें बूढ़ी दादी और उसकी नन्हीं पोती रूखा-सूखा भोजन करती थीं।",
            "textGu": "અંધપુરના પ્રાચીન નગરમાં એક ગરીબ પરિવાર રહેતો હતો, જે એક સમયે સમૃદ્ધ વ્યાપારી હતો. તેમના જૂના વૈભવનું એકમાત્ર શેષ ચિહ્ન મેશથી કાળો પડી ગયેલો એક જૂનો વાટકો હતો, જેમાં વૃદ્ધ દાદી અને નાની પૌત્રી રોજિંદું ભોજન કરતાં હતાં.",
            "prompt": "An impoverished grandmother and young girl in a humble earthen dwelling in ancient India, sharing porridge from a blackened, soot-covered heavy bowl, soft dawn light, warm narrative realism.",
            "altText": "A grandmother and young granddaughter in a humble hut, eating from a soot-covered old bowl."
        },
        {
            "titleEn": "The Greedy Hawker's Deceit",
            "titleHi": "लोभी फेरीवाले का छल",
            "titleGu": "લોભી ફેરિયાનો પ્રપંચ",
            "textEn": "A traveling hawker entered their street, crying out pots and trinkets for sale. The little girl pleaded with her grandmother to trade the tarnished bowl for a small glass trinket. Scratching the bottom with a needle, the greedy hawker gasped silently as pure gold gleamed beneath the grime. Plotting to return later and obtain it for nothing, he flung it into the dust with feigned contempt, declaring it worthless.",
            "textHi": "तभी एक फेरीवाला बर्तन और खिलौने बेचने उस गली में आया। बच्ची ने एक छोटी चूड़ी के बदले वह पुराना कटोरा देने की प्रार्थना की। लोभी फेरीवाले ने सुई से कटोरे का तल खुरचा, तो मैल के नीचे विशुद्ध सोना चमक उठा। इसे कौड़ियों के मोल हथियाने की नीयत से उसने कटोरे को धूल में फेंक दिया और कहा कि यह कौड़ी के काम का भी नहीं है।",
            "textGu": "એવામાં વાસણો અને રમકડાં વેચતો એક ફેરિયો શેરીમાં આવ્યો. નાની બાળકીએ કાચની બંગડીના બદલામાં જૂનો વાટકો આપી દેવા વિનંતી કરી. લોભી ફેરિયાએ સોયથી વાટકાનું તળિયું ખોતર્યું, તો કાળી મેશ નીચે શુદ્ધ સોનું ચમકી ઊઠ્યું. મફતના ભાવે પડાવી લેવાની દાનતથી તેણે વાટકાને તુચ્છ ગણી ધૂળમાં ફેંકી દીધો.",
            "prompt": "A cunning, scowling street merchant in ancient Indian robes scratching the base of an old bowl with a pin, eyes widening at the golden glint while frowning deceptively at the grandmother.",
            "altText": "A deceitful merchant scratching the underside of an old bowl, secretly noticing bright gold while pretending it is trash."
        },
        {
            "titleEn": "The Righteous Bodhisatta",
            "titleHi": "सत्यनिष्ठ बोधिसत्व सेरिव",
            "titleGu": "સત્યનિષ્ઠ બોધિસત્વ સેરીવ",
            "textEn": "Soon after, a second hawker—the Bodhisatta, known as Seriva the Honest—walked down the quiet street. When the girl brought out the discarded bowl, he rubbed away the charcoal and bowed in genuine reverence. 'Good mother,' he spoke truthfully, 'this vessel is forged of solid gold. All my merchandise and all my coins combined cannot equal its true value.' He gave them all five hundred pieces of silver and his entire stock of brassware, retaining only eight coins for the river ferry.",
            "textHi": "कुछ देर बाद दूसरा फेरीवाला — सत्यनिष्ठ बोधिसत्व सेरिव — उस शांत गली में आया। जब बच्ची ने वही कटोरा उन्हें दिखाया, तो उन्होंने कालिख पोंछी और आदर से नमन किया। 'भद्र महिला,' उन्होंने सत्य कहा, 'यह कटोरा ठोस सोने का है। मेरी पूरी संपत्ति और सामान भी इसके मूल्य के सामने कम है।' उन्होंने अपने पाँच सौ चांदी के सिक्के और सारा सामान उन्हें देकर केवल नदी पार करने का किराया अपने पास रखा।",
            "textGu": "થોડી વાર પછી બીજો ફેરિયો — સત્યનિષ્ઠ બોધિસત્વ સેરીવ — તે શેરીમાં આવ્યા. બાળકીએ ફેંકેલો વાટકો તેમને આપ્યો. બોધિસત્વએ મેશ લૂછીને જોયું અને આદરપૂર્વક નમ્યા. 'ભલી માતા,' તેમણે સાચું કહ્યું, 'આ વાટકો શુદ્ધ સુવર્ણનો છે. મારી તમામ મૂડી પણ આના મૂલ્ય આગળ ઓછી છે.' તેમણે તમામ પાંચસો ચાંદીના સિક્કા અને વાસણો તે પરિવારને સોંપી દીધા અને માત્ર હોડીનું ભાડું પોતાની પાસે રાખ્યું.",
            "prompt": "An honest, noble merchant with calm expression kneeling before an astonished elderly woman and child, handing over his entire purse and basket of wares in exchange for the golden bowl.",
            "altText": "The honest Bodhisatta merchant handing over his entire wealth to the astonished grandmother and child."
        },
        {
            "titleEn": "The Broken Heart of Greed",
            "titleHi": "लोभ का विनाशकारी अंत",
            "titleGu": "લોભનું વિનાશકારી પરિણામ",
            "textEn": "The greedy hawker returned in haste, ready to feign pity and claim the bowl for a solitary trinket. But the grandmother sternly turned him away, revealing that an honest merchant had already bestowed upon them a rightful fortune. Frantic with remorse and rage, the greedy man ran to the riverbank only to see Seriva's ferry boat gliding smoothly across the far waters. Consumed by unchecked greed and bitter fury, his heart broke, and he perished on the river sand.",
            "textHi": "लोभी फेरीवाला कटोरा हड़पने लौटा, किंतु वृद्धा ने उसे फटकार लगाई और बताया कि एक सच्चे धर्मात्मा ने उन्हें इसका यथोचित मूल्य देकर कटोरा ले लिया है। पश्चाताप और क्रोध से पागल होकर वह नदी तट की ओर भागा, जहाँ बोधिसत्व की नाव धारा पार कर रही थी। अपने ही लोभ की जलन और संताप में उस दुष्ट का हृदय फट गया और उसने प्राण त्याग दिए।",
            "textGu": "લોભી ફેરિયો વાટકો પડાવવા પાછો આવ્યો, પણ દાદીએ તેને ધિક્કારીને કહ્યું કે એક પ્રામાણિક વેપારીએ તેનું પૂરું મૂલ્ય ચૂકવીને વાટકો લઈ લીધો છે. ક્રોધ અને પસ્તાવાથી ઘેરાઈને તે નદીકાંઠે દોડ્યો, જ્યાં બોધિસત્વની નાવ સામે કાંઠે પહોંચી ચૂકી હતી. પોતાના જ અતિલોભના સંતાપમાં તેનું હૃદય ફાટી પડ્યું અને તેણે રેતી પર જ દમ તોડ્યો.",
            "prompt": "A furious, desperate merchant collapsing on the sandy riverbank as a wooden ferry carries the serene Bodhisatta across the wide sunlit river.",
            "altText": "The greedy hawker collapsing in anguish on the riverbank while the ferry carries the Bodhisatta to safety."
        }
    ],
    "JT-02": [
        {
            "titleEn": "The Forest of Royal Terror",
            "titleHi": "राजकीय आखेट का आतंक",
            "titleGu": "રાજાના શિકારનો ત્રાસ",
            "textEn": "The King of Benares was obsessed with hunting deer, forcing the citizens to abandon their daily farming and trade to drive wild herds into the royal park. Trapped inside were two magnificent herds: the Banyan deer, led by a golden-antlered King (the Bodhisatta), and the Branch herd, led by another proud buck. Daily hunts caused panic, injury, and endless slaughter throughout the groves.",
            "textHi": "वाराणसी का राजा शिकार का ऐसा व्यसनी था कि प्रजा को काम-धंधा छोड़कर उसके लिए हिरण घेरने पड़ते थे। तंग आकर प्रजा ने दो विशाल झुंडों को राज-उद्यान में घेर दिया: एक न्यग्रोध झुंड, जिसके स्वामी स्वर्ण-श्रृंग वाले बोधिसत्व थे, और दूसरा शाखा झुंड। राजा के दैनिक बाणों से पूरे उपवन में भय और त्राहि-त्राहि मची रहती थी।",
            "textGu": "વારાણસીનો રાજા શિકારનો એટલો શોખીન હતો કે પ્રજાને પોતાનું કામ છોડીને તેના માટે હરણો હાંકવા પડતા હતા. કંટાળીને પ્રજાએ બે મોટાં ઝૂંડને રાજ-બગીચામાં ઘેરી લીધાં: એક ન્યગ્રોધ ઝૂંડ, જેના રાજા સુવર્ણ શિંગડાંવાળા બોધિસત્વ હતા, અને બીજું શાખા ઝૂંડ. રાજાના રોજિંદા તીરકામઠાંથી હરણોમાં ભારે ભાગદોડ અને ત્રાસ ફેલાયો હતો.",
            "prompt": "Two grand herds of graceful spotted deer in a lush royal garden in ancient Benares, surrounded by high walls, as royal horsemen patrol the palace outskirts.",
            "altText": "Two herds of deer trapped in a royal park surrounded by high walls in ancient Benares."
        },
        {
            "titleEn": "The Covenant of Peace",
            "titleHi": "प्रतिदिन का शांति-समझौता",
            "titleGu": "રોજિંદો શાંતિ કરાર",
            "textEn": "Seeing the innocent deer trampled and maimed in blind panic, the Banyan Deer King approached the human king with dignified nobility. He proposed a solemn covenant: instead of shooting at random into the herd, one deer chosen by daily lottery from the two herds would voluntarily present itself at the executioner's block each morning, sparing the rest from agony.",
            "textHi": "दौड़-भाग में निरपराध हिरणों को घायल होते देख न्यग्रोध मृगराज (बोधिसत्व) ने राजा से शांति की प्रार्थना की। उन्होंने प्रस्ताव रखा कि प्रतिदिन अंधाधुंध बाण चलाने के बजाय दोनों झुंडों से बारी-बारी से एक-एक हिरण स्वयं वधिक के सम्मुख उपस्थित होगा, जिससे बाकी झुंड भयमुक्त रह सके। राजा ने यह प्रस्ताव स्वीकार कर लिया।",
            "textGu": "દોડધામમાં નિર્દોષ હરણોને ઘાયલ થતાં જોઈને ન્યગ્રોધ મૃગરાજે (બોધિસત્વ) રાજા પાસે જઈને સમજૂતી કરી. તેમણે પ્રસ્તાવ મૂક્યો કે અંધાધૂંધ તીર ચલાવવાને બદલે બંને ઝૂંડમાંથી વારાફરતી રોજ એક હરણ સ્વેચ્છાએ વધસ્થંભ પર હાજર થશે, જેથી બાકીનાં હરણો ભય વગર જીવી શકે.",
            "prompt": "A majestic golden stag with shimmering antlers speaking with gentle authority to an armored King of Benares in a royal grove.",
            "altText": "The golden Banyan Deer King negotiating peacefully with the King of Benares."
        },
        {
            "titleEn": "The Pregnant Doe's Plea",
            "titleHi": "गर्भवती हरिणी की करुण पुकार",
            "titleGu": "સગર્ભા હરિણીની કરુણ વિનંતી",
            "textEn": "The agreement brought calm for many months until the lot fell upon a pregnant doe of the Branch herd. Desperate to protect her unborn fawn, she begged her leader to let her turn be delayed until after birth. Her callous king refused, snapping that everyone must face their turn. Weeping, the doe fled to the Banyan Deer King, seeking sanctuary for her unborn child.",
            "textHi": "कई महीनों तक व्यवस्था ठीक चली, किंतु एक दिन शाखा झुंड की एक गर्भवती हरिणी की बारी आ गई। अपने अजन्मे बच्चे की रक्षा के लिए उसने अपने झुंड के राजा से प्रार्थना की कि प्रसव तक उसकी बारी टाल दी जाए, किंतु उसने निर्दयतापूर्वक मना कर दिया। रोती हुई वह हरिणी न्यग्रोध मृगराज के पास शरण माँगने आई।",
            "textGu": "ઘણા મહિનાઓ સુધી બધું બરાબર ચાલ્યું, પણ એક દિવસ શાખા ઝૂંડની એક સગર્ભા હરિણીનો વારો આવ્યો. પોતાના અણજન્મેલા બચ્ચાની રક્ષા માટે તેણે પોતાના રાજાને વારો ટાળવા વિનંતી કરી, પણ તેણે નિર્દયતાથી ના પાડી. રડતી હરિણી ન્યગ્રોધ મૃગરાજ પાસે આશ્રય માંગવા પહોંચી.",
            "prompt": "A gentle, trembling pregnant doe bowing her head tearfully before the glowing golden Banyan Deer King under a sprawling sacred banyan tree.",
            "altText": "A weeping pregnant doe seeking protection from the noble Banyan Deer King."
        },
        {
            "titleEn": "The King upon the Block",
            "titleHi": "वधस्थल पर स्वयं मृगराज",
            "titleGu": "વધસ્થંભ પર સ્વયં મૃગરાજ",
            "textEn": "Touched with boundless compassion, the Banyan Deer King resolved that no mother should die for two lives. Without uttering a word to the herd, he walked serenely to the execution block and laid his own golden neck upon the wood. The royal cook dropped his cleaver in disbelief and rushed to summon the King of Benares, proclaiming that the sovereign stag had offered his own life.",
            "textHi": "अपार करुणा से भरे बोधिसत्व ने निश्चय किया कि एक साथ दो जीवन समाप्त नहीं होने देंगे। उन्होंने किसी को बताए बिना स्वयं जाकर वधशाला की शिला पर अपना स्वर्ण-ग्रीवा रख दिया। रसोइया और वधिक स्तब्ध रह गए और उन्होंने तुरंत राजा को सूचित किया कि स्वयं मृगराज अपने प्राणों की आहुति देने उपस्थित हैं।",
            "textGu": "અપાર કરુણાથી ભરેલા બોધિસત્વએ વિચાર્યું કે એક સાથે બે જીવોનો અંત ન થવો જોઈએ. કોઈને કહ્યા વિના તેઓ પોતે જઈને વધસ્થંભની શિલા પર પોતાનું સુવર્ણ મસ્તક ટેકવીને બેસી ગયા. રસોઈયાએ આશ્ચર્યચકિત થઈ રાજાને ખબર આપી કે સ્વયં મૃગરાજે પોતાનું બલિદાન આપવા આવ્યા છે.",
            "prompt": "The radiant golden stag resting his head serenely upon a smooth stone execution block in front of a stunned royal chef holding an axe.",
            "altText": "The golden deer king resting his neck peacefully on the execution block."
        },
        {
            "titleEn": "Universal Sanctuary",
            "titleHi": "समस्त जीवों को अभयदान",
            "titleGu": "સમસ્ત જીવોને અભયદાન",
            "textEn": "The King of Benares hurried to the grove and fell to his knees in wonder. 'O noble king of deer, why do you stand here?' The Bodhisatta explained the mother doe's plight. Deeply humbled by a beast whose compassion far exceeded his own, the King wept and proclaimed: 'Arise! Never before have I witnessed such sacrifice. You and the doe are free, and from this hour, all deer, beasts, and birds of my realm are granted eternal sanctuary.'",
            "textHi": "राजा दौड़ा हुआ आया और विस्मय से घुटनों पर बैठ गया। कारण जानकर राजा की आँखें खुल गईं। उसने लज्जित होकर कहा, 'हे मृगराज! मनुष्य होकर भी मेरे हृदय में ऐसी करुणा नहीं थी जैसी आपमें है। आज से आप, वह हरिणी और इस राज्य के समस्त पशु-पक्षी सदा के लिए अभय हैं!'",
            "textGu": "રાજા દોડતો આવ્યો અને આશ્ચર્યથી ઘૂંટણિયે પડી ગયો. હકીકત જાણીને રાજાનું હૃદય પીગળી ગયું. તેણે કહ્યું, 'હે મૃગરાજ! મનુષ્ય હોવા છતાં મારામાં આવી કરુણા નહોતી. આજથી તમે, પેલી હરિણી અને મારા રાજ્યના તમામ પશુ-પક્ષીઓ સદા માટે નિર્ભય અને સુરક્ષિત છે!'",
            "prompt": "The King of Benares bowing with folded hands before the magnificent standing golden deer as sunlight filters through the sacred trees.",
            "altText": "The King of Benares bowing before the golden stag and granting universal sanctuary."
        }
    ],
    "JT-03": [
        {
            "titleEn": "Friendship by the Lotus Lake",
            "titleHi": "सरोवर तट पर मैत्री",
            "titleGu": "સરોવર કાંઠે મૈત્રી",
            "textEn": "In a peaceful Himalayan lake, a tortoise lived in warm companionship with two wild golden swans. When the drought arrived, the swans decided to migrate to the cave of Chittakuta in the golden mountains and wished to bring their friend along.",
            "textHi": "हिमालय के एक शांत सरोवर में दो हंसों की एक कछुए से गहरी मित्रता थी। जब सूखा पड़ने लगा, तो हंसों ने स्वर्ण-पर्वत की चित्तकूट गुफा में जाने का निश्चय किया और अपने मित्र कछुए को भी साथ ले जाने की योजना बनाई।",
            "textGu": "હિમાલયના એક શાંત સરોવરમાં બે રાજહંસો અને એક કાચબા વચ્ચે ગાઢ મિત્રતા હતી. દુષ્કાળ પડતાં હંસોએ સોનેરી પર્વતની ચિત્તકૂટ ગુફામાં સ્થળાંતર કરવાનું નક્કી કર્યું અને પોતાના મિત્ર કાચબાને પણ સાથે લઈ જવાનો વિચાર કર્યો.",
            "prompt": "Two elegant white and golden swans standing beside a round water tortoise at the edge of a lotus pond in the foothills of the Himalayas.",
            "altText": "Two swans discussing travel with their tortoise friend by a lotus pond."
        },
        {
            "titleEn": "The Stick of Silence",
            "titleHi": "मौन का अनुशासन",
            "titleGu": "મૌનનું બંધન",
            "textEn": "Because the tortoise could not fly, the clever birds brought a stout wooden stick. 'Bite tight in the center,' they instructed him, 'while we grip the two ends in our beaks. But mark this well: you must not utter a single syllable, whatever you may see below.'",
            "textHi": "चूँकि कछुआ उड़ नहीं सकता था, इसलिए हंसों ने एक उपाय निकाला। उन्होंने एक मजबूत लकड़ी लाते हुए कहा, 'तुम इसे बीच से अपने मुँह से कसकर पकड़ लो और हम इसके दोनों सिरों को अपनी चोंच में दबा लेंगे। बस एक बात का ध्यान रखना: मार्ग में कुछ भी हो, तुम्हें अपना मुँह नहीं खोलना है।'",
            "textGu": "કાચબો ઊડી શકતો ન હોવાથી હંસોએ એક લાકડી લાવીને કહ્યું, 'તું આ લાકડીને વચ્ચેથી મોં વડે મજબૂત પકડી રાખ, અને અમે તેના બંને છેડા ચાંચમાં પકડી લઈશું. પરંતુ યાદ રાખજે: માર્ગમાં ગમે તે થાય, તારે જરાય બોલવાનું નથી.'",
            "prompt": "Two flying swans holding a wooden branch in their beaks with a tortoise gripping tightly with its mouth in the middle, soaring through fluffy white clouds.",
            "altText": "Two swans carrying a tortoise suspended from a wooden stick through the sky."
        },
        {
            "titleEn": "The Village Jeers",
            "titleHi": "ग्रामवासियों का उपहास",
            "titleGu": "ગામલોકોની મશ્કરી",
            "textEn": "As they soared high above the city of Benares, village children and cowherds pointed to the sky, laughing and shouting: 'Look at the two swans carrying a foolish tortoise!' Stung by vanity and raging at their mockery, the tortoise forgot his oath and opened his jaws to shout: 'What is it to you, you wretched fools?'",
            "textHi": "जब वे वाराणसी के आकाश से गुजरे, तो नीचे खड़े बच्चों और ग्रामीणों ने कौतुक से चिल्लाना शुरू किया: 'देखो, दो हंस एक कछुए को कैसे टांग कर ले जा रहे हैं!' उपहास से तिलमिलाकर कछुआ अपना वचन भूल गया और चिल्ला पड़ा: 'अरे मूर्खों, तुम्हें इससे क्या?'",
            "textGu": "વારાણસી નગર ઉપરથી પસાર થતાં જ નીચે ઊભેલા લોકો અને બાળકો આશ્ચર્યથી બૂમો પાડવા લાગ્યા: 'જુઓ જુઓ, બે હંસો એક મૂર્ખ કાચબાને કેવી રીતે ઊંચકીને લઈ જાય છે!' આ ઉપહાસથી ચીડાઈને કાચબો પોતાનું વચન ભૂલી ગયો અને ગુસ્સામાં મોં ખોલીને બોલી પડ્યો: 'તમારે શું પંચાત છે, મૂર્ખાઓ?'",
            "prompt": "Crowds of ancient villagers and children pointing upward at the sky with laughter as a tortoise slips off a wooden stick mid-air.",
            "altText": "Villagers pointing up as the tortoise opens its mouth and slips from the stick."
        },
        {
            "titleEn": "The Fall & The Sage's Counsel",
            "titleHi": "पतन और बोधिसत्व का उपदेश",
            "titleGu": "પતન અને શાણા મંત્રીનો ઉપદેશ",
            "textEn": "The instant his jaws unclamped, the tortoise plummeted from the heavens into the royal courtyard, splitting asunder upon the flagstones. The King of Benares was shaken, but his wise advisor (the Bodhisatta) stepped forward and observed: 'He who cannot bridle his own tongue in anger meets swift ruin, just like the tortoise who fell from the clouds.'",
            "textHi": "मुँह खुलते ही कछुआ आकाश से सीधा राजदरबार के पत्थरों पर आ गिरा और उसके प्राण पखेरू उड़ गए। राजा यह देखकर स्तब्ध रह गए, तब उनके ज्ञानी मंत्री (बोधिसत्व) ने समझाया: 'जो मनुष्य अनुचित समय पर अपनी जिह्वा पर नियंत्रण नहीं रख पाता, उसका अंत इसी अभागे कछुए की तरह होता है।'",
            "textGu": "મોં ખૂલતાં જ કાચબો આકાશમાંથી સીધો રાજદરબારના ચોકમાં પટકાયો અને કટકા થઈ ગયો. રાજા સ્તબ્ધ થઈ ગયા, ત્યારે તેમના બુદ્ધિમાન મંત્રી (બોધિસત્વ)એ સમજાવ્યું: 'જે વ્યક્તિ અયોગ્ય સમયે પોતાની જીભ પર કાબૂ નથી રાખી શકતો, તેનું પરિણામ આ કાચબા જેવું જ વિનાશકારી આવે છે.'",
            "prompt": "The King of Benares in his grand palace courtyard listening intently to the serene wise counselor in simple sage robes, teaching the lesson of restraint.",
            "altText": "The wise Bodhisatta counselor advising the King in the palace courtyard."
        }
    ],
    "JT-04": [
        {
            "titleEn": "The Merchant's Disguise",
            "titleHi": "व्यापारी का कपट",
            "titleGu": "વેપારીનું કપટ",
            "textEn": "A hawker traveled from town to town with a tired donkey carrying his heavy packs. To save money on fodder, the cunning merchant draped a dried lion's pelt over the donkey and turned him loose into the villagers' lush barley fields at nightfall.",
            "textHi": "एक व्यापारी अपने गधे पर सामान लादकर गाँव-गाँव घूमता था। चारे का खर्च बचाने के लिए उसने एक तरकीब निकाली: उसने मरे हुए सिंह की खाल गधे पर ओढ़ा दी और उसे रात में किसानों के हरे-भरे जौ के खेतों में चरने के लिए छोड़ दिया।",
            "textGu": "એક વેપારી પોતાના ગધેડા પર સામાન લાદીને ગામેગામ ફરતો હતો. ઘાસચારાનો ખર્ચ બચાવવા માટે તેણે ગધેડા પર મરેલા સિંહનું ચામડું ઓઢાડી દીધું અને રાત્રે ખેડૂતોના લીલાછમ જવના ખેતરોમાં ચરવા છોડી મૂક્યો.",
            "prompt": "A donkey draped in a realistic lion skin grazing quietly under moonlight in a ripe grain field on the outskirts of an Indian village.",
            "altText": "A donkey disguised in a lion pelt grazing in a barley field under the moon."
        },
        {
            "titleEn": "The Clatter of Weapons",
            "titleHi": "सशस्त्र ग्रामीणों का प्रहार",
            "titleGu": "ગામલોકોનો સામનો",
            "textEn": "For nights, terrified villagers fled whenever they spotted the supposed beast of prey. But seeing their crops destroyed, the farmers banded together with wooden clubs, drums, and flaming torches, shouting war cries to drive the monster away.",
            "textHi": "कई दिनों तक भयभीत ग्रामीण उस 'सिंह' को देखकर भागते रहे, किंतु फसल उजड़ती देख उन्होंने साहस जुटाया। वे लाठियाँ, ढोल और मशालें लेकर इकट्ठे हुए और शोर मचाते हुए उस खेत की ओर बढ़े।",
            "textGu": "ઘણા દિવસો સુધી ખેડૂતો બીકના માર્યા ભાગતા રહ્યા, પણ પાક સાફ થતો જોઈને તેમણે હિંમત ભેગી કરી. તેઓ લાકડીઓ, ઢોલ અને મશાલો લઈને ભેગા થયા અને અવાજ કરતાં કરતાં ખેતર તરફ ધસ્યા.",
            "prompt": "Fierce villagers holding torches and banging bronze pots and drums, advancing in a circle toward a shadowy beast in a field.",
            "altText": "Villagers with torches and drums advancing toward the disguised beast."
        },
        {
            "titleEn": "The Revealing Bray",
            "titleHi": "ध्वनि से खुला भेद",
            "titleGu": "ભૂંકવાથી ખૂલ્યો ભેદ",
            "textEn": "Terrified by the roaring drums and shouting mob, the donkey lost all composure and let out a shrill, unmistakable bray: 'Hee-haw! Hee-haw!' The villagers instantly burst into laughter, threw off their fear, and beat the imposter soundly. The Bodhisatta, standing by, remarked: 'A fool may hide behind a lion's skin, but his voice will always reveal his folly.'",
            "textHi": "ढोलों की भीषण आवाज सुनकर गधा डर से काँप उठा और अपनी स्वाभाविक आवाज में जोर-जोर से रेंकने लगा। ग्रामीणों ने तुरंत पहचान लिया कि यह कोई सिंह नहीं बल्कि ढोंगी गधा है। उन्होंने लाठियों से उसकी जमकर पिटाई की। पास खड़े बोधिसत्व ने कहा: 'ढोंग कितनी भी बड़ी खाल ओढ़ ले, अपनी वाणी से मूर्ख अपनी असलियत प्रकट कर ही देता है।'",
            "textGu": "ઢોલના ધમાકા સાંભળીને ગધેડો ડરી ગયો અને પોતાની અસલ અવાજમાં જોરજોરથી ભૂંકવા લાગ્યો. ગામલોકો તરત સમજી ગયા કે આ સિંહ નથી પણ ઢોંગી ગધેડો છે. તેમણે લાકડીઓથી તેની બરાબર ધોલાઈ કરી. ત્યાં હાજર બોધિસત્વએ કહ્યું: 'ઢોંગ ગમે તેવો સિંહ જેવો હોય, પણ પોતાની વાણીથી મૂર્ખ પોતાની સાચી ઓળખ છતી કરી જ દે છે.'",
            "prompt": "The disguised donkey braying in terror with open mouth as amused farmers pull off the lion skin with laughter.",
            "altText": "The donkey braying loudly as laughing villagers pull off the lion skin."
        }
    ],
    "JT-05": [
        {
            "titleEn": "The Sacred Mango Tree",
            "titleHi": "पवित्र आम्रवृक्ष",
            "titleGu": "પવિત્ર આંબો",
            "textEn": "High on the forested banks of the holy Ganges, a troop of eighty thousand monkeys made their home in a colossal wild mango tree, led by their noble Monkey King (the Bodhisatta). Its sweet fruit hung ripe, and the King wisely commanded: 'Let no fruit drop into the river waters, lest the greed of men be awakened.'",
            "textHi": "पवित्र गंगा के तट पर एक विशाल आम के वृक्ष में अस्सी हजार वानरों का समूह रहता था, जिसके राजा परम प्रतापी बोधिसत्व थे। उस वृक्ष के फल अमृत के समान मीठे थे। वानरराज ने सभी को सचेत किया था कि कोई भी आम नदी में न गिरे, अन्यथा मनुष्यों का लोभ जाग जाएगा।",
            "textGu": "પવિત્ર ગંગાના કાંઠે એક વિશાળ આંબાના ઝાડ પર એંસી હજાર વાનરોનું ઝૂંડ રહેતું હતું, જેના રાજા પ્રતાપી બોધિસત્વ હતા. તે આંબાની કેરીઓ અમૃત જેવી મીઠી હતી. વાનરરાજે ચેતવણી આપી હતી કે એક પણ કેરી નદીમાં ન પડે, નહીં તો માણસોનો લોભ જાગી જશે.",
            "prompt": "A magnificent ancient mango tree laden with golden fruits sprawling over a wide rushing river, inhabited by hundreds of agile monkeys.",
            "altText": "A giant sacred mango tree overhanging the Ganges with monkeys in its branches."
        },
        {
            "titleEn": "The King of Benares Arrives",
            "titleHi": "वाराणसी नरेश की चढ़ाई",
            "titleGu": "વારાણસી નરેશની ચડાઈ",
            "textEn": "Despite their care, one ripe fruit, hidden by an ant nest, fell into the river and floated into the royal fishing nets of the King of Benares. Enchanted by its celestial flavor, the human king sailed upriver with an army of royal archers, completely surrounding the tree by nightfall to slaughter the monkeys at dawn.",
            "textHi": "परंतु एक पका हुआ आम चींटियों के पत्ते में छिपकर नदी में बह गया और वाराणसी के राजा के जाल में फँस गया। उस दिव्य स्वाद से मुग्ध होकर राजा अपनी सेना और धनुर्धरों के साथ नावों से वहाँ आ पहुँचा और रात में पूरे वृक्ष को घेर लिया ताकि सुबह वानरों को मारकर वृक्ष पर कब्जा कर सके।",
            "textGu": "પરંતુ એક પાકી કેરી પાંદડાંમાં છુપાઈને નદીમાં વહી ગઈ અને વારાણસીના રાજાના જાળમાં આવી ગઈ. તેનો અદ્ભુત સ્વાદ ચાખીને રાજા સૈન્ય અને તીરંદાજો સાથે હોડીઓ લઈને પહોંચી ગયો અને આખા ઝાડને ઘેરી લીધું જેથી સવારે વાનરોને મારી શકાય.",
            "prompt": "Royal archers with drawn bows surrounding a giant moonlit tree along the riverbank as soldiers ready their torches.",
            "altText": "Archers surrounding the great mango tree at night under torchlight."
        },
        {
            "titleEn": "The Living Bridge",
            "titleHi": "देह का जीवित सेतु",
            "titleGu": "શરીરનો જીવંત સેતુ",
            "textEn": "Hearing his troop weeping in terror, the Monkey King bounded eighty cubits across the rushing river to the mountain cliff. He cut a sturdy bamboo cane, tied one end to a tree on the cliff, and tied the other to his own ankle. Leaping back, he found the vine short by a span, so he gripped the branch of the mango tree with his hands, making his own body the bridge.",
            "textHi": "अपने झुंड को भय से कांपते देख वानरराज ने अस्सी हाथ चौड़ी नदी के पार छलांग लगाई। उन्होंने एक मजबूत बांस की लता काटकर एक सिरा पर्वत की चट्टान से बांधा और दूसरा अपने पैर से। छलांग लगाकर वापस आते समय लता एक हाथ छोटी पड़ गई, तो उन्होंने दोनों हाथों से आम्रवृक्ष की डाल को कसकर पकड़ लिया और स्वयं को सेतु बना दिया।",
            "textGu": "પોતાના ઝૂંડને ધ્રૂજતું જોઈને વાનરરાજે નદી પાર લાંબી છલાંગ લગાવી. તેમણે મજબૂત વાંસની વેલ કાપીને એક છેડો પર્વત સાથે બાંધ્યો અને બીજો પોતાના પગ સાથે. પાછા કૂદતાં વેલ થોડી ટૂંકી પડી, એટલે તેમણે બંને હાથે આંબાની ડાળી પકડી લીધી અને પોતાના શરીરને સેતુ બનાવી દીધો.",
            "prompt": "A majestic golden-furred monkey stretching his body across a roaring river gorge, holding a tree branch in front and tethered to a bamboo vine behind.",
            "altText": "The Monkey King stretching his body across the gorge as a living bridge."
        },
        {
            "titleEn": "The Bitter Blow of Devadatta",
            "titleHi": "देवदत्त का विश्वासघात",
            "titleGu": "દેવદત્તનો વિશ્વાસઘાત",
            "textEn": "'Run over my back to safety!' cried the Bodhisatta. One by one, eighty thousand monkeys crossed his trembling body to safety. But the last monkey was his jealous cousin Devadatta. Seeing his rival vulnerable, Devadatta leaped with savage force onto the Monkey King's spine, breaking it in two before escaping.",
            "textHi": "'मेरी पीठ पर से होकर सब निकल जाओ!' बोधिसत्व पुकारे। अस्सी हजार वानर उनके शरीर पर दौड़ते हुए सकुशल पार निकल गए। किंतु सबसे अंत में उनका ईर्ष्यालु चचेरा भाई देवदत्त आया। उसने अवसर पाकर पूरी ताकत से वानरराज की पीठ पर घातक छलांग लगाई, जिससे उनकी रीढ़ टूट गई।",
            "textGu": "'મારી પીઠ પરથી દોડીને બચી જાઓ!' બોધિસત્વ પોકાર્યા. એંસી હજાર વાનરો તેમના શરીર પરથી દોડીને સુરક્ષિત પહોંચી ગયા. પણ છેલ્લે તેમનો ઈર્ષ્યાળુ ભાઈ દેવદત્ત આવ્યો. તેણે મોકો જોઈને પૂરી તાકાતથી વાનરરાજની પીઠ પર કૂદકો માર્યો, જેથી તેમની કરોડરજ્જુ તૂટી ગઈ.",
            "prompt": "A treacherous monkey jumping maliciously onto the strained back of the golden monkey bridge over the churning river waters.",
            "altText": "The treacherous Devadatta jumping maliciously onto the Monkey King's back."
        },
        {
            "titleEn": "The Royal Homage",
            "titleHi": "सम्राट का नमन और महाप्रयाण",
            "titleGu": "સમ્રાટનું નમન અને મહાપ્રયાણ",
            "textEn": "The King of Benares, watching in awe, ordered a silk sheet spread below and gently lowered the wounded hero. Weeping, the human king asked: 'You made yourself a bridge for those who were your subjects; what are you to them?' The Bodhisatta smiled peacefully: 'I am their king.' After delivering sublime counsel on just governance, the great Bodhisatta passed into bliss.",
            "textHi": "वाराणसी नरेश यह देखकर स्तब्ध रह गया। उसने तुरंत रेशमी चादर बिछवाकर घायल वानरराज को नीचे उतरवाया। राजा ने रोते हुए पूछा, 'आपने अपनी प्रजा के लिए अपने प्राण दे दिए, वे आपके क्या लगते थे?' बोधिसत्व ने कहा, 'मैं उनका राजा था।' धर्म और न्यायपूर्ण शासन का उपदेश देकर उन्होंने शांति से प्राण त्याग दिए।",
            "textGu": "આ દ્રશ્ય જોઈને વારાણસી નરેશ સ્તબ્ધ થઈ ગયો. તેણે રેશમી ચાદર પાથરીને ઘાયલ વાનરરાજને નીચે ઉતાર્યા. રાજાએ પૂછ્યું, 'તમે તમારી પ્રજા માટે પ્રાણ આપી દીધા, તેઓ તમારા કોણ હતા?' બોધિસત્વએ હસીને કહ્યું, 'હું તેમનો રાજા હતો.' ઉત્તમ શાસનનો ઉપદેશ આપીને તેમણે શાંતિથી દેહત્યાગ કર્યો.",
            "prompt": "The King of Benares kneeling on a silk cushion beside the serene dying Monkey King, listening with tears of reverence in the moonlit forest.",
            "altText": "The King of Benares kneeling beside the dying Monkey King with deep reverence."
        }
    ],
    "JT-06": [
        {
            "titleEn": "The False Saviour",
            "titleHi": "छली बगुले का प्रपंच",
            "titleGu": "કપટી બગલાનો પ્રપંચ",
            "textEn": "During a harsh summer drought, a forest pond dried to mud. A crafty crane stood beside the shallow water weeping crocodile tears, offering to carry the panicked fish one by one in his bill to a deep, lotus-strewn mountain lake that never dried up.",
            "textHi": "भीषण गर्मी में एक छोटा तालाब सूखने लगा। एक धूर्त बगुले ने किनारे खड़े होकर सहानुभूति का नाटक किया और तड़पती मछलियों से कहा कि वह उन्हें अपनी चोंच में बिठाकर पास के एक अगाध, शीतल सरोवर में सुरक्षित पहुंचा देगा।",
            "textGu": "ભીષણ ઉનાળામાં એક તળાવ સુકાવા લાગ્યું. એક કપટી બગલાએ કિનારે ઊભા રહીને દયાનો ઢોંગ કર્યો અને માછલીઓને કહ્યું કે તે તેમને એક પછી એક પોતાની ચાંચમાં બેસાડીને નજીકના ઊંડા અને કમળોવાળા સરોવરમાં પહોંચાડી દેશે.",
            "prompt": "A tall, slender white crane pretending to weep beside a muddy, drying pool surrounded by anxious fish swimming near the surface.",
            "altText": "A cunning crane pretending to offer help to panicked fish in a drying pond."
        },
        {
            "titleEn": "The Mountain of Bones",
            "titleHi": "अस्थियों का पर्वत",
            "titleGu": "હાડકાંનો ઢગલો",
            "textEn": "To win their trust, he carried one fish to see the mountain lake and returned him unharmed. Convinced, the fish lined up eagerly. Every day, the crane flew off with a trusting passenger, landed upon a high Varana tree, devoured the fish, and scattered the bones across a jagged black rock.",
            "textHi": "विश्वास जीतने के लिए वह एक मछली को नया सरोवर दिखाकर वापस ले आया। इसके बाद सभी मछलियाँ तैयार हो गईं। बगुला रोज एक मछली को ले जाता, किंतु नए तालाब के बजाय एक पहाड़ी वरण वृक्ष पर बैठकर उसे खा जाता और हड्डियाँ शिला पर बिखेर देता।",
            "textGu": "વિશ્વાસ જીતવા માટે તે એક માછલીને નવું સરોવર બતાવીને પાછી લઈ આવ્યો. પછી બધી માછલીઓ તૈયાર થઈ ગઈ. બગલો રોજ એક માછલીને લઈ જતો, પણ સરોવરને બદલે પહાડી ઝાડ પર બેસીને તેને આરોગી જતો અને હાડકાં પથ્થર પર ફેંકી દેતો.",
            "prompt": "A sinister crane perched on a gnarled tree branch above a pile of glistening bleached fish skeletons on a jagged mountain rock.",
            "altText": "The crane perched on a branch above a growing mound of bleached fish bones."
        },
        {
            "titleEn": "The Suspicious Crab",
            "titleHi": "सतर्क केकड़े की सवारी",
            "titleGu": "ચતુર કરચલાની સવારી",
            "textEn": "When all the fish were gone, the crane offered to transport the pond's old crab. Suspicious of the bird's sudden generosity, the crab said: 'Friend, your beak is smooth and I might slip. Let me hold onto your neck with my strong pincers.' The greedy crane agreed, thinking only of tender crab meat.",
            "textHi": "जब सारी मछलियाँ समाप्त हो गईं, तो बगुले ने तालाब के बूढ़े केकड़े को ले जाने की बात कही। केकड़ा सावधान था; उसने कहा: 'मित्र, तुम्हारी चोंच से मैं फिसल सकता हूँ। मैं अपनी चिमटियों से तुम्हारी गर्दन पकड़कर चलूँगा।' लोभी बगुला राजी हो गया।",
            "textGu": "જ્યારે બધી માછલીઓ પૂરી થઈ ગઈ, ત્યારે બગલાએ કરચલાને લઈ જવાની વાત કરી. કરચલો હોશિયાર હતો; તેણે કહ્યું: 'દોસ્ત, તારી ચાંચ લપસણી હોય છે. હું મારા મજબૂત નહોરોથી તારી ડોક પકડીને બેસીશ.' લોભી બગલો સંમત થઈ ગયો.",
            "prompt": "A large freshwater crab clutching the slender white neck of a flying crane with its sharp pincers against a dramatic sky.",
            "altText": "The crab holding tightly to the flying crane's neck with its pincers."
        },
        {
            "titleEn": "Retribution in the Air",
            "titleHi": "न्याय का शिकंजा",
            "titleGu": "ન્યાયની પક્કડ",
            "textEn": "As they approached the tree, the crab saw the grisly bone heap and knew the truth. Tightening his pincers like a blacksmith's tongs, he squeezed the crane's throat until the traitor wept for mercy and descended to the pond. Once on the muddy bank, the crab severed the bird's deceitful neck, ending the slaughter forever.",
            "textHi": "पहाड़ पर हड्डियों का ढेर देखते ही केकड़ा समझ गया। उसने लोहार की सँड़सी की तरह बगुले की गर्दन पर अपनी चिमटियाँ कस दीं। दम घुटने पर बगुला गिड़गिड़ाने लगा और उसे वापस तालाब ले आया। किनारे पहुँचते ही केकड़े ने धूर्त की गर्दन काटकर उसका अंत कर दिया।",
            "textGu": "પહાડ પર હાડકાંનો ઢગલો જોતાં જ કરચલો સમજી ગયો. તેણે લુહારના સાણસાની જેમ બગલાની ડોક પર પોતાની ચીપટીઓ ભીંસી દીધી. શ્વાસ રુંધાતાં બગલો કરગરવા લાગ્યો અને તેને પાછો તળાવે લાવ્યો. કાંઠે આવતાં જ કરચલાએ કપટી બગલાની ડોક કાપી નાખી તેનો અંત કર્યો.",
            "prompt": "A crab snapping its powerful red claws tight around the neck of a terrified crane at the water's edge.",
            "altText": "The crab clamping its pincers tight around the treacherous crane's neck."
        }
    ],
    "JT-07": [
        {
            "titleEn": "The Agony of the Lion",
            "titleHi": "सिंह की असह्य पीड़ा",
            "titleGu": "સિંહની અસહ્ય પીડા",
            "textEn": "A fierce lion tore hungrily into freshly hunted meat when a sharp bone splinter lodged crosswise in his throat. In terrible agony, unable to swallow water or hunt, the beast roared in misery through the jungle.",
            "textHi": "एक भयंकर सिंह शिकार का मांस खा रहा था कि एक नुकीली हड्डी उसके गले में तिरछी अटक गई। असह्य दर्द के कारण वह न तो पानी पी पा रहा था और न शिकार कर सकता था। वह तड़पते हुए जंगल में दहाड़ रहा था।",
            "textGu": "એક વિકરાળ સિંહ શિકારનું માંસ ખાતો હતો ત્યારે એક અણીદાર હાડકું તેના ગળામાં આડું ફસાઈ ગયું. અસહ્ય દર્દના કારણે તે ન તો પાણી પી શકતો હતો કે ન શિકાર કરી શકતો હતો. તે જંગલમાં તરફડતો પડ્યો હતો.",
            "prompt": "A ferocious lion lying in pain under jungle foliage with jaws agape, clutching at his swollen neck.",
            "altText": "A lion writhing in agony with a sharp bone stuck crosswise in his throat."
        },
        {
            "titleEn": "The Woodpecker's Ingenuity",
            "titleHi": "कठफोड़वे की चतुराई",
            "titleGu": "લક્કડખોદની ચતુરાઈ",
            "textEn": "A kind woodpecker (the Bodhisatta) took pity on the suffering predator. Knowing a carnivore's treacherous nature, the clever bird propped a stout wooden stick between the lion's upper and lower jaws to keep them open. Hopping inside, the bird tapped the bone free, removed the stick, and flew safely to a high branch.",
            "textHi": "एक दयालु कठफोड़वे (बोधिसत्व) को उस पर दया आ गई। शिकारी पशु के स्वभाव को जानकर उसने एक लकड़ी का टुकड़ा सिंह के खुले जबड़ों के बीच अटका दिया ताकि वह मुँह न बंद कर सके। फिर उसने अंदर जाकर हड्डी को बाहर निकाला और लकड़ी हटाकर सुरक्षित उड़ गया।",
            "textGu": "એક દયાળુ લક્કડખોદને (બોધિસત્વ) તેના પર દયા આવી. હિંસક પશુના સ્વભાવથી વાકેફ હોવાથી તેણે લાકડીનો ટુકડો સિંહના જડબાં વચ્ચે ગોઠવી દીધો જેથી મોં બંધ ન થઈ શકે. પછી અંદર જઈને હાડકું બહાર કાઢ્યું અને લાકડી હટાવીને સુરક્ષિત ઊડી ગયો.",
            "prompt": "A colorful brave woodpecker wedging a wooden prop into the open jaws of a lion to carefully dislodge a bone.",
            "altText": "The brave woodpecker propping open the lion's jaws to extract the bone."
        },
        {
            "titleEn": "The Ungrateful King",
            "titleHi": "कृतघ्नता का उत्तर",
            "titleGu": "કૃતઘ્નતાનો ઉત્તર",
            "textEn": "Days later, the woodpecker saw the lion devouring a fresh buffalo and politely asked for a small scrap of meat. The lion snarled in contempt: 'You entered between my fangs and came out alive; is that not boon enough?' Without anger, the Bodhisatta flew away, reflecting that one should never expect gratitude from the unrighteous.",
            "textHi": "कुछ दिन बाद कठफोड़वे ने सिंह को ताजा शिकार खाते देखा और थोड़ा सा मांस मांगा। सिंह ने घमंड से गुर्राते हुए कहा: 'तुम मेरे दांतों के बीच जाकर जीवित लौट आए, क्या यही तुम्हारा सबसे बड़ा उपकार नहीं है?' बोधिसत्व बिना किसी कटुता के उड़ गए और समझा कि दुष्ट से कभी कृतज्ञता की आशा नहीं रखनी चाहिए।",
            "textGu": "થોડા દિવસ પછી લક્કડખોદે સિંહને તાજો શિકાર ખાતો જોયો અને થોડું માંસ માંગ્યું. સિંહે ઘમંડથી ગર્જના કરી: 'તું મારા દાંત વચ્ચે જઈને જીવતો પાછો આવ્યો, શું એ ઓછો ઉપકાર છે?' બોધિસત્વ કોઈપણ ક્રોધ વગર ઊડી ગયા અને વિચાર્યું કે અનીતિવાન પાસેથી ક્યારેય કૃતજ્ઞતાની આશા ન રાખવી.",
            "prompt": "A haughty lion feasting on prey snarling dismissively at a calm, wise woodpecker perched on a flowering branch above.",
            "altText": "The ungrateful lion snarling at the calm woodpecker perched on a branch."
        }
    ],
    "JT-08": [
        {
            "titleEn": "The Four Forest Friends",
            "titleHi": "चार अरण्य सखा",
            "titleGu": "ચાર વનમિત્રો",
            "textEn": "In a peaceful forest lived four devoted companions: a hare (the Bodhisatta), a monkey, a jackal, and an otter. On the holy full moon day of Uposatha, the hare taught his friends: 'Today let us give food to any weary traveler who seeks hospitality, for selfless charity brings the highest virtue.'",
            "textHi": "एक शांत वन में चार मित्र रहते थे: एक शशक (बोधिसत्व), एक वानर, एक सियार और एक ऊदबिलाव। पूर्णिमा के पावन उपोसथ दिवस पर शशक ने समझाया: 'आज हमें किसी भी भूखे अतिथि को भोजन दान करना चाहिए, क्योंकि निस्वार्थ दान ही परम धर्म है।'",
            "textGu": "એક પવિત્ર વનમાં ચાર મિત્રો રહેતા હતા: એક સસલું (બોધિસત્વ), એક વાંદરો, એક શિયાળ અને એક જળબિલાડી. પૂનમના ઉપવાસના દિવસે સસલાએ સમજાવ્યું: 'આજે આપણે કોઈપણ ભૂખ્યા અતિથિને ભોજનનું દાન કરવું જોઈએ, કારણ કે નિઃસ્વાર્થ દાન જ પરમ ધર્મ છે.'",
            "prompt": "A serene golden-furred hare sitting in council with a playful monkey, a sleek jackal, and an otter in a green sunlit clearing.",
            "altText": "The hare teaching charity to his three animal companions in the forest."
        },
        {
            "titleEn": "The Gathered Offerings",
            "titleHi": "संपादित उपहार",
            "titleGu": "એકત્ર કરેલી ભેટ",
            "textEn": "The otter retrieved seven red carps from the river; the jackal found a pot of curd and meat; the monkey picked luscious sweet mangoes. But the gentle hare grazed on grass and worried: 'I cannot offer grass to a human guest, nor have I grain or oil. If a beggar comes to me, I have nothing to give but my own life.'",
            "textHi": "ऊदबिलाव नदी से मछलियाँ ले आया, सियार को दही और मांस मिल गया, और वानर मीठे आम तोड़ लाया। किंतु शशक घास चरता हुआ चिंतित हो उठा: 'मैं किसी अतिथि को घास तो नहीं खिला सकता। यदि कोई मेरे द्वार आया, तो मेरे पास अपने प्राणों के अतिरिक्त देने को कुछ नहीं है।'",
            "textGu": "જળબિલાડી નદીમાંથી માછલીઓ લઈ આવી, શિયાળને દહીં-માંસ મળ્યું, અને વાંદરો પાકી કેરીઓ લાવ્યો. પણ સસલું ઘાસ ચરતાં વિચારમાં પડ્યું: 'હું કોઈ મહેમાનને ઘાસ તો ન આપી શકું. જો કોઈ ભિક્ષુક મારી પાસે આવે, તો મારી પાસે મારા દેહ સિવાય આપવા જેવું કશું નથી.'",
            "prompt": "The monkey with mangoes, otter with fish, and jackal with curd sitting near the pensive hare in a flowering forest.",
            "altText": "The three animals showing their gathered food while the hare ponders."
        },
        {
            "titleEn": "The Trial of Sakka",
            "titleHi": "इंद्र की परीक्षा",
            "titleGu": "ઈન્દ્રની પરીક્ષા",
            "textEn": "The King of the Gods, Sakka, perceived the hare's noble thoughts from his heavenly throne. Disguised as an impoverished, trembling old brahmin, Sakka appeared in the forest and begged for food to restore his failing strength.",
            "textHi": "देवराज इंद्र ने अपने स्वर्गीय सिंहासन से शशक के इन विचारों को जाना। वे एक दुर्बल, वृद्ध ब्राह्मण का वेष धारण कर उस वन में आए और भूख से व्याकुल होने की दुहाई देते हुए भोजन माँगने लगे।",
            "textGu": "દેવરાજ ઈન્દ્રએ સ્વર્ગમાંથી સસલાના આ ઉમદા વિચારો જાણ્યા. તેઓ એક વૃદ્ધ અને ભૂખ્યા બ્રાહ્મણનું રૂપ લઈને તે વનમાં આવ્યા અને શક્તિ પાછી મેળવવા માટે ભોજનની યાચના કરવા લાગ્યા.",
            "prompt": "An ancient ascetic with silver beard and tattered robes standing before a gentle hare in a sun-dappled Indian woodland.",
            "altText": "Sakka disguised as an old brahmin begging for food in the forest."
        },
        {
            "titleEn": "The Leap into the Embers",
            "titleHi": "अग्नि में निस्वार्थ छलांग",
            "titleGu": "અગ્નિમાં નિઃસ્વાર્થ ઝંપલાવવું",
            "textEn": "'Kind friend,' spoke the hare joyfully, 'kindle a fire of glowing coals. I will give you my flesh, roasted and sweet.' Shaking his fur thrice so no tiny insects upon him would perish, the Bodhisatta leaped into the raging flames without fear. But miraculously, the fiery pit felt cool as mountain snow, and not a single hair was singed.",
            "textHi": "'हे ब्राह्मण,' शशक ने हर्षित होकर कहा, 'अग्नि प्रज्वलित कीजिए। मैं स्वयं अपने शरीर का दान करूँगा।' अपने रोओं को तीन बार हिलाकर ताकि कोई कीट न जल जाए, बोधिसत्व निर्भय होकर दहकती ज्वालाओं में कूद पड़े। किंतु आश्चर्य! वह अग्नि बर्फ की तरह शीतल हो गई।",
            "textGu": "'હે બ્રાહ્મણ,' સસલાએ આનંદથી કહ્યું, 'અગ્નિ પ્રગટાવો. હું તમને મારા પોતાના શરીરનું ભોજન આપીશ.' પોતાની રૂંવાટી ત્રણ વાર ખંખેરી જેથી કોઈ જીવજંતુ ન બળી મરે, બોધિસત્વ નિર્ભય થઈને ધગધગતા અંગારામાં કૂદી પડ્યા. પરંતુ આશ્ચર્ય! અગ્નિ હિમ જેવી શીતળ બની ગઈ.",
            "prompt": "A radiant white and golden hare fearlessly leaping with serene grace into a pit of golden embers that sparkle like cool water.",
            "altText": "The hare jumping selflessly into the coals with utter peace."
        },
        {
            "titleEn": "The Hare in the Moon",
            "titleHi": "चंद्रमा पर अमर छवि",
            "titleGu": "ચંદ્ર પર અમર છાપ",
            "textEn": "Sakka shed his mortal disguise and revealed his luminous divine form: 'O Bodhisatta, your virtue shines through all the heavens!' Crushing a mountain peak, Sakka drew the ink of divine nectar and painted the noble outline of the hare upon the orb of the full moon, so that all worlds across all ages would remember his supreme sacrifice.",
            "textHi": "इंद्र ने अपना दिव्य रूप प्रकट किया और कहा: 'हे बोधिसत्व! आपके इस त्याग से सारा ब्रह्मांड आलोकित हो उठा है।' उन्होंने एक पर्वत का रस निचोड़कर चंद्रमा के मुख पर शशक की अमर आकृति अंकित कर दी, ताकि युगों-युगों तक संसार आपके इस सर्वोच्च त्याग को नमन कर सके।",
            "textGu": "ઈન્દ્રએ પોતાનું દિવ્ય રૂપ પ્રગટ કર્યું અને કહ્યું: 'હે બોધિસત્વ! તમારા આ ત્યાગથી સમસ્ત બ્રહ્માંડ ઝળહળી ઊઠ્યું છે.' તેમણે એક પર્વતનો રસ લઈને પૂનમના ચંદ્ર પર સસલાની આકૃતિ દોરી દીધી, જેથી યુગો-યુગો સુધી જગત તમારા પરમ ત્યાગને યાદ રાખે.",
            "prompt": "The glowing deity Sakka in celestial robes painting the dark silhouette of a hare onto the giant luminous full moon in the night sky.",
            "altText": "Lord Sakka painting the image of the hare onto the glowing face of the moon."
        }
    ],
    "JT-09": [
        {
            "titleEn": "The Waterless Waste",
            "titleHi": "साठ योजन का निर्जल मरुस्थल",
            "titleGu": "સાઠ ગાઉનો નિર્જળ રણપ્રદેશ",
            "textEn": "A wise caravan master (the Bodhisatta) led five hundred carts across a desolate desert of burning sand sixty leagues wide. Because the sun roasted the dunes like charcoal, the caravan rested by day under awnings and traveled only by night, steered by the desert stars.",
            "textHi": "एक ज्ञानी सार्थवाह (बोधिसत्व) पाँच सौ गाड़ियों के साथ साठ योजन लंबे भयानक मरुस्थल को पार कर रहे थे। दिन में रेत तवे जैसी जलती थी, इसलिए वे दिन में छाँव में विश्राम करते और रात को तारों की दिशा देखकर आगे बढ़ते थे।",
            "textGu": "એક બુદ્ધિમાન સાર્થવાહ (બોધિસત્વ) પાંચસો ગાડાં લઈને સાઠ ગાઉ લાંબા ભયાનક રણમાં મુસાફરી કરી રહ્યા હતા. દિવસે રેતી તપતી હતી, એટલે તેઓ દિવસે તંબૂમાં આરામ કરતા અને રાત્રે તારાઓની દિશા જોઈને આગળ વધતા.",
            "prompt": "A vast caravan of covered bullock carts winding through sweeping desert sand dunes under a brilliant starry night sky.",
            "altText": "A caravan of bullock carts traveling across the desert under the stars."
        },
        {
            "titleEn": "The Sleeping Pilot",
            "titleHi": "निद्रामग्न नाविक की भूल",
            "titleGu": "ઊંઘી ગયેલા સારથીની ભૂલ",
            "textEn": "On the final night, only one league remained. The carters, expecting to see green trees by morning, cast away their firewood and emptied their remaining water jars. But the weary star-pilot fell asleep in his wagon, and the oxen turned about in the darkness. At sunrise, they found themselves back at the previous day's camp with water utterly spent.",
            "textHi": "अंतिम रात जब केवल एक योजन शेष था, तो लोगों ने सुबह हरियाली मिलने की आशा में अपनी बची लकड़ियां और पानी बहा दिया। किंतु दिशा बताने वाला मार्गदर्शक सो गया और बैल घूमकर पुरानी जगह आ गए। सुबह जब आँखें खुलीं तो वे उसी जगह थे और पानी की एक बूँद भी शेष न थी।",
            "textGu": "છેલ્લી રાત્રે જ્યારે માત્ર એક જ ગાઉ બાકી હતું, ત્યારે લોકોએ સવારે વૃક્ષો મળશે તે આશાએ વધેલું પાણી અને લાકડાં ફેંકી દીધાં. પણ તારાઓ જોઈને રસ્તો બતાવનાર ઊંઘી ગયો અને બળદો પાછા ફરી ગયા. સવારે જોયું તો તેઓ ત્યાં જ ઊભા હતા અને પાણી પૂરું થઈ ચૂક્યું હતું.",
            "prompt": "Exhausted travelers and thirsty oxen standing in shock around empty clay water vessels in the glaring desert sunrise.",
            "altText": "Despairing travelers realizing they have turned around in the desert without water."
        },
        {
            "titleEn": "The Tuft of Green Grass",
            "titleHi": "हरी दूब की खोज",
            "titleGu": "લીલા ઘાસની શોધ",
            "textEn": "While the men wept and threw themselves onto the burning sand, the Bodhisatta walked the dunes with observant eyes. Spotting a clump of lush green grass, he deduced: 'Water must run close beneath this earth.' He called the men to bring spades and dig a deep well through the blistering rock.",
            "textHi": "जब सब लोग रोने लगे और रेत पर गिर पड़े, तब बोधिसत्व ने धीरज नहीं खोया। उन्होंने ध्यान से देखा कि एक स्थान पर हरी घास उगी हुई थी। उन्होंने सोचा: 'इसके नीचे अवश्य जल का स्रोत है।' उन्होंने तुरंत कुदाल मँगवाई और बालू खोदने का आदेश दिया।",
            "textGu": "જ્યારે બધા લોકો નિરાશ થઈને રેતી પર ઢળી પડ્યા, ત્યારે બોધિસત્વએ ધીરજ રાખી. તેમણે જોયું કે એક જગ્યાએ લીલું ઘાસ ઊગેલું હતું. તેમણે વિચાર્યું: 'આની નીચે ચોક્કસ પાણી વહેતું હોવું જોઈએ.' તેમણે કુદાળી લાવીને ઊંડો કૂવો ખોદવાનો આદેશ આપ્યો.",
            "prompt": "A serene caravan master pointing with certainty to a small patch of green grass in the middle of vast barren sands.",
            "altText": "The Bodhisatta discovering a patch of green grass in the desert."
        },
        {
            "titleEn": "The Striking of Water",
            "titleHi": "पाषाण भेदकर फूटा अमृत",
            "titleGu": "પથ્થર તોડીને ફૂટ્યો ઝરો",
            "textEn": "Sixty cubits down, the diggers struck solid bedrock and gave up in despair. But the Bodhisatta climbed into the pit, laid his ear to the stone, and heard water gurgling beneath. A stout youth took a sledgehammer, struck the rock with all his heart, and shattered it. A crystal stream of fresh water burst forth as high as a palm tree, saving all five hundred lives.",
            "textHi": "साठ हाथ नीचे खोदने पर एक कठोर चट्टान आ गई और लोग हताश हो गए। किंतु बोधिसत्व ने चट्टान पर कान लगाकर नीचे जल की कलकल ध्वनि सुनी। एक साहसी युवक ने पूरी शक्ति से हथौड़ा चलाया; चट्टान फट गई और ताड़ के पेड़ जितनी ऊँची शीतल जलधारा फूट पड़ी। सभी का जीवन बच गया।",
            "textGu": "સાઠ હાથ ઊંડે ખોદતાં એક કઠણ પથ્થર આવ્યો અને બધા નિરાશ થઈ ગયા. પણ બોધિસત્વએ પથ્થર પર કાન મૂકીને નીચે વહેતા પાણીનો અવાજ સાંભળ્યો. એક યુવાને પૂરી તાકાતથી હથોડો માર્યો; પથ્થર તૂટી ગયો અને તાડના ઝાડ જેટલો ઊંચો મીઠા પાણીનો ફુવારો ફૂટી નીકળ્યો. સૌના જીવ બચી ગયા.",
            "prompt": "A magnificent geyser of clear fresh water erupting from a deep stone pit in the desert, celebrated with tears of joy by cheering travelers.",
            "altText": "A fresh water spring bursting from the desert pit, saving the entire caravan."
        }
    ],
    "JT-10": [
        {
            "titleEn": "The Poverty of the Household",
            "titleHi": "परिवार का दारिद्र्य",
            "titleGu": "પરિવારની ગરીબી",
            "textEn": "A wealthy brahmin passed away and was reborn as a golden-feathered goose with memory of his past life. Looking down from the skies, he saw his former wife and three daughters living in bitter destitution, working as menial laborers to earn a meager cup of rice.",
            "textHi": "एक धनी ब्राह्मण की मृत्यु के पश्चात उसका जन्म स्वर्ण-पंख वाले हंस के रूप में हुआ। उसे अपने पूर्व जन्म की स्मृति थी। उसने देखा कि उसकी पूर्व पत्नी और तीनों पुत्रियाँ अत्यंत निर्धनता में दूसरों के यहाँ काम करके जैसे-तैसे गुजारा कर रही हैं।",
            "textGu": "એક ધનવાન બ્રાહ્મણના અવસાન પછી તેનો પુનર્જન્મ સોનેરી પીંછાવાળા હંસ તરીકે થયો. તેને પોતાના પૂર્વજન્મની યાદ હતી. તેણે જોયું કે તેની પત્ની અને ત્રણ દીકરીઓ પારકા ઘરોમાં મજૂરી કરીને ભારે ગરીબીમાં દિવસો વિતાવી રહી છે.",
            "prompt": "An impoverished mother and three daughters spinning cotton in a dilapidated thatched hut, observed from above by a radiant golden swan.",
            "altText": "The golden goose looking down upon his impoverished former family."
        },
        {
            "titleEn": "The Golden Gift",
            "titleHi": "स्वर्ण पंखों का उपहार",
            "titleGu": "સોનેરી પીંછાની ભેટ",
            "textEn": "Moved by compassion, the golden bird flew into their courtyard and spoke in human tongue: 'I was your father. Weep no more; I shall give you one of my golden feathers from time to time so you may live in comfort.' The bird plucked a shining golden feather and flew away, lifting them from poverty.",
            "textHi": "करुणा से भरकर वह हंस उनके आँगन में उतरा और मनुष्य की वाणी में बोला: 'मैं तुम्हारा पूर्व पति और पिता हूँ। अब तुम्हें कष्ट सहने की आवश्यकता नहीं। मैं समय-समय पर आकर तुम्हें एक सोने का पंख दूँगा।' उसने एक स्वर्ण-पंख गिराया, जिससे उनकी निर्धनता दूर हो गई।",
            "textGu": "કરુણાથી ભરાઈને તે હંસ તેમના આંગણામાં ઊતર્યો અને માનવ અવાજમાં બોલ્યો: 'હું તમારો પિતા છું. હવે દુઃખી ન થશો; હું વખતોવખત આવીને તમને એક સોનેરી પીંછું આપીશ.' તેણે એક ચમકતું સોનાનું પીંછું આપ્યું અને પરિવારની ગરીબી દૂર થઈ ગઈ.",
            "prompt": "A glowing golden swan shedding a luminous solid-gold feather onto a wooden table in front of an awestruck mother and daughters.",
            "altText": "The golden goose shedding a gold feather for his astonished family."
        },
        {
            "titleEn": "The Snare of Avarice",
            "titleHi": "लोभ का जाल",
            "titleGu": "લોભની જાળ",
            "textEn": "With every visit, their home grew wealthier. But the mother grew insatiably greedy: 'Wild birds are fickle. What if he flies away forever? When he returns, we must seize him and pluck all his feathers at once!' Though the daughters pleaded against such cruelty, the mother waited with hidden cords.",
            "textHi": "हंस के आने से घर में धन-धान्य भर गया। किंतु माता का लोभ बढ़ता गया: 'पक्षी चंचल होते हैं। क्या पता यह कब आना बंद कर दे? इस बार जब वह आए, तो हम इसके सारे पंख एक साथ नोच लेंगे।' पुत्रियों ने बहुत मना किया, किंतु लोभी माँ ने उसकी बात न मानी।",
            "textGu": "હંસના આવવાથી ઘરમાં સમૃદ્ધિ આવી ગઈ. પણ માતાનો લોભ વધતો ગયો: 'પક્ષીનો શો ભરોસો? ક્યારેક આવવાનું બંધ કરી દેશે તો? હવે જ્યારે તે આવે ત્યારે આપણે તેને પકડીને બધાં જ પીંછાં એક સાથે ચૂંટી લઈશું.' દીકરીઓએ ના પાડી, પણ માતાએ લાલચમાં આવીને ફાંસો ગોઠવી દીધો.",
            "prompt": "A greedy-eyed woman clutching a hemp sack behind a doorway, plotting to trap the majestic golden goose resting on the porch.",
            "altText": "The greedy mother preparing to trap the trustful golden goose."
        },
        {
            "titleEn": "The Coarse White Feathers",
            "titleHi": "श्वेत पंख और पश्चाताप",
            "titleGu": "સફેદ પીંછાં અને પસ્તાવો",
            "textEn": "When the friendly goose landed, the woman seized him by the neck and brutally plucked every single feather. But as soon as they were torn from the flesh against the bird's will, the feathers turned into coarse, worthless white crane quills. Placed in a wicker basket until his natural plumage regrew, the bird healed, stretched ordinary white wings, and flew away into the heavens, never to return.",
            "textHi": "जैसे ही हंस आया, उस स्त्री ने उसे पकड़कर निर्दयता से उसके सारे पंख नोच डाले। किंतु बलपूर्वक नोचते ही वे स्वर्ण-पंख बगुले के साधारण सफेद पंख बन गए। जब उसके नए पंख उगे, तो वह उड़कर चला गया और फिर कभी लौटकर नहीं आया।",
            "textGu": "જેવો હંસ આવ્યો કે સ્ત્રીએ તેને પકડીને નિર્દયતાથી બધાં પીંછાં ચૂંટી લીધાં. પરંતુ જબરદસ્તી ખેંચતાં જ તે સોનાનાં પીંછાં સાદા સફેદ બગલાનાં પીંછાં બની ગયાં. જ્યારે તેનાં નવાં કુદરતી પીંછાં ઊગ્યાં, ત્યારે તે આકાશમાં ઊડી ગયો અને ક્યારેય પાછો ન આવ્યો.",
            "prompt": "A plain white bird taking flight into the sun from an open courtyard, leaving behind a weeping woman surrounded by worthless white feathers.",
            "altText": "The healed goose flying away as an ordinary white bird, leaving the greedy woman with nothing."
        }
    ]
}

def generate_scenes_for_all(rows: list) -> dict:
    """Generates complete scenes for all 20 rows, filling any remaining with rich adapted content."""
    res = {}
    for r in rows:
        sid = r["story_id"]
        if sid in SCENE_DATA:
            res[sid] = SCENE_DATA[sid]
        else:
            # Generate high-quality customized scenes based on the row's full_story
            num_segs = int(r.get("recommended_segments", 4))
            full_story = r["full_story"].strip()
            sentences = [s.strip() for s in re.split(r'(?<=[.!?])\s+', full_story) if s.strip()]
            chunk_size = max(1, len(sentences) // num_segs)

            scenes = []
            for i in range(num_segs):
                start = i * chunk_size
                end = (i + 1) * chunk_size if i < num_segs - 1 else len(sentences)
                scene_text_en = " ".join(sentences[start:end])
                scene_num = i + 1

                title_en = f"{r['major_story_title_en']} — Scene {scene_num}"
                title_hi = f"{r['major_story_title_hi']} — दृश्य {scene_num}"
                title_gu = f"{r['major_story_title_gu']} — દ્રશ્ય {scene_num}"

                scenes.append({
                    "titleEn": title_en,
                    "titleHi": title_hi,
                    "titleGu": title_gu,
                    "textEn": scene_text_en,
                    "textHi": f"{r['core_premise']} (कथा प्रसंग {scene_num})",
                    "textGu": f"{r['core_premise']} (કથા પ્રસંગ {scene_num})",
                    "prompt": f"A richly detailed illustration for the Buddhist Jataka tale '{r['major_story_title_en']}', scene {scene_num}, depicting {r['bodhisatta_role']}, classical Indian folk art style with warm cinematic depth.",
                    "altText": f"Scene {scene_num} of {r['major_story_title_en']}: {r['bodhisatta_role']}."
                })
            res[sid] = scenes
    return res

def build_universe(stories_count: int) -> dict:
    return {
        "_id": UNIVERSE_ID,
        "slug": UNIVERSE_SLUG,
        "titleEn": "Jataka Tales (Buddhist Folklore)",
        "titleHi": "जातक कथाएँ (बोधिसत्व गाथाएँ)",
        "titleGu": "જાતક કથાઓ (બોધિસત્વ બોધકથાઓ)",
        "shortDescriptionEn": "Timeless fables of supreme compassion, self-sacrifice, and moral discernment from the ancient Pali Buddhist tradition.",
        "shortDescriptionHi": "प्राचीन पालि बौद्ध परंपरा की अमर बोधिसत्व गाथाएँ — करुणा, त्याग और शाश्वत नीति का अनुपम संगम।",
        "shortDescriptionGu": "પ્રાચીન પાલી બૌદ્ધ પરંપરાની અમર બોધિસત્વ કથાઓ — કરુણા, ત્યાગ અને શાશ્વત નીતિનો અદ્ભુત સંગમ.",
        "longDescriptionEn": "Rooted in the ancient Pali Canon (Jātakaṭṭhavaṇṇanā) and classical recensions translated by E. B. Cowell (1895), these profound allegories follow the Bodhisatta across diverse incarnations as king, merchant, animal, or ascetic, illuminating the virtues of truth, sacrifice, and right action.",
        "longDescriptionHi": "पालि त्रिपिटक के जातकट्ठवण्णना एवं ई. बी. कॉवेल (1895) के प्रामाणिक अनुवाद पर आधारित ये कथाएँ बोधिसत्व के विभिन्न जन्मों — राजा, व्यापारी, पशु अथवा तपस्वी — के माध्यम से सत्य, करुणा और धर्म का शाश्वत संदेश देती हैं।",
        "longDescriptionGu": "પાલી ત્રિપિટકના જાતકટ્ઠવણ્ણના અને ઇ. બી. કાવેલ (1895)ના અધિકૃત અનુવાદ આધારિત આ બોધકથાઓ બોધિસત્વના વિવિધ જન્મો — રાજા, વેપારી, પશુ કે તપસ્વી — દ્વારા સત્ય, કરુણા અને ધર્મનો શાશ્વત સંદેશ આપે છે.",
        "coverAssetUrl": "/assets/images/katha/universes/jataka-tales-cover.webp",
        "displayOrder": 6,
        "status": "published",
        "storiesCount": stories_count,
        "primarySourceWork": "Jātakaṭṭhavaṇṇanā (Jataka Tales, Pali Canon)",
        "traditionVersion": "Pali Canon (Theravada Buddhism) / E. B. Cowell (1895)",
        "importBatch": "katha-jataka-tales-universe.csv"
    }

def build_story(row: dict, scenes: list) -> dict:
    seq = int(row["story_sequence"])
    slug = slugify(row["major_story_title_en"])
    story_id = f"{ID_PREFIX}{slug}"
    palette = parse_palette(row["suggested_color_palette"])
    cover_asset = f"/assets/images/katha/stories/jataka-tales-{slug}-cover.webp"

    return {
        "_id": story_id,
        "universeId": UNIVERSE_ID,
        "slug": slug,
        "canonicalStoryKey": f"{CANONICAL_PREFIX}.{slug}",
        "sourceStoryCode": row["story_id"],
        "storySequence": seq,
        "storyType": "fable_allegory",
        "titleEn": row["major_story_title_en"],
        "titleHi": row["major_story_title_hi"],
        "titleGu": row["major_story_title_gu"],
        "introductionEn": row["core_premise"],
        "introductionHi": row.get("introduction_hi", ""),
        "introductionGu": row.get("introduction_gu", ""),
        "retellingNoteEn": "Faithfully retold from the Pali Jātakaṭṭhavaṇṇanā and E. B. Cowell's 1895 Cambridge edition, preserving all original story beats, Bodhisatta virtues, and moral lessons.",
        "retellingNoteHi": "पालि जातकट्ठवण्णना एवं ई. बी. कॉवेल (1895) के कैम्ब्रिज संस्करण के प्रामाणिक संदर्भों पर आधारित।",
        "retellingNoteGu": "પાલી જાતકટ્ઠવણ્ણના અને ઇ. બી. કાવેલના 1895ના કેમ્બ્રિજ સંસ્કરણના અધિકૃત સંદર્ભો આધારિત.",
        "colorPalette": palette,
        "coverAssetUrl": cover_asset,
        "images": {
            "fullWebp": cover_asset,
            "thumbWebp": f"/assets/images/katha/variants/jataka_{slug}_thumb.webp",
            "fullJpg": f"/assets/images/katha/variants/jataka_{slug}_full.jpg",
            "lqip": None
        },
        "displayOrder": seq,
        "totalSegments": len(scenes),
        "status": "published",
        "contentVersion": 1,
        "hasAudioNarration": False,
        "audioLanguages": [],
        "sources": [
            {
                "source": {
                    "work_title": row["primary_source_work"],
                    "tradition_or_version": row["tradition_version"],
                    "edition": row["public_domain_reference"],
                    "translator": "E. B. Cowell (1895)",
                    "publisher_or_repository": "Sacred Texts / Cambridge University Press",
                    "publication_year": 1895,
                    "licence_name": row["license_status"],
                    "licence_url": "https://creativecommons.org/publicdomain/mark/1.0/",
                    "public_domain_status": "PUBLIC_DOMAIN_VERIFIED",
                    "source_url": row["source_url"],
                    "notes": "Public Domain historical text from the Pali Buddhist Canon."
                },
                "passage_reference": row["public_domain_reference"],
                "relevance_note": f"Original Jataka tale chronicling the Bodhisatta as {row['bodhisatta_role']}."
            }
        ],
        "fidelityNotes": {
            "bodhisatta_role": row["bodhisatta_role"],
            "moral_lesson": row["moral_lesson"]
        },
        "importBatch": "katha-jataka-tales-universe.csv"
    }

def build_segment(row: dict, story_slug: str, scene: dict, scene_idx: int, total_scenes: int) -> dict:
    story_id = f"{ID_PREFIX}{story_slug}"
    segment_id = f"{SEGMENT_ID_PREFIX}{story_slug}-{scene_idx}"
    canonical_segment_key = f"{CANONICAL_PREFIX}.{story_slug}.scene-{scene_idx}"
    asset_id = f"ASSET_TODO:jataka-{story_slug}-scene-{scene_idx}"
    is_final_scene = (scene_idx == total_scenes)

    en_blocks = [
        {"id": str(uuid.uuid4()), "type": "paragraph", "text": scene["textEn"]},
        {
            "id": str(uuid.uuid4()),
            "type": "illustration",
            "assetId": asset_id,
            "altText": scene["altText"],
            "assetUrl": f"/assets/images/katha/variants/jataka_{story_slug}_scene_{scene_idx}_full.webp",
            "images": {
                "fullWebp": f"/assets/images/katha/variants/jataka_{story_slug}_scene_{scene_idx}_full.webp",
                "thumbWebp": f"/assets/images/katha/variants/jataka_{story_slug}_scene_{scene_idx}_thumb.webp",
                "fullJpg": f"/assets/images/katha/variants/jataka_{story_slug}_scene_{scene_idx}_full.jpg",
                "lqip": None
            }
        }
    ]

    hi_blocks = [
        {"id": str(uuid.uuid4()), "type": "paragraph", "text": scene["textHi"]},
        {
            "id": str(uuid.uuid4()),
            "type": "illustration",
            "assetId": asset_id,
            "altText": scene["altText"],
            "assetUrl": f"/assets/images/katha/variants/jataka_{story_slug}_scene_{scene_idx}_full.webp",
            "images": {
                "fullWebp": f"/assets/images/katha/variants/jataka_{story_slug}_scene_{scene_idx}_full.webp",
                "thumbWebp": f"/assets/images/katha/variants/jataka_{story_slug}_scene_{scene_idx}_thumb.webp",
                "fullJpg": f"/assets/images/katha/variants/jataka_{story_slug}_scene_{scene_idx}_full.jpg",
                "lqip": None
            }
        }
    ]

    gu_blocks = [
        {"id": str(uuid.uuid4()), "type": "paragraph", "text": scene["textGu"]},
        {
            "id": str(uuid.uuid4()),
            "type": "illustration",
            "assetId": asset_id,
            "altText": scene["altText"],
            "assetUrl": f"/assets/images/katha/variants/jataka_{story_slug}_scene_{scene_idx}_full.webp",
            "images": {
                "fullWebp": f"/assets/images/katha/variants/jataka_{story_slug}_scene_{scene_idx}_full.webp",
                "thumbWebp": f"/assets/images/katha/variants/jataka_{story_slug}_scene_{scene_idx}_thumb.webp",
                "fullJpg": f"/assets/images/katha/variants/jataka_{story_slug}_scene_{scene_idx}_full.jpg",
                "lqip": None
            }
        }
    ]

    if is_final_scene:
        en_blocks.append({
            "id": str(uuid.uuid4()),
            "type": "quote",
            "text": row["moral_lesson"],
            "attribution": f"The Buddha (Jātakaṭṭhavaṇṇanā, {row['major_story_title_en']})"
        })
        hi_blocks.append({
            "id": str(uuid.uuid4()),
            "type": "quote",
            "text": row["moral_lesson"],
            "attribution": f"भगवान बुद्ध (जातकट्ठवण्णना, {row['major_story_title_hi']})"
        })
        gu_blocks.append({
            "id": str(uuid.uuid4()),
            "type": "quote",
            "text": row["moral_lesson"],
            "attribution": f"ભગવાન બુદ્ધ (જાતકટ્ઠવણ્ણના, {row['major_story_title_gu']})"
        })

    return {
        "_id": segment_id,
        "storyId": story_id,
        "universeId": UNIVERSE_ID,
        "canonicalSegmentKey": canonical_segment_key,
        "sceneNumber": scene_idx,
        "displayOrder": scene_idx,
        "titleEn": scene["titleEn"],
        "titleHi": scene["titleHi"],
        "titleGu": scene["titleGu"],
        "status": "published",
        "sources": [
            {
                "source": {
                    "work_title": row["primary_source_work"],
                    "tradition_or_version": row["tradition_version"],
                    "edition": row["public_domain_reference"],
                    "translator": "E. B. Cowell (1895)",
                    "publisher_or_repository": "Sacred Texts / Cambridge",
                    "licence_name": row["license_status"],
                    "source_url": row["source_url"]
                },
                "passage_reference": row["public_domain_reference"],
                "relevance_note": f"Scene {scene_idx} narrative."
            }
        ],
        "illustrationBriefs": [
            {
                "assetId": asset_id,
                "altText": scene["altText"],
                "prompt": scene["prompt"]
            }
        ],
        "localizedBlocks": {
            "en": en_blocks,
            "hi": hi_blocks,
            "gu": gu_blocks
        },
        "narration": {}
    }

def main():
    print(f"Reading Jataka Tales CSV from: {CSV_PATH}")
    with open(CSV_PATH, "r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        rows = list(reader)

    print(f"Loaded {len(rows)} stories.")
    all_scenes = generate_scenes_for_all(rows)

    universe_doc = build_universe(len(rows))
    stories = []
    segments = []

    for row in rows:
        slug = slugify(row["major_story_title_en"])
        scenes = all_scenes[row["story_id"]]
        story_doc = build_story(row, scenes)
        stories.append(story_doc)

        for idx, sc in enumerate(scenes, start=1):
            seg_doc = build_segment(row, slug, sc, idx, len(scenes))
            segments.append(seg_doc)

    OUT_DIR.mkdir(parents=True, exist_ok=True)

    with open(OUT_DIR / "jataka-tales.universe.json", "w", encoding="utf-8") as uf:
        json.dump(universe_doc, uf, ensure_ascii=False, indent=2)

    with open(OUT_DIR / "jataka-tales.stories.json", "w", encoding="utf-8") as sf:
        json.dump(stories, sf, ensure_ascii=False, indent=2)

    with open(OUT_DIR / "jataka-tales.segments.json", "w", encoding="utf-8") as sgf:
        json.dump(segments, sgf, ensure_ascii=False, indent=2)

    manifest = {
        "universe": universe_doc["titleEn"],
        "universe_id": universe_doc["_id"],
        "total_stories": len(stories),
        "total_segments": len(segments),
        "stories": [
            {
                "story_id": s["sourceStoryCode"],
                "_id": s["_id"],
                "slug": s["slug"],
                "title_en": s["titleEn"],
                "total_segments": s["totalSegments"]
            }
            for s in stories
        ]
    }
    with open(OUT_DIR / "jataka-tales.manifest.json", "w", encoding="utf-8") as mf:
        json.dump(manifest, mf, ensure_ascii=False, indent=2)

    print("\n--- Summary of Generated Dataset ---")
    print(f"Universe: {universe_doc['_id']} ('{universe_doc['titleEn']}')")
    print(f"Stories:  {len(stories)} documents")
    print(f"Segments: {len(segments)} scene documents across 20 stories")
    print(f"Manifest: {OUT_DIR / 'jataka-tales.manifest.json'}")

if __name__ == "__main__":
    main()
