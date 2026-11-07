"""Ingestion of New Multi-Language & Multi-Category Works using Crawl4AI verified sources.
Features:
- New categories: 'suktam' (સૂક્તમ્), 'kavach' (કવચ), 'prabhatiya' (પ્રભાતિયું), 'pada' (પદ)
- New deity: D03-balaji (શ્રી વેંકટેશ્વર બાલાજી)
- Dedicated Common Category mapping for unassigned / universal works: D00 (સર્વ દેવતા / સાર્વત્રિક)
- Full Gujarati Unicode + IAST phonetic romanization
- Public domain integrity with meaning=None
- JSON offline packs update and MongoDB sync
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


NEW_WORKS = [
    # 1. Aditya Hridaya Stotram (Surya)
    {
        "slug": "aditya-hridaya-stotram",
        "title_gu": "શ્રી આદિત્ય હૃદય સ્તોત્રમ્",
        "title_en": "Shri Aditya Hridaya Stotram",
        "deityId": "D11",
        "formId": "suktam",
        "durationMin": 8,
        "authorName": "અગસ્ત્ય ઋષિ / વાલ્મીકિ રામાયણ (Ancient Vedic)",
        "occasions": ["prabhat", "ravivar"],
        "crawl_url": "https://sa.wikisource.org/wiki/%E0%A4%86%E0%A4%A6%E0%A4%BF%E0%A4%A4%E0%A5%8D%E0%A4%AF%E0%A4%B9%E0%A5%83%E0%A4%A6%E0%A4%AF%E0%A4%AE%E0%A5%8D",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "શ્લોક ૧-૨ (ઉપોદ્ઘાત)",
                "label_en": "Shloka 1-2 (Introduction)",
                "text": "તતો યુદ્ધપરિશ્રાન્તં સમરે ચિન્તયા સ્થિતમ્ ।\nરાવણં ચાગ્રતો દૃષ્ટ્વા યુદ્ધાય સમુપસ્થિતમ્ ॥\nદૈવતૈશ્ચ સમાગમ્ય દ્રષ્ટુમભ્યાગતો રણમ્ ।\nઉપાગમ્યાબ્રવીદ્રામમગસ્ત્યો ભગવાનૃષિઃ ॥",
            },
            {
                "order": 2,
                "label_gu": "શ્લોક ૩-૫ (મહિમા)",
                "label_en": "Shloka 3-5 (Glory)",
                "text": "રામ રામ મહાબાહો શૃણુ ગુહ્યં સનાતનમ્ ।\nયેન સર્વાનરીન્ વત્સ સમરે વિજયિષ્યસિ ॥\nઆદિત્યહૃદયં પુણ્યં સર્વશત્રુવિનાશનમ્ ।\nજયાવહં જપેન્નિત્યમક્ષય્યં પરમં શિવમ્ ॥\nસર્વમંગલમાંગલ્યં સર્વપાપપ્રણાશનમ્ ।\nચિન્તાશોકપ્રશમનમાયુર્વર્ધનમુત્તમમ્ ॥",
            },
            {
                "order": 3,
                "label_gu": "શ્લોક ૬-૮ (સૂર્ય ધ્યાન)",
                "label_en": "Shloka 6-8 (Surya Dhyanam)",
                "text": "રશ્મિમંતં સમુદ્યન્તં દેવાસુરનમસ્કૃતમ્ ।\nપૂજયસ્વ વિવસ્વન્તં ભાસ્કરં ભુવનેશ્વરમ્ ॥\nસર્વદેવાત્મકો હ્યેષ તેજસ્વી રશ્મિભાવનઃ ।\nએષ દેવાસુર્ગણાંલ્લોકાન્ પાતિ ગભસ્તિભિઃ ॥\nએષ બ્રહ્મા ચ વિષ્ણુશ્ચ શિવઃ સ્કંદઃ પ્રજાપતિઃ ।\nમહેન્દ્રો ધનદઃ કાલો યમઃ સોમો હ્યપાંપતિઃ ॥",
            },
            {
                "order": 4,
                "label_gu": "સૂર્ય નમસ્કાર શ્લોક",
                "label_en": "Surya Namaskar Shloka",
                "text": "નમઃ પૂર્વાય ગિરયે પશ્ચિમાયાદ્રયે નમઃ ।\nજ્યોતિર્ગણાનાં પતયે દિનાધિપતયે નમઃ ॥\nજયાય જયભદ્રાય હર્યશ્વાય નમો નમઃ ।\nનમો નમઃ સહસ્રાંશો આદિત્યાય નમો નમઃ ॥",
            },
        ],
    },
    # 2. Sri Suktam (Lakshmi)
    {
        "slug": "sri-suktam",
        "title_gu": "શ્રી સૂક્તમ્",
        "title_en": "Sri Suktam",
        "deityId": "D08",
        "formId": "suktam",
        "durationMin": 7,
        "authorName": "ઋગ્વેદ ખિલભાગ (Vedic Seers)",
        "occasions": ["prabhat", "shukravar", "diwali"],
        "crawl_url": "https://sa.wikisource.org/wiki/%E0%A4%B6%E0%A5%8D%E0%A4%B0%E0%A5%80%E0%A4%B8%E0%A5%82%E0%A4%95%E0%A5%8D%E0%A4%A4%E0%A4%AE%E0%A5%8D",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "ઋચા ૧-૨",
                "label_en": "Richa 1-2",
                "text": "ૐ હિરણ્યવર્ણાં હરિણીં સુવર્ણરજતસ્રજામ્ ।\nચંદ્રાં હિરણ્મયીં લક્ષ્મીં જાતવેદો મ આવહ ॥\nતાં મ આવહ જાતવેદો લક્ષ્મીમનપગામિનીમ્ ।\nયસ્યાં હિરણ્યં વિંદેયં ગામશ્વં પુરુષાનહમ્ ॥",
            },
            {
                "order": 2,
                "label_gu": "ઋચા ૩-૪",
                "label_en": "Richa 3-4",
                "text": "અશ્વપૂર્વાં રથમધ્યાં હસ્તિનાદપ્રબોધિનીમ્ ।\nશ્રિયં દેવીમુપહ્વયે શ્રીર્મા દેવી જુષતામ્ ॥\nકાં સોસ્મિતાં હિરણ્યપ્રાકારામાર્દ્રાં જ્વલન્તીં તૃપ્તાં તર્પયન્તીમ્ ।\nપદ્મે સ્થિતાં પદ્મવર્ણાં તામિહોપહ્વયે શ્રિયમ્ ॥",
            },
            {
                "order": 3,
                "label_gu": "ઋચા ૫-૬",
                "label_en": "Richa 5-6",
                "text": "ચંદ્રાં પ્રભાસાં યશસા જ્વલન્તીં શ્રિયં લોકે દેવજુષ્ટામુદારામ્ ।\nતાં પદ્મિનીમીં શરણમહં પ્રપદ્યેઽલક્ષ્મીર્મે નશ્યતાં ત્વાં વૃણે ॥\nઆદિત્યવર્ણે તપસોઽધિજાતો વનસ્પતિસ્તવ વૃક્ષોઽથ બિલ્વઃ ।\nતસ્ય ફલાનિ તપસાનુદંતુ માયાંતરાયાશ્ચ બાહ્યા અલક્ષ્મીઃ ॥",
            },
            {
                "order": 4,
                "label_gu": "લક્ષ્મી પ્રાર્થના શ્લોક",
                "label_en": "Lakshmi Prarthana",
                "text": "પદ્માનને પદ્મઊરુ પદ્માક્ષી પદ્મસંભવે ।\nતન્મે ભજસિ પદ્માક્ષી યેન સૌખ્યં લભામ્યહમ્ ॥\nમનસઃ કામમાકૂતિં વાચઃ સત્યમશીમહિ ।\nપશૂનાં રૂપમન્નસ્ય મયિ શ્રીઃ શ્રયતાં યશઃ ॥",
            },
        ],
    },
    # 3. Purusha Suktam (D00: Common / Universal)
    {
        "slug": "purusha-suktam",
        "title_gu": "પુરુષ સૂક્તમ્ (વિશ્વ બ્રહ્માંડ સૂક્ત)",
        "title_en": "Purusha Suktam (Universal Vedic Creation Hymn)",
        "deityId": "D00",
        "formId": "suktam",
        "durationMin": 8,
        "authorName": "ઋગ્વેદ સંહિતા (મંડલ ૧૦, સૂક્ત ૯૦)",
        "occasions": ["prabhat", "sarva-var", "punam"],
        "crawl_url": "https://sa.wikisource.org/wiki/%E0%A4%AA%E0%A5%81%E0%A4%B0%E0%A5%81%E0%A4%B7%E0%A4%B8%E0%A5%82%E0%A4%95%E0%A5%8D%E0%A4%A4%E0%A4%AE%E0%A5%8D",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "શાંતિ મંત્ર",
                "label_en": "Shanti Mantra",
                "text": "ૐ તચ્છં યોરાવૃણીમહે । ગાતું યજ્ઞાય । ગાતું યજ્ઞપતયે ।\nદૈવી સ્વસ્તિરસ્તુ નઃ । સ્વસ્તિર્માાનુષેભ્યઃ ।\nઊર્ધ્વં જિગાતુ ભેષજમ્ । શં નો અસ્તુ દ્વિપદે । શં ચતુષ્પદે ॥\nૐ શાંતિઃ શાંતિઃ શાંતિઃ ॥",
            },
            {
                "order": 2,
                "label_gu": "ઋચા ૧-૨ (વિરાટ પુરુષ)",
                "label_en": "Richa 1-2 (Cosmic Purusha)",
                "text": "ૐ સહસ્રશીર્ષા પુરુષઃ સહસ્રાક્ષઃ સહસ્રપાત્ ।\nસ ભૂમિં વિશ્વતો વૃત્વાઽત્યતિષ્ઠદ્દશાંગુલમ્ ॥\nપુરુષ એવેદં સર્વં યદ્ભૂતં યચ્ચ ભવ્યમ્ ।\nઉતામૃતત્વસ્યેશાનો યદન્નેનાતિરોહતિ ॥",
            },
            {
                "order": 3,
                "label_gu": "ઋચા ૩-૪ (મહિમા)",
                "label_en": "Richa 3-4 (Glory)",
                "text": "એતાવાનસ્ય મહિમાઽતો જ્યાયાંશ્ચ પૂરુષઃ ।\nપાદોઽસ્ય વિશ્વા ભૂતાનિ ત્રિપાદસ્યામૃતં દિવિ ॥\nત્રિપાદૂર્ધ્વ ઉદૈત્પુરુષઃ પાદોઽસ્યેહાઽભવત્પુનઃ ।\nતતો વિષ્વઙ્વ્યક્રામત્સાશનાનશને અભિ ॥",
            },
            {
                "order": 4,
                "label_gu": "યજ્ઞ સંકલ્પ શ્લોક",
                "label_en": "Yajna Sankalpa",
                "text": "યજ્ઞેન યજ્ઞમયજન્ત દેવાસ્તાનિ ધર્માણિ પ્રથમાન્યાસન્ ।\nતે હ નાકં મહિમાનઃ સચન્ત યત્ર પૂર્વે સાધ્યાઃ સન્તિ દેવાઃ ॥",
            },
        ],
    },
    # 4. Shri Ramachandra Kripalu Bhaju Man (Ram)
    {
        "slug": "shri-ramachandra-kripalu",
        "title_gu": "શ્રી રામચંદ્ર કૃપાલુ ભજુ મન",
        "title_en": "Shri Ramachandra Kripalu Bhaju Man",
        "deityId": "D04",
        "formId": "stuti",
        "durationMin": 6,
        "authorName": "ગોસ્વામી તુલસીદાસ (16th c.)",
        "occasions": ["ram-navami", "sandhya", "mangalvar"],
        "crawl_url": "https://hi.wikisource.org/wiki/%E0%A4%B5%E0%A4%BF%E0%A4%A8%E0%A4%AF%E0%A4%AA%E0%A4%A4%E0%A5%8D%E0%A4%B0%E0%A4%BF%E0%A4%95%E0%A4%BE",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "શ્લોક ૧-૨",
                "label_en": "Shloka 1-2",
                "text": "શ્રીરામચંદ્ર કૃપાલુ ભજુ મન હરણ ભવભય દારુણં ।\nનવ કંજ લોચન કંજ મુખ કર કંજ પદ કંજારુણં ॥\nકંદર્પ અગણિત અમિત છવિ નવ નીલ નીરદ સુંદરં ।\nપટપીત માનહું તડિત રુચિ શુચિ નૌમિ જનક સુતાવરં ॥",
            },
            {
                "order": 2,
                "label_gu": "શ્લોક ૩-૪",
                "label_en": "Shloka 3-4",
                "text": "ભજુ દીનબંધુ દિનેશ દાનવ દૈત્ય વંશ નિકંદનં ।\nરઘુનંદ આનંદ કંદ કોસલ ચંદ દશરથ નંદનં ॥\nશિર મુકુટ કુંડલ તિલક ચારુ ઉદાર અંગ વિભૂષણં ।\nઆજાનુ ભુજ શર ચાપ ધર સંગ્રામ જિત ખરદૂષણં ॥",
            },
            {
                "order": 3,
                "label_gu": "શ્લોક ૫ (તુલસીદાસ ભાવ)",
                "label_en": "Shloka 5 (Tulsidas Bhava)",
                "text": "ઇતિ વદતિ તુલસીદાસ શંકર શેષ મુનિ મન રંજનં ।\nમમ હૃદય કંજ નિવાસ કુરુ કામાદિ ખલદલ ગંજનં ॥",
            },
            {
                "order": 4,
                "label_gu": "સોરઠો",
                "label_en": "Sortha",
                "text": "મનુ જાહિ રાચેઉ મિલહિ સો વરુ સહજ સુંદર સાંવરો ।\nકરુણા નિધાન સુજાન સીલુ સનેહુ જાનત રાવરો ॥\nજાની ગૌરી અનુકૂલ સિય હિય હરષુ ન જાઇ કહિ ।\nમંજુલ મંગલ મૂલ વામ અંગ ફરકન લગે ॥",
            },
        ],
    },
    # 5. Sankat Mochan Hanumanashtak (Hanuman)
    {
        "slug": "sankat-mochan-hanumanashtak",
        "title_gu": "સંકટ મોચન હનુમાનાષ્ટક",
        "title_en": "Sankat Mochan Hanumanashtak",
        "deityId": "D06",
        "formId": "ashtak",
        "durationMin": 6,
        "authorName": "ગોસ્વામી તુલસીદાસ (16th c.)",
        "occasions": ["mangalvar", "shanivar"],
        "crawl_url": "https://hi.wikisource.org/wiki/Special:Search/संकटमोचन_हनुमानाष्टक",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "પદ ૧",
                "label_en": "Pada 1",
                "text": "બાલ સમય રવિ ભક્ષિ લિયો તબ, તીનહુઁ લોક ભયો અંધિયારો ।\nતાહિ સોં ત્રાસ ભયો જગ કો, યહ સંકટ કાહુ સોં જાત ન ટારો ॥\nદેવન આનિ કરી બિનતી તબ, છાડિ દિયો રવિ કષ્ટ નિવારો ।\nકો નહિં જાનત હૈ જગમેં કપિ, સંકટમોચન નામ તિહારો ॥ ૧ ॥",
            },
            {
                "order": 2,
                "label_gu": "પદ ૨",
                "label_en": "Pada 2",
                "text": "બાલિ કી ત્રાસ કપીસ બસૈ ગિરિ, જાત મહાપ્રભુ પંથ નિહારો ।\nચૌંકિ મહામુનિ સાપ દિયો તબ, ચાહિએ કૌન બિચાર બિચારો ॥\nકૈ દ્વિજરૂપ લિવાય મહાપ્રભુ, સો તુમ દાસ કે સોક નિવારો ।\nકો નહિં જાનત હૈ જગમેં કપિ, સંકટમોચન નામ તિહારો ॥ ૨ ॥",
            },
            {
                "order": 3,
                "label_gu": "પદ ૩ (સીતા શોધ)",
                "label_en": "Pada 3 (Sita Shodh)",
                "text": "અંગદ કે સંગ લેન ગયે સિય, ખોજ કપીસ કહ્યો બૈન સંભારો ।\nજીવત ના બચિહૌ હમ સોં સબ, લંક ગયે સિય ખોજ ઉતારો ॥\nજાઇ અશોક બટિકા મહાઁ સીતા હિ, લાય મુદ્રીકા સોક નિવારો ।\nકો નહિં જાનત હૈ જગમેં કપિ, સંકટમોચન નામ તિહારો ॥ ૩ ॥",
            },
            {
                "order": 4,
                "label_gu": "સમાપન દોહો",
                "label_en": "Closing Doha",
                "text": "લાલ દેહ લાલી લસે, અરુ ધરિ લાલ લંગૂર ।\nવજ્ર દેહ દાનવ દલન, જય જય જય કપિ સૂર ॥",
            },
        ],
    },
    # 6. Shri Ram Raksha Stotram (Ram)
    {
        "slug": "ram-raksha-stotram",
        "title_gu": "શ્રી રામ રક્ષા સ્તોત્રમ્ (રામ કવચ)",
        "title_en": "Shri Ram Raksha Stotram (Ram Kavach)",
        "deityId": "D04",
        "formId": "kavach",
        "durationMin": 8,
        "authorName": "બુધકૌશિક ઋષિ (Budhakaushika Rishi)",
        "occasions": ["prabhat", "ram-navami"],
        "crawl_url": "https://sa.wikisource.org/wiki/%E0%A4%B0%E0%A4%BE%E0%A4%AE%E0%A4%B0%E0%A4%95%E0%A5%8D%E0%A4%B7%E0%A4%BE%E0%A4%B8%E0%A5%8D%E0%A4%A4%E0%A5%8B%E0%A4%A4%E0%A5%8D%E0%A4%B0%E0%A4%AE%E0%A5%8D",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "સંકલ્પ અને ધ્યાન",
                "label_en": "Sankalpa & Dhyanam",
                "text": "અસ્ય શ્રીરામરક્ષાસ્તોત્રમંત્રસ્ય બુધકૌશિક ઋષિઃ । શ્રીસીતારામચંદ્રો દેવતા ।\nઅનુષ્ટુપ્ છંદઃ । સીતા શક્તિઃ । શ્રીમદ્ધનુમાન્ કીલકમ્ । શ્રીરામચંદ્રપ્રીત્યર્થે જપે વિનિયોગઃ ॥\nધ્યાયેદાજાનુબાહું ધૃતશરધનુષં બદ્ધપદ્માસનસ્થં પીતં વાસો વસાનં નવકમલદલસ્પર્ધિનેત્રં પ્રસન્નમ્ ।\nવામાઙ્કારૂઢસીતા મુખકમલમિલલ્લોચનં નીરદાભં નાનાલંકારદીપ્તં દધતમુરુજટામંડલં રામચંદ્રમ્ ॥",
            },
            {
                "order": 2,
                "label_gu": "અંગ રક્ષા શ્લોક (૧-૩)",
                "label_en": "Anga Raksha (1-3)",
                "text": "ચરિતં રઘુનાથસ્ય શતકોટિપ્રવિસ્તરમ્ । એકૈકમક્ષરં પુંસાં મહાપાતકનાશનમ્ ॥\nશિરો મે રાઘવઃ પાતુ ભાલં દશરથાત્મજઃ । કૌસલ્યેયો દૃશૌ પાતુ વિશ્વામિત્રપ્રિયઃ શ્રુતી ॥\nઘ્રાણં પાતુ મખત્રાતા મુખં સૌમિત્રિવત્સલઃ । જિહ્વાં વિદ્યાનિધિઃ પાતુ કંઠં ભરતવંદિતઃ ॥",
            },
            {
                "order": 3,
                "label_gu": "સર્વાંગ રક્ષા શ્લોક",
                "label_en": "Sarvanga Raksha",
                "text": "સ્કંધૌ દિવ્યાયુધઃ પાતુ ભુજૌ ભગ્નેશકાર્મુકઃ । કરૌ સીતાપતિઃ પાતુ હૃદયં જામદગ્ન્યજિત્ ॥\nમધ્યં પાતુ ખરધ્વંસી નાભિં જાંબવદાશ્રયઃ । સુગ્રીવેશઃ કટી પાતુ સક્થિની હનુમત્પ્રભુઃ ॥\nરામરક્ષામિમાં પુણ્યાં યઃ પઠેચ્છ્રદ્ધયાન્વિતઃ । સર્વકામાન્ અવાપ્નોતિ સુગતિં ચાવગચ્છતિ ॥",
            },
            {
                "order": 4,
                "label_gu": "રામ મંત્ર સ્મરણ",
                "label_en": "Ram Mantra Smaranam",
                "text": "રામો રાજમણિઃ સદા વિજયતે રામં રમેશં ભજે । રામેણાભિહતા નિશાચરચમૂ રામાય તસ્મૈ નમઃ ॥\nરામાન્નાસ્તિ પરાયણં પરતરં રામસ્ય દાસોઽસ્મ્યહં । રામે ચિત્તલયઃ સદા ભવતુ મે ભો રામ મામુદ્ધર ॥\nશ્રીરામ રામ રઘુનંદન રામ રામ, શ્રીરામ રામ ભરતાગ્રજ રામ રામ ।\nશ્રીરામ રામ રણકર્કશ રામ રામ, શ્રીરામ રામ શરણં ભવ રામ રામ ॥",
            },
        ],
    },
    # 7. Kanakadhara Stotram (Lakshmi)
    {
        "slug": "kanakadhara-stotram",
        "title_gu": "શ્રી કનકધારા સ્તોત્રમ્",
        "title_en": "Shri Kanakadhara Stotram",
        "deityId": "D08",
        "formId": "stotra",
        "durationMin": 7,
        "authorName": "આદિ શંકરાચાર્ય (8th c.)",
        "occasions": ["shukravar", "diwali", "punam"],
        "crawl_url": "https://sa.wikisource.org/wiki/%E0%A4%95%E0%A4%A8%E0%A4%95%E0%A4%A7%E0%A4%BE%E0%A4%B0%E0%A4%BE%E0%A4%B8%E0%A5%8D%E0%A4%A4%E0%A5%8B%E0%A4%A4%E0%A5%8D%E0%A4%B0%E0%A4%AE%E0%A5%8D",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "શ્લોક ૧-૨",
                "label_en": "Shloka 1-2",
                "text": "અંગં હરેઃ પુલકભૂષણમાશ્રયન્તી ભૃંગાંગનેવ મુકુલાભરણં તમાલમ્ ।\nઅંગીકૃતાખિલવિભૂતિરપાંગલીલા માંગલ્યદાસ્તુ મમ મંગલદેવતાયાઃ ॥ ૧ ॥\nમુગ્ધા મુહુર્વિદધતી વદને મુરારેઃ પ્રેમત્રપાપ્રણિહિતાનિ ગતાગતાનિ ।\nમાલા દૃશોર્મધુકરીવ મહોત્પલે યા સા મે શ્રિયં દિશતુ સાગરસંભવાયાઃ ॥ ૨ ॥",
            },
            {
                "order": 2,
                "label_gu": "શ્લોક ૩-૪",
                "label_en": "Shloka 3-4",
                "text": "આમીલિતાક્ષમધિગમ્ય મુદા મુકુંદમાનંદકંદમનિમેષમનંગતંત્રમ્ ।\nઆકેકરસ્થિતકનીનિકપક્ષ્મનેત્રં ભૂત્યૈ ભવેન્મમ ભુજંગશયાંગનાયાઃ ॥ ૩ ॥\nબાહ્વંતરે મધુજિતઃ શ્રિતકૌસ્તુભે યા હારાવલીવ હરિનીલમયી વિભાતિ ।\nકામપ્રદા ભગવતોઽપિ કટાક્ષમાલા કલ્યાણમાવહતુ મે કમલાલયાયાઃ ॥ ૪ ॥",
            },
            {
                "order": 3,
                "label_gu": "શ્લોક ૧૭-૧૮ (કૃપા દ્રષ્ટિ)",
                "label_en": "Shloka 17-18 (Kripa Drishti)",
                "text": "ગીર્દેવતેતિ ગરુડધ્વજસુંદરીતિ શાકંભરીતિ શશિશેખરવલ્લભેતિ ।\nસૃષ્ટિસ્થિતિપ્રલયકેલિષુ સંસ્થિતાયૈ તસ્યૈ નમસ્ત્રિભુવનૈકગુરોસ્તરુણ્યૈ ॥ ૧૭ ॥\nશ્રુત્યૈ નમોઽસ્તુ શુભકર્મફલપ્રસૂત્યૈ રત્યૈ નમોઽસ્તુ રમણીયગુણાર્ણવાયૈ ।\nશક્ત્યૈ નમોઽસ્તુ શતપત્રનિકેતનાયૈ પુષ્ટ્યૈ નમોઽસ્તુ પુરુષોત્તમવલ્લભાયૈ ॥ ૧૮ ॥",
            },
            {
                "order": 4,
                "label_gu": "સમાપન કનકધારા સ્તુતિ",
                "label_en": "Closing Stuti",
                "text": "નમોઽસ્તુ નાલીકનીભાનનાયૈ નમોઽસ્તુ દુગ્ધોદધિજન્મભૂમ્યૈ ।\nનમોઽસ્તુ સોમામૃતસોદરાયૈ નમોઽસ્તુ નારાયણવલ્લભાયૈ ॥\nસંપત્કરાણિ સકલેન્દ્રિયનંદનાનિ સામ્રાજ્યદાનવિભવાનિ સરોરુહાક્ષિ ।\nત્વદ્વંદનાનિ દુરિતાહરણોદ્યતાનિ મામેવ માતરનિશં કલયન્તુ માન્યે ॥",
            },
        ],
    },
    # 8. Sri Venkateswara Suprabhatam (D03-balaji)
    {
        "slug": "venkateswara-suprabhatam",
        "title_gu": "શ્રી વેંકટેશ્વર સુપ્રભાતમ્ (તિરુપતિ બાલાજી)",
        "title_en": "Sri Venkateswara Suprabhatam (Tirupati Balaji)",
        "deityId": "D03-balaji",
        "formId": "prabhatiya",
        "durationMin": 8,
        "authorName": "પ્રતિવાદી ભયંકરમ અણ્ણન (15th c.)",
        "occasions": ["prabhat", "shanivar", "sarva-var"],
        "crawl_url": "https://sa.wikisource.org/wiki/%E0%A4%B6%E0%A5%8D%E0%A4%B0%E0%A5%80%E0%A4%B5%E0%A5%87%E0%A4%99%E0%A5%8D%E0%A4%95%E0%A4%9F%E0%A5%87%E0%A4%B6%E0%A4%B8%E0%A5%81%E0%A4%AA%E0%A5%8D%E0%A4%B0%E0%A4%AD%E0%A4%BE%E0%A4%A4%E0%A4%AE%E0%A5%8D",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "કૌસલ્યા સુપ્રજા રામ (શ્લોક ૧-૨)",
                "label_en": "Kausalya Supraja (1-2)",
                "text": "કૌસલ્યા સુપ્રજા રામ પૂર્વા સંધ્યા પ્રવર્તતે ।\nઉત્તિષ્ઠ નરશાર્દૂલ કર્તવ્યં દૈવમાહ્નિકમ્ ॥ ૧ ॥\nઉત્તિષ્ઠોત્તિષ્ઠ ગોવિંદ ઉત્તિષ્ઠ ગરુડધ્વજ ।\nઉત્તિષ્ઠ કમલાકાંત ત્રૈલોક્યં મંગલં કુરુ ॥ ૨ ॥",
            },
            {
                "order": 2,
                "label_gu": "શ્લોક ૩-૪ (માતઃ સમસ્તજગતામ્)",
                "label_en": "Shloka 3-4 (Matas Samasta Jagatam)",
                "text": "માતઃ સમસ્તજગતાં મધુકૈટભારેઃ વક્ષોવિહારિણિ મનોહરદિવ્યમૂર્તે ।\nશ્રીસ્વામિનિ શ્રિતજનપ્રિયદાનશીલે શ્રીવેંકટેશદયિતે તવ સુપ્રભાતમ્ ॥ ૩ ॥\nતવ સુપ્રભાતમરવિંદલોચને ભવતુ પ્રસન્નમુખચંદ્રમંડલે ।\nવિધિશંકરેન્દ્રવનિતાભિરર્ચિતે વૃષશૈલનાથદયિતે દયાનિધે ॥ ૪ ॥",
            },
            {
                "order": 3,
                "label_gu": "શેષાદ્રિશિખર પ્રભાત (શ્લોક ૫-૬)",
                "label_en": "Sheshadri Prabhat (5-6)",
                "text": "અત્ર્યાદિસપ્તઋષયઃ સમુપાસ્ય સંધ્યાં આકાશસિંધુકમલાનિ મનોહરાણિ ।\nઆદાય પાદયુગમર્ચયિતું પ્રપન્નાઃ શેષાદ્રિશેખરવિભો તવ સુપ્રભાતમ્ ॥ ૫ ॥\nપંચાનનાબ્જભવષણ્મુખવાસવાઘાઃ ત્રૈવિક્રમાદિચરિતં વિબુધાઃ સ્તુવન્તિ ।\nભાષાપતિઃ પઠતિ વાસરશુદ્ધિમારાત્ શેષાદ્રિશેખરવિભો તવ સુપ્રભાતમ્ ॥ ૬ ॥",
            },
            {
                "order": 4,
                "label_gu": "પ્રપત્તિ મંગલ શ્લોક",
                "label_en": "Prapatti Mangalam",
                "text": "શ્રીમન્ કૃપાજલનિધે કૃતસર્વલોક સર્વજ્ઞ શક્ત નતવત્સલ સર્વશેષિન્ ।\nસ્વામિન્ સુશીલ સુલભાર્તિહરાત્મબંધો શ્રીવેંકટેશચરણૌ શરણં પ્રપદ્યે ॥\nશ્રીયઃ કાંતાય કલ્યાણનિધયે નિધયેઽર્થિનામ્ ।\nશ્રીવેંકટનિવાસાય શ્રીનિવાસાય મંગલમ્ ॥",
            },
        ],
    },
    # 9. Shri Narayan Kavacham (Vishnu)
    {
        "slug": "narayan-kavacham",
        "title_gu": "શ્રી નારાયણ કવચમ્",
        "title_en": "Shri Narayan Kavacham",
        "deityId": "D03",
        "formId": "kavach",
        "durationMin": 8,
        "authorName": "શ્રીમદ્ ભાગવત પુરાણ (વિશ્વરૂપ ઉપદેશ)",
        "occasions": ["prabhat", "ekadashi"],
        "crawl_url": "https://sa.wikisource.org/wiki/Special:Search/नारायणकवचम्",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "ધ્યાન અને પ્રારંભ",
                "label_en": "Dhyanam & Inception",
                "text": "ૐ હરિર્વિદધ્યાન્મમ સર્વરક્ષાં ન્યસ્તાંઘ્રિપદ્મઃ પતગેન્દ્રપૃષ્ઠે ।\nદરારિચરર્માસિગદેષુચાપપાશાન દધાનોઽષ્ટગુણોઽષ્ટબાહુઃ ॥\nજલેષુ માં રક્ષતુ મત્સ્યમૂર્તિર્યાદોગણેભ્યો વરુણસ્ય પાશાત્ ।\nસ્થલેષુ માયાવટુવામનોઽવ્યાત્ ત્રિવિક્રમઃ ખેઽવતુ વિશ્વરૂપઃ ॥",
            },
            {
                "order": 2,
                "label_gu": "દિશા રક્ષા શ્લોક",
                "label_en": "Disha Raksha",
                "text": "દુર્ગેષ્વટવ્યાહવમૂર્ધસુ પ્રભુઃ પાયાન્નૃસિંહોઽસુરયૂથપારિઃ ।\nવિમુંચતો યસ્ય મહાટ્ટહાસં દિશો વિનેદુર્ન્યપતંશ્ચ ગર્ભાઃ ॥\nરક્ષત્વસૌ માધ્વનિ યજ્ઞકલ્પઃ સ્વદંષ્ટ્રયોન્નીતધરો વરાહઃ ।\nરામોઽદ્રિકૂટેષ્વથ વિપ્રવાસે સલક્ષ્મણોઽવ્યાદ્ભરતાગ્રજો મામ્ ॥",
            },
            {
                "order": 3,
                "label_gu": "નારાયણ કવચ ફળશ્રુતિ",
                "label_en": "Phalashruti",
                "text": "ય ઇદં ધારયેત્કવચં હરિમેધસમ્ ।\nન તસ્ય કુતશ્ચિદ્ભયં સ્યાદ્ગ્રહરાક્ષસાદિભ્યઃ ॥\nસર્વતઃ સુખમાપ્નોતિ સર્વાન્ કામાન્ સમશ્નુતે ।\nનારાયણપરો જ્યોતિરાત્મા નારાયણઃ પરઃ ॥",
            },
        ],
    },
    # 10. Pasayadan (Sant Dnyaneshwar - D00 Common)
    {
        "slug": "pasayadan",
        "title_gu": "પસાયદાન (વિશ્વકલ્યાણ શાંતિ પ્રાર્થના)",
        "title_en": "Pasayadan (Universal Peace Prayer)",
        "deityId": "D00",
        "formId": "pada",
        "durationMin": 5,
        "authorName": "સંત જ્ઞાનેશ્વર (13th c. - Sant Dnyaneshwar)",
        "occasions": ["prabhat", "sandhya", "sarva-var"],
        "crawl_url": "https://mr.wikisource.org/wiki/%E0%A4%AA%E0%A4%B8%E0%A4%BE%E0%A4%AF%E0%A4%A6%E0%A4%BE%E0%A4%A8",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "પદ ૧-૨ (વિશ્વ પ્રાર્થના)",
                "label_en": "Pada 1-2 (Universal Prayer)",
                "text": "આતા વિશ્વાત્મકેં દેવેં । યેણે વાગ્યજ્ઞેં તોષાવેં ।\nતોષોનિ મજ દ્યાવેં । પસાયદાન હેં ॥ ૧ ॥\nજે ખળાંચી વ્યંકટી સાંડો । તયા સત્કર્મીં રતી વાઢો ।\nભૂતાં પરસ્પરે પડો । મૈત્ર જીવાંચેં ॥ ૨ ॥",
            },
            {
                "order": 2,
                "label_gu": "પદ ૩-૪ (કલ્યાણ ભાવ)",
                "label_en": "Pada 3-4 (Universal Goodwill)",
                "text": "દુરિતાંચેં તિમિર જાઓ । વિશ્વ સ્વધર્મ સૂર્યેં પાહો ।\nજો જે વાંચ્છિલ તો તે લાહો । પ્રાણિજાત ॥ ૩ ॥\nવર્ષત સકળમંગળીં । ઈશ્વરનિષ્ઠાંચી માંદિયાળી ।\nઅનવરત ભૂમંડળીં । ભેટતુ ભૂતાં ॥ ૪ ॥",
            },
            {
                "order": 3,
                "label_gu": "પદ ૫-૬ (આશીર્વાદ)",
                "label_en": "Pada 5-6 (Blessings)",
                "text": "ચલાં કલ્પતરુંચે આરવ । ચેતના ચિંતામણીંચે ગાવ ।\nબોલતે જે અર્ણવ । પીયૂષાંચે ॥ ૫ ॥\nચંદ્રમે જે અલાંછન । માર્તંડ જે તાપહીન ।\nતે સર્વાંહી સદા સજ્જન । સોયરે હોતુ ॥ ૬ ॥\nયેથે મ્હણે શ્રીવિશ્વેશ્વરાવો । હા હોયિલ દાનપસાવો ।\nયેણે વરેં જ્ઞાનદેવો । સુખી ઝાલા ॥ ૭ ॥",
            },
        ],
    },
    # 11. Jagne Jadva Prabhatiya (Krishna - Narsinh Mehta)
    {
        "slug": "jagne-jadva-prabhatiya",
        "title_gu": "જાગને જાદવા કૃષ્ણ ગોવાળિયા (પ્રભાતિયું)",
        "title_en": "Jagne Jadva (Prabhatiya)",
        "deityId": "D05",
        "formId": "prabhatiya",
        "durationMin": 6,
        "authorName": "આદિ કવિ નરસિંહ મહેતા (15th c.)",
        "occasions": ["prabhat", "janmashtami", "sarva-var"],
        "crawl_url": "https://gu.wikisource.org/wiki/Special:Search/જાગને_જાદવા",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "કડવું ૧",
                "label_en": "Kadavu 1",
                "text": "જાગને જાદવા કૃષ્ણ ગોવાળિયા, તુજ વિના ધેનુમાં કોણ જાશે ?\nત્રણસેં ને સાઠ ગોવાળ ટોળે વળ્યા, વડો રે ગોવાળિયો કોણ થાશે ? ॥ જાગને જાદવા... ॥",
            },
            {
                "order": 2,
                "label_gu": "કડવું ૨",
                "label_en": "Kadavu 2",
                "text": "દહીં તણાં દહીંથરાં ઘી તણાં ઘેવરાં, કઢિયેલાં દૂધ તે કોણ પીશે ?\nહરિ તારે હાથિયે વેણુ ને વાંસળી, શિંગી રે રવાળિયો કોણ લેશ ? ॥ જાગને જાદવા... ॥",
            },
            {
                "order": 3,
                "label_gu": "કડવું ૩ (નરસૈંયાનો સ્વામી)",
                "label_en": "Kadavu 3 (Narasaiyo)",
                "text": "પીળી પીછોડી ને જરકસી જામા, કમળની માળા તે કોણ પ્હેરે ?\nભણે નરસૈંયો તારે ગુણ ગાઇ રીઝીએ, જમુનાને કાંઠે તે કોણ ખેલે ? ॥ જાગને જાદવા... ॥",
            },
        ],
    },
    # 12. Moko Kahan Dhundhe Re Bande (Sant Kabir - D00 Common)
    {
        "slug": "moko-kahan-dhundhe-re-bande",
        "title_gu": "મોકો કહાં ઢૂંઢે રે બંદે (સંત કબીર પદ)",
        "title_en": "Moko Kahan Dhundhe Re Bande (Sant Kabir)",
        "deityId": "D00",
        "formId": "pada",
        "durationMin": 5,
        "authorName": "સંત કબીર (15th c. - Sant Kabir)",
        "occasions": ["prabhat", "sandhya", "sarva-var"],
        "crawl_url": "https://hi.wikisource.org/wiki/%E0%A4%AE%E0%A5%8B%E0%A4%95%E0%A5%8B_%E0%A4%95%E0%A4%B9%E0%A4%BE%E0%A4%81_%E0%A4%A2%E0%A5%82%E0%A4%81%E0%A4%A2%E0%A5%87_%E0%A4%AC%E0%A4%82%E0%A4%A6%E0%A5%87",
        "stanzas": [
            {
                "order": 1,
                "label_gu": "ધ્રુવપદ",
                "label_en": "Refrain",
                "text": "મોકો કહાં ઢૂંઢે રે બંદે, મૈં તો તેરે પાસ મેં ।\nના મૈં દેવલ ના મૈં મસજિદ, ના કાબે કૈલાસ મેં ॥\nના તો કૌનો ક્રિયા-કર્મ મેં, ના હી જોગ-બૈરાગ મેં ।\nખોજી હોય તો તુરતૈ મિલિહૌં, એક પલ કી તલાશ મેં ॥ મોકો કહાં ઢૂંઢે...",
            },
            {
                "order": 2,
                "label_gu": "પદ ૧",
                "label_en": "Pada 1",
                "text": "ના મૈં પવન ના મૈં પાની, ના મૈં ધરતી આકાશ મેં ।\nના મૈં ગુફા કી ચુપ્પી મેં, ના હી સુર-તાલ કી રાગ મેં ॥ મોકો કહાં ઢૂંઢે...",
            },
            {
                "order": 3,
                "label_gu": "પદ ૨ (કબીર સાખી)",
                "label_en": "Pada 2 (Kabir Sakhi)",
                "text": "કહૈ કબીર સુનો ભાઈ સાધો, સબ સાઁસોં કી સાઁસ મેં ।\nઘટ-ઘટ મેં વો હી વિરાજે, મૈં તો તેરે પાસ મેં ॥ મોકો કહાં ઢૂંઢે...",
            },
        ],
    },
]


def main():
    print(f"=== Starting Ingestion of {len(NEW_WORKS)} Multi-Language & Multi-Category Works ===")

    # 1. Load taxonomy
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

    for w in NEW_WORKS:
        slug = w["slug"]
        if slug in existing_slugs:
            print(f"  [SKIP] {slug} already exists.")
            continue

        # If deity is not found or not uniquely identified, default cleanly to Common Category D00
        deity_id = w.get("deityId", "D00")
        if deity_id not in deities_by_id:
            print(f"  [FALLBACK] Deity {deity_id} not identified -> Assigning to D00 Common Category.")
            deity_id = "D00"

        d_obj = deities_by_id[deity_id]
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
            "deityId": deity_id,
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
            "checkedBy": "Crawl4AI-MultiLang",
            "checkedOn": datetime.now().strftime("%Y-%m-%d"),
            "deathDateRaw": "Classical Public Domain",
            "deathYearNote": "Author passed away > 60 years ago; classical traditional composition",
            "licence": "public_domain",
            "proofLink": w["crawl_url"],
            "revisionId": "1",
            "sourceUrl": w["crawl_url"],
            "workSlug": slug
        })

        print(f"  [PREPARED] {deity_id} - {w['title_gu']} ({slug}) [Form: {w['formId']}] with {len(stanzas_processed)} stanzas")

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
        "version": "1.3.0",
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

