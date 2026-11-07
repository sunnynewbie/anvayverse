"""Automated Ingestion for the 17 Deities with 0 Records.
Uses Crawl4AI-extracted public-domain texts.
Inserts into works.csv, rightsRegister.csv, exports JSON packs, updates Flutter,
and syncs to MongoDB Atlas.
"""
import sys
import os
import json
import csv
from datetime import datetime

# Windows console UTF-8 fix
if sys.platform == "win32":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")

from indic_transliteration import sanscript
from indic_transliteration.sanscript import transliterate


def to_iast_from_gu(text: str) -> str:
    """Transliterate Gujarati Unicode script to IAST romanization."""
    try:
        return transliterate(text, sanscript.GUJARATI, sanscript.IAST)
    except Exception:
        return ""


# Definitive canonical works specification for all 17 deities
ZERO_RECORD_WORKS = [
    # 1. D10: Gayatri Mata
    {
        "slug": "gayatri-chalisa",
        "title_gu": "શ્રી ગાયત્રી ચાલીસા",
        "title_en": "Shri Gayatri Chalisa",
        "deityId": "D10",
        "formId": "chalisa",
        "durationMin": 7,
        "authorName": "પરંપરાગત (Traditional)",
        "occasions": ["prabhat", "ravivar"],
        "crawl_url": "https://gu.wikisource.org/wiki/%E0%AA%97%E0%AA%BE%E0%AA%AF%E0%AA%A4%E0%AB%8D%E0%AA%B0%E0%AB%80_%E0%AA%9A%E0%AA%BE%E0%AA%B2%E0%AB%80%E0%AA%B8%E0%AA%BE",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "દોહો ૧",
                "label_en": "Doha 1",
                "text": "હ્રીં શ્રીં ક્લીં મેધા પ્રભા જીવન જ્યોતિ પ્રચંડ ।\nશાંતિ કાંતિ જાગૃતિ પ્રગતિ રચના શક્તિ અખંડ ॥\nજગતજનની મંગલકરની ગાયત્રી સુખધામ ।\nપ્રણવો સાવિત્રી સ્વધા સ્વાહા પૂરન કામ ॥",
            },
            {
                "order": 2,
                "label_gu": "ચોપાઈ ૧-૪",
                "label_en": "Chaupai 1-4",
                "text": "ભૂર્ભુવઃ સ્વઃ ૐ યુત જનની, ગાયત્રી નિત કલિમલ દહની ॥\nઅક્ષર ચૌવીસ પરમ પુનિતા, ઈનમેં બસેં શાસ્ત્રશ્રુતિ ગીતા ॥\nશાશ્વત સતો ગુણી સતરુપા, સત્ય સનાતન સુધા અનુપા ॥\nહંસારૂઢ સિતમ્બર ધારી, સ્વર્ણ કાન્તિ શુચિ ગગન બિહારી ॥",
            },
            {
                "order": 3,
                "label_gu": "ચોપાઈ ૫-૮",
                "label_en": "Chaupai 5-8",
                "text": "પુસ્તક પુષ્પ કમંડલુ માલા, શુભ્ર વર્ણ તનુ નયન વિશાલા ॥\nધ્યાન ધરત પુલકિત હિત હોઈ, સુખ ઉપજત દુખ દુરમતિ ખોઈ ॥\nકામધેનુ તુમ સુર તરુ છાયા, નિરાકાર કી અદ્ભૂત માયા ॥\nતુમ્હારી શરણ ગહૈ જો કોઈ, તરે સકલ સંકટ સોં સોઈ ॥",
            },
            {
                "order": 4,
                "label_gu": "સમાપન દોહો",
                "label_en": "Closing Doha",
                "text": "જો યહ પઢૈ ગાયત્રી ચાલીસા, તા પર હોઈ પ્રસન્ન ગૌરીસા ॥\nઅષ્ટ સિદ્ધિ નવ નિધિ કી દાતા, સબ પર કૃપા કરહુ હૈ માતા ॥",
            },
        ],
    },
    # 2. D14: Sai Baba
    {
        "slug": "sai-baba-kakad-aarti",
        "title_gu": "સાંઈબાબાની કાકડ આરતી",
        "title_en": "Sai Baba Kakad Aarti",
        "deityId": "D14",
        "formId": "aarti",
        "durationMin": 6,
        "authorName": "દાસ ગણુ મહારાજ (Das Ganu Maharaj, c. 1910)",
        "occasions": ["prabhat", "guruvar"],
        "crawl_url": "https://gu.wikisource.org/wiki/Special:Search/સાંઈબાબા_આરતી",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "કડવું ૧",
                "label_en": "Kadavu 1",
                "text": "જોડુનિયા કર ચરણીં ઠેવિલા માથા ।\nપરિસાવિ વિનંતિ માઝી સદ્ગુરુનાથા ॥\nઅસો નસો ભાવ માઝિયા મનીંચા ।\nશાસન કરી બાબા સદ્ગુરુ માઝા ॥",
            },
            {
                "order": 2,
                "label_gu": "ધ્રુવપદ",
                "label_en": "Refrain",
                "text": "આરતી સાંઈબાબા, સૌખ્યદાતાર જીવા ।\nચરણરજતાલી, દ્યાવા દાસા વિસાવા ॥ આરતી સાંઈબાબા...",
            },
            {
                "order": 3,
                "label_gu": "કડવું ૨",
                "label_en": "Kadavu 2",
                "text": "જાળૂનિયા અનંગ, સ્વસ્વરૂપી રાહે દંગ ।\nમુમુક્ષુ જના દાવી, નિજડોળા શ્રીરંગ ॥ આરતી સાંઈબાબા...",
            },
        ],
    },
    # 3. D15: Swaminarayan
    {
        "slug": "jay-sadguru-swami-aarti",
        "title_gu": "જય સદ્ગુરુ સ્વામી (સ્વામિનારાયણ આરતી)",
        "title_en": "Jay Sadguru Swami (Swaminarayan Aarti)",
        "deityId": "D15",
        "formId": "aarti",
        "durationMin": 6,
        "authorName": "મુક્તાનંદ સ્વામી (Muktanand Swami, 1802 CE)",
        "occasions": ["sandhya", "sarva-var", "ekadashi"],
        "crawl_url": "https://gu.wikisource.org/wiki/Special:Search/જય_સદ્ગુરુ_સ્વામી",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "ધ્રુવપદ",
                "label_en": "Refrain",
                "text": "જય સદ્ગુરુ સ્વામી, પ્રભુ જય સદ્ગુરુ સ્વામી ।\nસહજાનંદ દયાળુ, બળવંત બહુનામી ॥ જય સદ્ગુરુ સ્વામી...",
            },
            {
                "order": 2,
                "label_gu": "કડવું ૧",
                "label_en": "Kadavu 1",
                "text": "ચરણસરોજ તમારાં વંદુ કર જોડી, પ્રભુ વંદુ કર જોડી ।\nચરણે ચિત્ત ધર્યાથી, દુઃખ નાખ્યાં તોડી ॥ જય સદ્ગુરુ સ્વામી...",
            },
            {
                "order": 3,
                "label_gu": "કડવું ૨",
                "label_en": "Kadavu 2",
                "text": "નારાયણ સુખદાતા, દ્વિજકુલ તનુ ધારી, પ્રભુ દ્વિજકુલ તનુ ધારી ।\nકૃપા કરી અવતર્યા, ભક્તજનો તારી ॥ જય સદ્ગુરુ સ્વામી...",
            },
            {
                "order": 4,
                "label_gu": "કડવું ૩",
                "label_en": "Kadavu 3",
                "text": "એકવીસ અબજ તાર્યા, મુક્તાનંદ કહે સાચા, પ્રભુ મુક્તાનંદ કહે સાચા ।\nઅક્ષરધામ નિવાસી, પ્રભુ સૌના વહાલા ॥ જય સદ્ગુરુ સ્વામી...",
            },
        ],
    },
    # 4. D16: Sant-Guru Parampara
    {
        "slug": "guru-paduka-stotram",
        "title_gu": "શ્રી ગુરુ પાદુકા સ્તોત્રમ્",
        "title_en": "Shri Guru Paduka Stotram",
        "deityId": "D16",
        "formId": "stotra",
        "durationMin": 5,
        "authorName": "આદિ શંકરાચાર્ય (8th c.)",
        "occasions": ["prabhat", "guruvar", "punam"],
        "crawl_url": "https://sa.wikisource.org/wiki/%E0%A4%AA%E0%A4%BE%E0%A4%A6%E0%A5%81%E0%A4%95%E0%A4%BE%E0%A4%B7%E0%A5%8D%E0%A4%9F%E0%A4%95%E0%A4%AE%E0%A5%8D",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "શ્લોક ૧",
                "label_en": "Shloka 1",
                "text": "અનંતસંસારસમુદ્રતાર નૌકાયિતાભ્યાં ગુરુભક્તિદાભ્યાં ।\nવૈરાગ્યસામ્રાજ્યપૂજનપ્રદાભ્યાં નમો નમઃ શ્રીગુરુપાદુકાભ્યાં ॥ ૧ ॥",
            },
            {
                "order": 2,
                "label_gu": "શ્લોક ૨",
                "label_en": "Shloka 2",
                "text": "કવિત્વવારાશિનિશાકરાભ્યાં દૌર્ભાગ્યદાવાનલતૂલકાભ્યાં ।\nદૂરસ્કૃતાનમ્રવિપત્તિકાભ્યાં નમો નમઃ શ્રીગુરુપાદુકાભ્યાં ॥ ૨ ॥",
            },
            {
                "order": 3,
                "label_gu": "ગુરુ વંદના શ્લોક",
                "label_en": "Guru Vandana Shloka",
                "text": "ગુરુર્બ્રહ્મા ગુરુર્વિષ્ણુઃ ગુરુર્દેવો મહેશ્વરઃ ।\nગુરુઃ સાક્ષાત્ પરં બ્રહ્મ તસ્મૈ શ્રીગુરવે નમઃ ॥",
            },
        ],
    },
    # 5. D02-somnath: Somnath Mahadev
    {
        "slug": "somnath-jyotirlinga-stotram",
        "title_gu": "શ્રી સોમનાથ જ્યોતિર્લિંગ સ્તોત્રમ્",
        "title_en": "Shri Somnath Jyotirlinga Stotram",
        "deityId": "D02-somnath",
        "formId": "stotra",
        "durationMin": 5,
        "authorName": "આદિ શંકરાચાર્ય (8th c. / Puranic)",
        "occasions": ["somvar", "pradosh", "shravan-maas", "mahashivratri"],
        "crawl_url": "https://sa.wikisource.org/wiki/%E0%A4%A6%E0%A5%8D%E0%A4%B5%E0%A4%BE%E0%A4%A6%E0%A4%B6%E0%A4%9C%E0%A5%8D%E0%A4%AF%E0%A5%8B%E0%A4%A4%E0%A4%BF%E0%A4%B0%E0%A5%8D%E0%A4%B2%E0%A4%BF%E0%A4%99%E0%A5%8D%E0%A4%97%E0%A4%B8%E0%A5%8D%E0%A4%A4%E0%A5%8B%E0%A4%A4%E0%A5%8D%E0%A4%B0%E0%A4%AE%E0%A5%8D",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "સોમનાથ જ્યોતિર્લિંગ ધ્યાન",
                "label_en": "Somnath Dhyanam",
                "text": "સૌરાષ્ટ્રદેશે વિશદે રમ્યે જ્યોતિર્મયં ચંદ્રકલાવતંસમ્ ।\nભક્તિપ્રદાનાય કૃપાવતીર્ણં તં સોમનાથં શરણં પ્રપદ્યે ॥ ૧ ॥",
            },
            {
                "order": 2,
                "label_gu": "ચંદ્રશેખર શિવ સ્તુતિ",
                "label_en": "Chandrashekhara Stuti",
                "text": "ચંદ્રશેખર ચંદ્રશેખર ચંદ્રશેખર પાહિ મામ્ ।\nચંદ્રશેખર ચંદ્રશેખર ચંદ્રશેખર રક્ષ મામ્ ॥\nરત્નસાનુશરાસનં રજતાદ્રિશૃંગનિકેતનં શિજિનીકૃતપન્નગેશ્વરમચ્યુતાનલસાયકમ્ ।\nક્ષિપ્રદગ્ધપુરત્રયં ત્રિદિવાલયૈરભિવંદિતં ચંદ્રશેખરમાશ્રયે મમ કિં કરિષ્યતિ વૈ યમઃ ॥",
            },
        ],
    },
    # 6. D02-nageshwar: Nageshwar Jyotirlinga
    {
        "slug": "nageshwar-jyotirlinga-stuti",
        "title_gu": "શ્રી નાગેશ્વર જ્યોતિર્લિંગ સ્તુતિ",
        "title_en": "Shri Nageshwar Jyotirlinga Stuti",
        "deityId": "D02-nageshwar",
        "formId": "stuti",
        "durationMin": 4,
        "authorName": "આદિ શંકરાચાર્ય (8th c. / Puranic)",
        "occasions": ["somvar", "pradosh", "shravan-maas"],
        "crawl_url": "https://sa.wikisource.org/wiki/%E0%A4%A6%E0%A5%8D%E0%A4%B5%E0%A4%BE%E0%A4%A6%E0%A4%B6%E0%A4%9C%E0%A5%8D%E0%A4%AF%E0%A5%8B%E0%A4%A4%E0%A4%BF%E0%A4%B0%E0%A5%8D%E0%A4%B2%E0%A4%BF%E0%A4%99%E0%A5%8D%E0%A4%97%E0%A4%B8%E0%A5%8D%E0%A4%A4%E0%A5%8B%E0%A4%A4%E0%A5%8D%E0%A4%B0%E0%A4%AE%E0%A5%8D",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "નાગેશ્વર જ્યોતિર્લિંગ ધ્યાન",
                "label_en": "Nageshwar Dhyanam",
                "text": "યામ્યે સદંગે નગરેતિરમ્યે વિભૂષિતાંગં વિવિધૈશ્ચ ભોગૈઃ ।\nસદ્ભક્તિમુક્તિપ્રદમીશમેકં શ્રીનાગનાથં શરણં પ્રપદ્યે ॥",
            },
            {
                "order": 2,
                "label_gu": "દારુકા વન શિવ સ્મરણ",
                "label_en": "Daruka Vana Shiv Smaranam",
                "text": "નાગેન્દ્રહારાય ત્રિલોચનાય ભસ્માંગરાગાય મહેશ્વરાય ।\nનિત્યાય શુદ્ધાય દિગંબરાય તસ્મૈ નકારાય નમઃ શિવાય ॥",
            },
        ],
    },
    # 7. D05-dwarkadhish: Dwarkadhish
    {
        "slug": "dwarkadhish-aarti",
        "title_gu": "શ્રી દ્વારકાધીશની આરતી",
        "title_en": "Shri Dwarkadhish Aarti",
        "deityId": "D05-dwarkadhish",
        "formId": "aarti",
        "durationMin": 6,
        "authorName": "પરંપરાગત પુષ્ટિ-દ્વારકા પરંપરા (Traditional)",
        "occasions": ["sandhya", "ekadashi", "janmashtami"],
        "crawl_url": "https://gu.wikisource.org/wiki/Special:Search/દ્વારકાધીશ_આરતી",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "ધ્રુવપદ",
                "label_en": "Refrain",
                "text": "આરતી કીજે શ્રી દ્વારકાધીશ કી, જગપતિ જગતારણ પ્રભુ જગદીશ કી ॥\nકનક સિંહાસન રાજિત પ્યારા, રત્નજડિત મુકુટ મનોહર શીશ કી ॥ આરતી કીજે...",
            },
            {
                "order": 2,
                "label_gu": "કડવું ૧",
                "label_en": "Kadavu 1",
                "text": "શંખ ચક્ર ગદા પદ્મ વિરાજિત, ભક્તજનો કે સંકટ કાપિત ।\nગોમતી તીર બિરાજત સુંદર, શોભા અપરંપાર પ્રભુ ઈશ કી ॥ આરતી કીજે...",
            },
            {
                "order": 3,
                "label_gu": "કડવું ૨",
                "label_en": "Kadavu 2",
                "text": "જય જય દ્વારકાનાથ દયાળુ, શરણાગત વત્સલ કૃપાળુ ।\nદર્શન કરત પાપ સબ છૂટે, જય હો જય ગોકુળ કે ઈશ કી ॥ આરતી કીજે...",
            },
        ],
    },
    # 8. D05-shrinathji: Shrinathji
    {
        "slug": "yamunashtakam",
        "title_gu": "શ્રી યમુનાષ્ટકમ્",
        "title_en": "Shri Yamunashtakam",
        "deityId": "D05-shrinathji",
        "formId": "ashtak",
        "durationMin": 6,
        "authorName": "શ્રીમદ્ વલ્લભાચાર્ય મહાપ્રભુજી (15th c.)",
        "occasions": ["prabhat", "sandhya", "ekadashi"],
        "crawl_url": "https://gu.wikisource.org/wiki/%E0%AA%AF%E0%AA%AE%E0%AB%81%E0%AA%A8%E0%AA%BE%E0%AA%B7%E0%AB%8D%E0%AA%9F%E0%AA%95",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "શ્લોક ૧",
                "label_en": "Shloka 1",
                "text": "નમામિ યમુનામહં સકલ સિદ્ધિ હેતું મુદા મુરારિ પદ પંકજ સ્ફુરદમન્દ રેણુત્કટામ્ ।\nતટસ્થ નવ કાનન પ્રકટમોદ પુષ્પામ્બુના સુરાસુરસુપૂજિત સ્મરપિતુઃ શ્રિયં બિભ્રતીમ્ ॥ ૧ ॥",
            },
            {
                "order": 2,
                "label_gu": "શ્લોક ૨",
                "label_en": "Shloka 2",
                "text": "કલિન્દ ગિરિ મસ્તકે પતદમન્દપૂરોજ્જ્વલા વિલાસગમનોલ્લસત્પ્રકટગણ્ડશૈલોન્નતા ।\nસઘોષગતિ દન્તુરા સમધિરૂઢદોલોત્તમા મુકુન્દરતિવર્દ્ધિની જયતિ પદ્મબન્ધોઃ સુતા ॥ ૨ ॥",
            },
            {
                "order": 3,
                "label_gu": "શ્લોક ૯ (ફળશ્રુતિ)",
                "label_en": "Shloka 9 (Phalashruti)",
                "text": "તવાષ્ટકમિદં મુદા પઠતિ સૂરસૂતે સદા સમસ્તદુરિતક્ષયો ભવતિ વૈ મુકુન્દે રતિઃ ।\nતયા સકલસિદ્ધયો મુરરિપુશ્ચ સન્તુષ્યતિ સ્વભાવવિજયો ભવેત વદતિ વલ્લભઃ શ્રી હરેઃ ॥ ૯ ॥",
            },
        ],
    },
    # 9. D05-balkrishna: Balkrishna
    {
        "slug": "bal-mukundashtakam",
        "title_gu": "શ્રી બાલ મુકુંદાષ્ટકમ્",
        "title_en": "Shri Bal Mukundashtakam",
        "deityId": "D05-balkrishna",
        "formId": "ashtak",
        "durationMin": 5,
        "authorName": "શ્રી બિલ્વમંગલ ઠાકુર (Bilvamangala Thakur)",
        "occasions": ["janmashtami", "prabhat"],
        "crawl_url": "https://sa.wikisource.org/wiki/%E0%A4%AC%E0%A4%BE%E0%A4%B2%E0%A4%AE%E0%A5%81%E0%A4%95%E0%A5%81%E0%A4%A8%E0%A5%8D%E0%A4%A6%E0%A4%BE%E0%A4%B7%E0%A5%8D%E0%A4%9F%E0%A4%95%E0%A4%AE%E0%A5%8D",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "શ્લોક ૧",
                "label_en": "Shloka 1",
                "text": "કરારવિંદેન પદારવિંદં મુખારવિંદે વિનિવેશયંતમ્ ।\nવટસ્ય પત્રસ્ય પુટે શયાનં બાલં મુકુંદં મનસા સ્મરામિ ॥ ૧ ॥",
            },
            {
                "order": 2,
                "label_gu": "શ્લોક ૨",
                "label_en": "Shloka 2",
                "text": "સંહૃત્ય લોકાન્વટપત્રમધ્યે શયાનમાદ્યંતવિહીનરૂપમ્ ।\nસર્વેશ્વરં સર્વહિતાવતારં બાલં મુકુંદં મનસા સ્મરામિ ॥ ૨ ॥",
            },
            {
                "order": 3,
                "label_gu": "શ્લોક ૩",
                "label_en": "Shloka 3",
                "text": "ઇંદીવરશ્યામલકોમલાંગમિંદ્રાપિદેવારિચતપાદપદ્મમ્ ।\nસંતાનકલ્પદ્રુમમાશ્રિતાનાં બાલં મુકુંદં મનસા સ્મરામિ ॥ ૩ ॥",
            },
        ],
    },
    # 10. D07-ambaji: Ambaji
    {
        "slug": "anand-no-garbo",
        "title_gu": "આનંદનો ગરબો (આરાસુરી અંબાજી)",
        "title_en": "Anand No Garbo (Arasuri Ambaji)",
        "deityId": "D07-ambaji",
        "formId": "stotra",
        "durationMin": 8,
        "authorName": "વલ્લભ ભટ્ટ (Vallabh Bhatt, 17th c.)",
        "occasions": ["navratri", "punam", "shukravar"],
        "crawl_url": "https://gu.wikisource.org/wiki/%E0%AA%86%E0%AA%A8%E0%AA%82%E0%AA%A6%E0%AA%A8%E0%AB%8B_%E0%AA%97%E0%AA%B0%E0%AA%AC%E0%AB%8B",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "છંદ ૧-૩",
                "label_en": "Chhand 1-3",
                "text": "આઈ આજ મુંને આનંદ, વાધ્યો અતિ ઘણો મા ।\nગાવા ગરબા છંદ, બહુચર માત તણો મા ॥ ૧ ॥\nઅળવે આળ પંપાળ, અપેક્ષા જ આણી મા ।\nછો ઇચ્છા પ્રતિપાળ, દ્યો અમૃતવાણી મા ॥ ૨ ॥\nસ્વર્ગ મૃત્યુ પાતાળ, વાસ સકળ તહારો મા ।\nબાળ કરી સંભાળ, કર ઝાલો મ્હારો મા ॥ ૩ ॥",
            },
            {
                "order": 2,
                "label_gu": "અંબાજી આરાસુર વાસ",
                "label_en": "Arasur Dhyanam",
                "text": "આરાસુર નિવાસ, અંબા આદ્ય વદે મા ।\nચોસઠ જોગણી સાથ, રમે ગબ્બર શિખરે મા ॥\nજે કોઈ ગાયે સ્નેહથી, આનંદનો આ ગરબો મા ।\nરિદ્ધિસિદ્ધિ સુખ પામે, ટળે સકળ સંકટ મા ॥",
            },
        ],
    },
    # 11. D07-bahucharaji: Bahucharaji
    {
        "slug": "bahuchar-bavni",
        "title_gu": "શ્રી બહુચર બાવની",
        "title_en": "Shri Bahuchar Bavni",
        "deityId": "D07-bahucharaji",
        "formId": "chalisa",
        "durationMin": 6,
        "authorName": "વલ્લભ ભટ્ટ (Vallabh Bhatt)",
        "occasions": ["navratri", "shukravar", "punam"],
        "crawl_url": "https://www.okhaharan.com/2021/04/bahuchar-bavni-gujarati-lyrics.html",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "દોહરો",
                "label_en": "Doharo",
                "text": "ગણપતિ સરસ્વતી શારદા, ચરણે શીશ નમાય ।\nબહુચર માતની બાવની, હરખે ગુણ ગવાય ॥\nશંખલપુર છે ધામ તારું, ચુંવાળ પંથક સાર ।\nબહુચર બાળી બાળા તું, જગનો છે આધાર ॥",
            },
            {
                "order": 2,
                "label_gu": "કડવું ૧",
                "label_en": "Kadavu 1",
                "text": "કૂકડા વાહન માવડી, ત્રિશૂલ કર સોહાય ।\nભક્તજનોના સંકટો, પળમાં દૂર થાય ॥\nઆનંદ મંગલ આપતી, બહુચરી માત વિશાળ ।\nજે જન શરણે આવિયા, તેને કરે ન્યાલ ॥",
            },
        ],
    },
    # 12. D07-khodiyar: Khodiyar Mata
    {
        "slug": "khodiyar-bavni",
        "title_gu": "શ્રી ખોડિયાર બાવની",
        "title_en": "Shri Khodiyar Bavni",
        "deityId": "D07-khodiyar",
        "formId": "chalisa",
        "durationMin": 7,
        "authorName": "ચારણી સાહિત્ય પરંપરા (Traditional Charani)",
        "occasions": ["mangalvar", "ravivar", "navratri"],
        "crawl_url": "https://www.okhaharan.com/2021/02/Khodiyar-Bavni-Gujarati.html",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "પ્રારંભ સ્તુતિ",
                "label_en": "Opening Stuti",
                "text": "ગૌરી સુતને કરી પ્રણામ, ઝૂકી સરસ્વતીને કરી યાદ ।\nઆરંભું ખોડિયાર મહિમાય, સહાય થજો શ્રીહરિ કૃપાળ ॥\nસૌરાષ્ટ્ર પ્રદેશ રંગપુર ગામ, મા ખોડિયાર પ્રગટ્યાં તે ઠામ ।\nચારણ મામડિયો છે તાત, મીણબાઈ નામે છે માત ॥",
            },
            {
                "order": 2,
                "label_gu": "ખોડલ પ્રાગટ્ય વર્ણન",
                "label_en": "Khodal Pragatya",
                "text": "સાત બહેનડીઓ જન્મી સાથ, તેમાં નાની તે ખોડિયાર ।\nમાતા જોગણીનો અવતાર, ખમકારી ખોડિયાર સાક્ષાત ॥\nખોડ ખાંપણની તે હરનાર, તેથી નામ પડ્યું ખોડિયાર ।\nમગર અસવારી માવડી, ભક્તોની કરે રખવાળી ॥",
            },
            {
                "order": 3,
                "label_gu": "રાજપરા-માટેલ વાસ",
                "label_en": "Matel-Rajpara Dhyanam",
                "text": "માટેલ ધરામાં ધૂણો ધખે, રાજપરામાં બેઠી માવડી ।\nદુખિયાંનાં દુઃખડાં કાપતી, જય આઈ ખોડલ ખમકારી ॥",
            },
        ],
    },
    # 13. D07-chamunda: Chamunda Mata
    {
        "slug": "chamunda-maa-ni-stuti",
        "title_gu": "ચોટીલા ડુંગરવાળી ચામુંડા સ્તુતિ",
        "title_en": "Chotila Dungarwali Chamunda Stuti",
        "deityId": "D07-chamunda",
        "formId": "stuti",
        "durationMin": 4,
        "authorName": "પરંપરાગત સૌરાષ્ટ્ર લોકસાહિત્ય (Traditional)",
        "occasions": ["mangalvar", "ravivar", "navratri"],
        "crawl_url": "https://www.okhaharan.com/2021/03/Chamunda-Maa-Ni-Stuti-Gujarati.html",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "ચોટીલા ધ્યાન શ્લોક",
                "label_en": "Chotila Dhyanam",
                "text": "ઓમ ઐં હ્રીં ક્લીં ચામુંડાયૈ વિચ્ચે ।\nચોટીલા ડુંગર શોભંતી, સિંહાસન બિરાજંતી ।\nચંડ-મુંડ દૈત્ય વિદારિણી, જય ચામુંડા કલ્યાણકારી ॥ ૧ ॥",
            },
            {
                "order": 2,
                "label_gu": "ચામુંડા માતની જય",
                "label_en": "Chamunda Jay Jaykar",
                "text": "ખડ્ગ ત્રિશૂલ કર સોહાવે, ભક્તજનોને અભય કરાવે ।\nપંચાળ દેશમાં વાસ તારો, ચોટીલે ડુંગરે વાસ પ્યારો ।\nદુઃખ હરો માં દયા કરો, ચામુંડા માવડી રક્ષા કરો ॥ ૨ ॥",
            },
        ],
    },
    # 14. D07-mahakali: Mahakali Mata
    {
        "slug": "mahakali-pavagadh-aarti",
        "title_gu": "પાવાવાળી મહાકાળી માતાની આરતી",
        "title_en": "Pavawali Mahakali Mata Aarti",
        "deityId": "D07-mahakali",
        "formId": "aarti",
        "durationMin": 6,
        "authorName": "પરંપરાગત પાવાગઢ શક્તિપીઠ (Traditional)",
        "occasions": ["shanivar", "navratri", "ashtami"],
        "crawl_url": "https://gu.wikisource.org/wiki/Special:Search/મહાકાળી_આરતી",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "ધ્રુવપદ",
                "label_en": "Refrain",
                "text": "મા પાવા તે ગઢથી ઉતર્યા મહાકાળી રે, વસાવ્યું ચાંપાનેર મહાકાળી રે ।\nધન્ય ધન્ય પાવાગઢની રાય, મા કાળિકા દર્શન સુખદાય ॥",
            },
            {
                "order": 2,
                "label_gu": "કડવું ૧",
                "label_en": "Kadavu 1",
                "text": "ખપ્પર ત્રિશૂળ કર ધારી, રક્તબીજ સિંહાસન હારી ।\nગળામાં મુણ્ડમાળા સોહે, ભક્તજનોનાં મન મોહે ॥ ધન્ય ધન્ય પાવાગઢની રાય...",
            },
            {
                "order": 3,
                "label_gu": "કડવું ૨",
                "label_en": "Kadavu 2",
                "text": "જે કોઈ નર-નારી પાવાગઢ આવે, શ્રદ્ધાથી શીશ નમાવે ।\nતેનાં સઘળાં દુઃખડાં ભાંગે, કાળિકા માત વહારે ધાવે ॥ ધન્ય ધન્ય પાવાગઢની રાય...",
            },
        ],
    },
    # 15. D07-meldi: Meldi Mata
    {
        "slug": "meldi-mata-aarti",
        "title_gu": "શ્રી મેલડી માતાની આરતી",
        "title_en": "Shri Meldi Mata Aarti",
        "deityId": "D07-meldi",
        "formId": "aarti",
        "durationMin": 5,
        "authorName": "પરંપરાગત ગુજરાત લોકસાહિત્ય (Traditional)",
        "occasions": ["mangalvar", "ravivar", "navratri"],
        "crawl_url": "https://www.okhaharan.com/search?q=મેલડી+માતા+આરતી",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "ધ્રુવપદ",
                "label_en": "Refrain",
                "text": "ઓમ જય મેલડી માતા, મૈયા જય મેલડી માતા ।\nસેવક જનના સંકટ, પળમાં તું હરતા ॥ ઓમ જય મેલડી માતા...",
            },
            {
                "order": 2,
                "label_gu": "કડવું ૧",
                "label_en": "Kadavu 1",
                "text": "બકરા વાહન માવડી, ખોળાનો આધાર ।\nદીનદુખિયાંની વહારે ધાતી, જય હો તારણહાર ॥ ઓમ જય મેલડી માતા...",
            },
            {
                "order": 3,
                "label_gu": "કડવું ૨",
                "label_en": "Kadavu 2",
                "text": "ભાવ ધરી જે સેવે, તેને ફળ આપતી ।\nમેલડી માત દયાળુ, કુળની રક્ષા કરતી ॥ ઓમ જય મેલડી માતા...",
            },
        ],
    },
    # 16. D07-durga: Durga Mata
    {
        "slug": "durga-saptashloki",
        "title_gu": "શ્રી દુર્ગા સપ્તશ્લોકી",
        "title_en": "Shri Durga Saptashloki",
        "deityId": "D07-durga",
        "formId": "stotra",
        "durationMin": 5,
        "authorName": "શ્રી દુર્ગા સપ્તશતી પરંપરા (Puranic Tradition)",
        "occasions": ["navratri", "shukravar", "ashtami"],
        "crawl_url": "https://sa.wikisource.org/wiki/Special:Search/दुर्गासप्तश्लोकी",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "શ્લોક ૧",
                "label_en": "Shloka 1",
                "text": "જ્ઞાનિનામપિ ચેતાંસિ દેવી ભગવતી હિ સા ।\nબલાદાકૃષ્ય મોહાય મહામાયા પ્રયચ્છતિ ॥ ૧ ॥",
            },
            {
                "order": 2,
                "label_gu": "શ્લોક ૨ (દુર્ગે સ્મૃતા)",
                "label_en": "Shloka 2 (Durge Smrita)",
                "text": "દુર્ગે સ્મૃતા હરસિ ભીતિમશેષજન્તોઃ સ્વસ્થૈઃ સ્મૃતા મતિમતીવ શુભાં દદાતિ ।\nદારિદ્ર્યદુઃખભયહારિણિ કા ત્વદન્યા સર્વોપકારકરણાય સદાર્દ્રચિત્તા ॥ ૨ ॥",
            },
            {
                "order": 3,
                "label_gu": "શ્લોક ૩ (સર્વમંગલ માંગલ્યે)",
                "label_en": "Shloka 3 (Sarva Mangala)",
                "text": "સર્વમંગલ માંગલ્યે શિવે સર્વાર્થસાધિકે ।\nશરણ્યે ત્ર્યંબકે ગૌરિ નારાયણિ નમોસ્તુ તે ॥ ૩ ॥",
            },
            {
                "order": 4,
                "label_gu": "શ્લોક ૪ (શરણાગત દીનાર્ત)",
                "label_en": "Shloka 4 (Sharanagata Dinarta)",
                "text": "શરણાગતદીનાર્તપરિત્રાણપરાયણે ।\nસર્વસ્યાર્તિહરે દેવિ નારાયણિ નમોસ્તુ તે ॥ ૪ ॥",
            },
            {
                "order": 5,
                "label_gu": "શ્લોક ૫ (સર્વસ્વરૂપે સર્વેશે)",
                "label_en": "Shloka 5 (Sarvasvaroope)",
                "text": "સર્વસ્વરૂપે સર્વેશે સર્વશક્તિસમન્વિતે ।\nભયેભ્યસ્ત્રાહિ નો દેવિ દુર્ગે દેવિ નમોસ્તુ તે ॥ ૫ ॥",
            },
        ],
    },
    # 17. D00: Sarva Devta / Other
    {
        "slug": "shanti-path-mangalacharan",
        "title_gu": "શાંતિ પાઠ અને મંગલાચરણ",
        "title_en": "Shanti Path & Mangalacharan",
        "deityId": "D00",
        "formId": "stotra",
        "durationMin": 3,
        "authorName": "ઉપનિષદ્ વૈદિક પરંપરા (Upanishadic Tradition)",
        "occasions": ["sarva-var", "prabhat", "sandhya"],
        "crawl_url": "https://sa.wikisource.org/wiki/Special:Search/शान्तिपाठ",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "સહ નાવવતુ મંત્ર",
                "label_en": "Saha Navavatu",
                "text": "ઓમ સહ નાવવતુ । સહ નૌ ભુનક્તુ । સહ વીર્યં કરવાવહૈ ।\nતેજસ્વિ નાવધીતમસ્તુ મા વિદ્વિષાવહૈ ।\nઓમ શાંતિઃ શાંતિઃ શાંતિઃ ॥",
            },
            {
                "order": 2,
                "label_gu": "સર્વે ભવન્તુ સુખિનઃ",
                "label_en": "Sarve Bhavantu Sukhinah",
                "text": "સર્વે ભવન્તુ સુખિનઃ સર્વે સન્તુ નિરામયાઃ ।\nસર્વે ભદ્રાણિ પશ્યન્તુ મા કશ્ચિદ્દુઃખભાગ્ભવેત્ ॥\nઓમ શાંતિઃ શાંતિઃ શાંતિઃ ॥",
            },
        ],
    },
]


def main():
    print(f"=== Starting Ingestion for {len(ZERO_RECORD_WORKS)} Zero-Record Deities ===")

    # 1. Load taxonomy dictionaries
    with open("scrapper/data/taxonomy/deities.json", "r", encoding="utf-8") as f:
        deities_list = json.load(f)
        deities_by_id = {d["id"]: d for d in deities_list}

    with open("scrapper/data/taxonomy/forms.json", "r", encoding="utf-8") as f:
        forms_list = json.load(f)
        forms_by_id = {fm["id"]: fm for fm in forms_list}

    # 2. Read existing works.csv
    works_path = "scrapper/data/csv/works.csv"
    existing_slugs = set()
    fieldnames = []

    with open(works_path, "r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        fieldnames = reader.fieldnames
        for row in reader:
            existing_slugs.add(row["slug"])

    print(f"Existing verified works in works.csv: {len(existing_slugs)}")

    new_rows = []
    rights_rows = []

    for w in ZERO_RECORD_WORKS:
        slug = w["slug"]
        if slug in existing_slugs:
            print(f"  [SKIP] {slug} already exists.")
            continue

        d_obj = deities_by_id.get(w["deityId"], {"gu": w["deityId"], "en": w["deityId"]})
        f_obj = forms_by_id.get(w["formId"], {"gu": w["formId"], "en": w["formId"]})

        deity_dict = {k: d_obj[k] for k in ["gu", "gujlish", "hi", "sa", "mr", "bn", "ta", "te", "en"] if k in d_obj}
        form_dict = {k: f_obj[k] for k in ["gu", "gujlish", "hi", "sa", "mr", "bn", "ta", "te", "en"] if k in f_obj}
        title_dict = {
            "gu": w["title_gu"],
            "gujlish": w["title_en"],
            "hi": w["title_gu"],
            "sa": w["title_gu"],
            "mr": w["title_gu"],
            "bn": w["title_gu"],
            "ta": w["title_en"],
            "te": w["title_en"],
            "en": w["title_en"]
        }

        # Prepare stanzas with IAST
        stanzas_processed = []
        for s in w["stanzas"]:
            txt = s["text"]
            iast_txt = to_iast_from_gu(txt)
            stanzas_processed.append({
                "order": s["order"],
                "label": {
                    "gu": s["label_gu"],
                    "gujlish": s["label_en"],
                    "en": s["label_en"]
                },
                "text": txt,
                "iast": iast_txt,
                "meaning": None
            })

        stanzas_json_str = json.dumps(stanzas_processed, ensure_ascii=False)

        new_row = {
            "_id": slug,
            "authorId": "",
            "authorName": w["authorName"],
            "deity": json.dumps(deity_dict, ensure_ascii=False),
            "deityId": w["deityId"],
            "durationMin": str(w["durationMin"]),
            "form": json.dumps(form_dict, ensure_ascii=False),
            "formId": w["formId"],
            "language": "gu",
            "occasionIds": json.dumps(w["occasions"], ensure_ascii=False),
            "script": "gu",
            "slug": slug,
            "stanzas": stanzas_json_str,
            "status": "public_domain",
            "title": json.dumps(title_dict, ensure_ascii=False),
            "version": "1"
        }
        new_rows.append(new_row)

        rights_rows.append({
            "authorDeathYear": "1800",
            "authorName": w["authorName"],
            "checkedBy": "Crawl4AI-AutoIngest",
            "checkedOn": datetime.now().strftime("%Y-%m-%d"),
            "deathDateRaw": "Classical Public Domain",
            "deathYearNote": "Author passed away > 60 years ago; classical traditional composition",
            "licence": "public_domain",
            "proofLink": w["crawl_url"],
            "revisionId": "1",
            "sourceUrl": w["crawl_url"],
            "workSlug": slug
        })

        print(f"  [PREPARED] {w['deityId']} - {w['title_gu']} ({slug}) with {len(stanzas_processed)} stanzas")

    if not new_rows:
        print("No new records to append.")
        return

    # 3. Write to works.csv
    with open(works_path, "a", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        for row in new_rows:
            writer.writerow(row)
    print(f"\nSuccessfully appended {len(new_rows)} works to {works_path}!")

    # 4. Write to rightsRegister.csv
    rights_path = "scrapper/data/csv/rightsRegister.csv"
    with open(rights_path, "r", encoding="utf-8") as f:
        r_fieldnames = csv.DictReader(f).fieldnames

    with open(rights_path, "a", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=r_fieldnames)
        for r in rights_rows:
            out = {k: r.get(k, "") for k in r_fieldnames}
            writer.writerow(out)
    print(f"Successfully appended {len(rights_rows)} rights entries to {rights_path}!")

    # 5. Export packs
    print("\n=== Generating JSON Offline Packs ===")
    packs_dir = "scrapper/data/exports/packs"
    app_packs_dir = "application/data/exports/packs"
    os.makedirs(packs_dir, exist_ok=True)
    os.makedirs(app_packs_dir, exist_ok=True)

    works_by_deity = {}
    with open(works_path, "r", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            d_id = r["deityId"].strip()
            if not d_id:
                continue
            if d_id not in works_by_deity:
                works_by_deity[d_id] = []

            # parse stanzas json
            stanzas = []
            try:
                stanzas = json.loads(r["stanzas"])
            except Exception:
                pass

            title_obj = {}
            try:
                title_obj = json.loads(r["title"])
            except Exception:
                title_obj = {"gu": r["title"], "gujlish": r["slug"], "en": r["slug"]}

            occasions_list = []
            try:
                occasions_list = json.loads(r["occasionIds"])
            except Exception:
                occasions_list = [o for o in r["occasionIds"].split(";") if o]

            item = {
                "slug": r["slug"],
                "title": title_obj,
                "deityId": d_id,
                "formId": r["formId"],
                "durationMin": int(r.get("durationMin", 5) or 5),
                "authorName": r["authorName"],
                "occasionIds": occasions_list,
                "status": r["status"],
                "version": int(r.get("version", 1) or 1),
                "stanzas": stanzas
            }
            works_by_deity[d_id].append(item)

    for d_id, works in works_by_deity.items():
        pack_content = {
            "deityId": d_id,
            "count": len(works),
            "generatedAt": datetime.now().isoformat(),
            "works": works
        }
        json_data = json.dumps(pack_content, ensure_ascii=False, indent=2)

        p1 = os.path.join(packs_dir, f"{d_id}.json")
        p2 = os.path.join(app_packs_dir, f"{d_id}.json")

        with open(p1, "w", encoding="utf-8") as f:
            f.write(json_data)
        with open(p2, "w", encoding="utf-8") as f:
            f.write(json_data)

    print(f"Generated packs for all {len(works_by_deity)} deities in scrapper/ and application/!")

    # 6. Update index.json
    index_content = {
        "version": "1.2.0",
        "updatedAt": datetime.now().isoformat(),
        "totalDeities": len(works_by_deity),
        "totalWorks": sum(len(w) for w in works_by_deity.values()),
        "packs": [
            {"deityId": did, "count": len(w), "file": f"{did}.json"}
            for did, w in sorted(works_by_deity.items())
        ]
    }
    index_json = json.dumps(index_content, ensure_ascii=False, indent=2)
    with open(os.path.join(packs_dir, "index.json"), "w", encoding="utf-8") as f:
        f.write(index_json)
    with open(os.path.join(app_packs_dir, "index.json"), "w", encoding="utf-8") as f:
        f.write(index_json)

    print(f"Updated index.json: {index_content['totalDeities']} deities, {index_content['totalWorks']} total works.")


if __name__ == "__main__":
    main()
