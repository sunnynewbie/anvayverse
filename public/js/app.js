/**
 * ANVAY अन्वय — Canonical Web Portal & Devotee Sanctuary
 * Multi-Language Localization (L10n) Engine & Privacy-Preserving Telemetry
 */

'use strict';

/* ==========================================================================
   1. Localization Service (Full L10n Support for Gujarati, English, Hindi & Sanskrit)
   ========================================================================== */
class LocalizationService {
  constructor() {
    this.languages = [
      { code: 'en', name: 'English', englishName: 'English', isPrimary: true },
      { code: 'gu', name: 'ગુજરાતી', englishName: 'Gujarati' },
      { code: 'hi', name: 'हिन्दी', englishName: 'Hindi' },
      { code: 'sa', name: 'संस्कृतम्', englishName: 'Sanskrit' }
    ];

    this.currentLang = 'en';
    this.storageKey = 'anvay_portal_language';

    this.dictionary = {
      // ----------------------------------------------------------------------
      // GUJARATI (Primary Canonical Source Text)
      // ----------------------------------------------------------------------
      gu: {
        pageTitle: 'અન્વય (ANVAY) — તમારી રોજની ભક્તિનો સાથી',
        appName: 'અન્વય (ANVAY)',
        appTagline: 'તમારી રોજની ભક્તિનો સાથી',
        navHome: 'હોમ',
        navFeatures: 'વિશેષતાઓ',
        navScreens: 'સ્ક્રીનશોટ્સ',
        navAbout: 'અમારા વિશે',
        navPrivacy: 'ગોપનીયતા',
        navDownloadApp: 'Download App',

        // Hero Section
        heroTag: 'ભક્તિ, શ્રદ્ધા અને સંસ્કૃતિનો સંગમ',
        heroTitle: 'અન્વય – ભક્તિ, શ્રદ્ધા અને સંસ્કૃતિનો સંગમ',
        heroSubtitle: 'તમારી રોજિંદી પૂજા, પ્રાર્થના અને ભક્તિને બનાવો વધુ સરળ અને આનંદમય.',
        heroDesc: 'ભજન, આરતી, ચાલીસા, સ્તોત્ર અને પવિત્ર મંત્રોનો સુંદર સંગ્રહ હવે તમારા મોબાઇલમાં. આપણી પરંપરા અને સંસ્કૃતિ સાથે જોડાયેલા રહેવાનો એક સરળ માર્ગ.',
        btnDownloadApk: 'Download APK (v0.10 • 20.4 MB)',
        btnExplore: 'Explore ANVAY',
        statWorksCount: '૪૫+',
        statCollectionsCount: '૧૬',
        statOfflineCount: '૧૦૦%',
        statAdFreeCount: '૦',
        hlWorks: '૪૫+ ભક્તિ રચનાઓ',
        hlCollections: '૧૬ વિવિધ સંગ્રહ',
        hlOffline: 'Offline વાંચનની સુવિધા',
        hlAdFree: 'જાહેરાતોથી મુક્ત અનુભવ',

        // 3. Discover the World of Devotion
        discoverTag: 'DISCOVER THE WORLD OF DEVOTION',
        discoverTitle: 'તમારી ભક્તિ માટે એક સુંદર સંગ્રહ',
        discoverDesc: 'તમારી રોજિંદી પૂજાથી લઈને વિશેષ ધાર્મિક પ્રસંગો સુધી, જરૂરી ભક્તિ રચનાઓ એક જ જગ્યાએ મેળવો.',
        discoverBadge: '૬ પવિત્ર શ્રેણીઓ',
        catAartiTitle: 'આરતી (Aarti)',
        catAartiDesc: 'તમારા પ્રિય દેવી-દેવતાઓની આરતી સાથે ભક્તિમાં લીન થાઓ.',
        catBhajanTitle: 'ભજન (Bhajan)',
        catBhajanDesc: 'ભક્તિભાવથી ભરપૂર પરંપરાગત ભજનોનો આનંદ માણો.',
        catChalisaTitle: 'ચાલીસા (Chalisa)',
        catChalisaDesc: 'પ્રસિદ્ધ ચાલીસાનું સરળતાથી પઠન કરો.',
        catStotraTitle: 'સ્તોત્ર (Stotra)',
        catStotraDesc: 'પ્રાચીન સ્તોત્રો અને પવિત્ર શ્લોકો સાથે આધ્યાત્મિક જોડાણ અનુભવો.',
        catMantraTitle: 'મંત્ર (Mantra)',
        catMantraDesc: 'દૈનિક જાપ અને પ્રાર્થના માટે પવિત્ર મંત્રો મેળવો.',
        catSantvaniTitle: 'સંતવાણી (Santvani)',
        catSantvaniDesc: 'ગુજરાતના સંતો અને મહાન ભક્તોની અમૂલ્ય રચનાઓ જાણો.',

        // 4. Your Daily Spiritual Companion
        companionTag: 'YOUR DAILY SPIRITUAL COMPANION',
        companionTitle: 'દરેક દિવસની શરૂઆત ભક્તિ સાથે',
        companionDesc: 'તમારી સવારની પ્રાર્થના હોય કે સાંજની આરતી, અન્વય તમારી સાથે છે.',
        compNum1: '૦૧',
        compNum2: '૦૨',
        compNum3: '૦૩',
        compNum4: '૦૪',
        compMorningTitle: 'સવારની પ્રાર્થના',
        compMorningDesc: 'પ્રભાતિયા અને પવિત્ર મંત્રો સાથે દિવસની શુભ શરૂઆત કરો.',
        compDailyTitle: 'દૈનિક પૂજા',
        compDailyDesc: 'તમારા રોજિંદા પાઠ અને આરતી સરળતાથી શોધો અને વાંચો.',
        compPeaceTitle: 'શ્રદ્ધા અને શાંતિ',
        compPeaceDesc: 'થોડો સમય પ્રાર્થના માટે ફાળવો અને મનને સકારાત્મક બનાવો.',
        compHeritageTitle: 'પરંપરાનું જતન',
        compHeritageDesc: 'આપણી સંસ્કૃતિ અને ભક્તિ સાહિત્યને આવનારી પેઢી સુધી પહોંચાડો.',

        // 5. A Reading Experience Made for Everyone
        expTag: 'A READING EXPERIENCE MADE FOR EVERYONE',
        expTitle: 'તમારી ભાષા, તમારી ભક્તિ',
        expDesc: 'અન્વય દરેક વયના લોકો માટે સરળ અને અનુકૂળ રીતે તૈયાર કરવામાં આવી છે.',
        expLangTitle: 'ગુજરાતી અને સંસ્કૃત',
        expLangDesc: 'ગુજરાતી અને સંસ્કૃતની પવિત્ર રચનાઓ વાંચો.',
        expPronounceTitle: 'સરળ ઉચ્ચારણ',
        expPronounceDesc: 'સંસ્કૃત શ્લોકોનું ઉચ્ચારણ સમજવામાં મદદરૂપ લખાણ મેળવો.',
        expMeaningTitle: 'અર્થપૂર્ણ વાંચન',
        expMeaningDesc: 'પવિત્ર રચનાઓને સમજવા અને શીખવા માટે અનુકૂળ અનુભવ.',
        expChoiceTitle: 'તમારી પસંદગી મુજબ',
        expChoiceDesc: 'તમારી અનુકૂળતા પ્રમાણે વાંચનની ભાષા અને શૈલી પસંદ કરો.',

        // 6. Screenshots
        screensTag: 'MOBILE INTERFACE ARCHITECTURE • FIGMA 7-SCREEN SUITE',
        screensTitle: 'સ્ક્રીનશોટ્સ (Screenshots)',
        screensDesc: 'Figma દ્વારા પ્રમાણિત ૭ પવિત્ર સ્ક્રીન્સ — વડીલો અને યુવાનો માટે સહજ અને સરળ અનુભવ.',
        screensSectionTag: 'MOBILE INTERFACE ARCHITECTURE • FIGMA 7-SCREEN SUITE',
        screensSectionTitle: 'સ્ક્રીનશોટ્સ (Screenshots)',
        screensSectionDesc: 'Figma દ્વારા પ્રમાણિત ૭ પવિત્ર સ્ક્રીન્સ — વડીલો અને યુવાનો માટે સહજ અને સરળ અનુભવ.',
        screensBadge: '૭ પ્રમાણિત ફિગ્મા ફ્રેમ્સ • ફ્લટર ક્લીન આર્કિટેક્ચર',
        screen1Title: 'Screen 01 • પવિત્ર ગૃહ (Home)',
        screen1CapTitle: 'ANVAY Home (પવિત્ર ગૃહ)',
        screen1CapDesc: 'સૂર્યોદય તિથિ, સંધ્યા કાળ વિશેષ પાઠ, દેવ દર્શન કેરોયુઝલ અને ત્વરિત આરતી લોન્ચર.',
        screen2Title: 'Screen 02 • દેવ દર્શન (Deity Explorer)',
        screen2CapTitle: 'Deity Explorer (દેવ દર્શન)',
        screen2CapDesc: 'શિવ, વિષ્ણુ, માતાજી, હનુમાનજી સહિત ૩૩ પવિત્ર દેવ સંપ્રદાયો અને યાત્રાધામ લિંક્સ.',
        screen3Title: 'Screen 03 • સંગ્રહ (Library & Works)',
        screen3CapTitle: 'Library & Works (સંગ્રહ)',
        screen3CapDesc: '૪૫+ ભક્તિ રચનાઓ, ૧૬ સંગ્રહ, ત્વરિત ફિલ્ટર અને ઑફલાઇન બુકમાર્ક્સ.',
        screen4Title: 'Screen 04 • વાંચન મોડ (Sacred Reader)',
        screen4CapTitle: 'Sacred Pooja Reader (વાંચન મોડ)',
        screen4CapDesc: 'મોટા અક્ષરો, દ્વિ-લિપિ સંસ્કૃત ઉચ્ચારણ, ઓટો-સ્ક્રોલ અને સ્ક્રીન વેક-લોક.',
        screen5Title: 'Screen 05 • વાચક સુવિધા (Reader Settings)',
        screen5CapTitle: 'Reader Settings & Controls (વાચક સુવિધા)',
        screen5CapDesc: 'ઓટો-સ્ક્રોલ સ્પીડ નિયંત્રણ, મંદિર ઘંટડી નાદ અને વડીલો માટે ફોન્ટ કદ વધારવાની સુવિધા.',
        screen6Title: 'Screen 06 • નિત્ય નિયમ (Nitya Niyam)',
        screen6CapTitle: 'Nitya Niyam & Daily Streaks (નિત્ય નિયમ)',
        screen6CapDesc: 'રોજિંદા સંકલ્પ, ૭-દિવસ સાધના પ્રગતિ, સંધ્યા પાઠ રિમાઇન્ડર અને શૂન્ય ડેટા ઑફલાઇન સિંક.',
        screen7Title: 'Screen 07 • ગોપનીયતા અને સેટિંગ્સ (Privacy & Compliance)',
        screen7CapTitle: 'Privacy & Play Store Compliance (ગોપનીયતા)',
        screen7CapDesc: 'શૂન્ય ટેલિમેટ્રી, ૧૦૦% ઑફલાઇન સુરક્ષિત ડેટા, ટાર્ગેટ API 34+ પ્રમાણપત્ર અને ગોપનીયતા સંકલ્પ.',
        screen8Title: 'Screen 08 • અવિરત કથા વાંચન (Story Stream)',
        screen8CapTitle: 'Seamless Story Stream (અવિરત વાંચન)',
        screen8CapDesc: 'શાંતિપૂર્ણ અવિરત કથા પઠન, ગતિશીલ ફોન્ટ સ્કેલિંગ, સંસ્કૃત શ્લોક કાર્ડ્સ અને અધ્યાય નેવિગેશન.',

        // 7. Our Promise to You
        promiseTag: 'OUR PROMISE TO YOU',
        promiseTitle: 'તમારી ભક્તિ, તમારી પસંદગી',
        promiseBadge: '૧૦૦% શુદ્ધ & સુરક્ષિત',
        promiseAdFreeTitle: 'કોઈ જાહેરાતો નહીં',
        promiseAdFreeDesc: 'તમારી પ્રાર્થના અને વાંચન દરમિયાન કોઈ અનિચ્છનીય જાહેરાતો નહીં.',
        promiseSimpleTitle: 'સરળ અને અનુકૂળ',
        promiseSimpleDesc: 'સ્વચ્છ અને સરળ અનુભવ, જેથી તમે તમારી ભક્તિ પર ધ્યાન કેન્દ્રિત કરી શકો.',
        promiseOfflineTitle: 'તમારી સાથે, ગમે ત્યાં',
        promiseOfflineDesc: 'એકવાર ઉપલબ્ધ કરાવેલી રચનાઓને ઇન્ટરનેટ વગર પણ વાંચો.',
        promisePrivacyTitle: 'તમારી ગોપનીયતાનું સન્માન',
        promisePrivacyDesc: 'તમારી અંગત માહિતી અને ગોપનીયતાને મહત્વ આપીએ છીએ.',

        // 8. Our Heritage
        heritageTag: 'OUR HERITAGE',
        heritageTitle: 'આપણી સંસ્કૃતિ, આપણી અમૂલ્ય ધરોહર',
        heritageP1: 'ભારતીય ભક્તિ પરંપરા સદીઓથી આપણને શ્રદ્ધા, સંસ્કાર અને જીવનમૂલ્યોનો માર્ગ બતાવતી આવી છે.',
        heritageP2: 'ભગવાનના ભજનો, સંતોની વાણી, પવિત્ર સ્તોત્રો અને ધાર્મિક રચનાઓ માત્ર શબ્દો નથી – તે આપણી સંસ્કૃતિ અને વારસાનો અમૂલ્ય ભાગ છે.',
        heritageP3: 'અન્વયનો હેતુ આ અમૂલ્ય વારસાને સરળતાથી લોકો સુધી પહોંચાડવાનો અને નવી પેઢીને તેની સાથે જોડવાનો છે.',

        // 9. Explore Our Sacred Literature
        litTag: 'EXPLORE OUR SACRED LITERATURE',
        litTitle: 'સંતો, ભક્તો અને શાસ્ત્રોની અમૂલ્ય રચનાઓ',
        litDesc: 'આપણી ભક્તિ પરંપરામાં અનેક મહાન સંતો, કવિઓ અને ભક્તોએ અમૂલ્ય રચનાઓ આપી છે.',
        litBadge: 'અમૂલ્ય ભક્તિ સાહિત્ય',
        litVallabhTitle: 'મહાપ્રભુ વલ્લભાચાર્ય',
        litVallabhDesc: 'શ્રી વલ્લભાચાર્યજીની ભક્તિ પરંપરા અને પવિત્ર રચનાઓ.',
        litNarsinhTitle: 'સંત નરસિંહ મહેતા',
        litNarsinhDesc: 'ગુજરાતી ભક્તિ સાહિત્યના મહાન સંત અને કવિની અમર રચનાઓ.',
        litMirabaiTitle: 'સંત મીરાબાઈ',
        litMirabaiDesc: 'શ્રીકૃષ્ણ પ્રત્યેની અનન્ય ભક્તિથી ભરપૂર પદો અને ભજનો.',
        litGitaTitle: 'શ્રીમદ્ ભગવદ્ ગીતા',
        litGitaDesc: 'જીવન, કર્મ, ધર્મ અને આધ્યાત્મિક જ્ઞાનનો અમૂલ્ય સંદેશ.',
        litTraditionTitle: 'અમારી પરંપરા',
        litTraditionDesc: 'વિવિધ સંતો, ભક્તો અને ધાર્મિક પરંપરાઓની રચનાઓનો સંગ્રહ.',

        // 10. Download Section
        downloadTag: 'DOWNLOAD APP',
        downloadTitle: 'તમારી ભક્તિનો સાથી – અન્વય',
        downloadDesc: 'તમારી રોજિંદી પ્રાર્થના અને પવિત્ર પાઠને વધુ સરળ બનાવો. તમારા પ્રિય ભજનો, આરતી, ચાલીસા અને સ્તોત્રો હવે હંમેશાં તમારી સાથે રાખો.',
        downloadBadge: 'એન્ડ્રોઇડ સંસ્કરણ ૦.૧ (બિલ્ડ ૧)',
        dlApkTitle: 'Direct APK Installation (Android 8.0+)',
        dlApkDesc: 'સીધા તમારા એન્ડ્રોઇડ સ્માર્ટફોન, ટેબ્લેટ કે હોમ મંદિર ડિસ્પ્લેમાં ઇન્સ્ટોલ કરો. ૧૦૦% સુરક્ષિત અને જાહેરાત મુક્ત.',
        btnDownloadApkCard: 'Download APK (v0.10 • 20.4 MB)',
        stepNum1: '૧',
        stepNum2: '૨',
        stepNum3: '૩',
        step1Title: '૧. ડાઉનલોડ કરો',
        step1Desc: 'બટન પર ક્લિક કરી સુરક્ષિત APK ફાઇલ મેળવો.',
        step2Title: '૨. ઇન્સ્ટોલ કરો',
        step2Desc: 'ફાઇલ ખોલીને \'Install\' વિકલ્પ પસંદ કરો.',
        step3Title: '૩. સાધના શરૂ કરો',
        step3Desc: 'કોઈપણ લૉગિન વિના તરત જ ભક્તિ શરૂ કરો.',

        // 11. Closing Message
        closingSanskrit: 'સર્વે ભવન્તુ સુખિનઃ । સર્વે સન્તુ નિરામયાઃ ॥',
        closingTranslation: 'સર્વે સુખી રહે, સર્વે સ્વસ્થ રહે અને સર્વેનું જીવન શાંતિ તથા સમૃદ્ધિથી ભરેલું રહે.',
        closingSalutation: 'ભક્તિ, શ્રદ્ધા અને સદભાવના સાથે.',

        // 12. Footer
        footerBrandDesc: 'ભક્તિ, સંસ્કૃતિ અને પરંપરાને સમર્પિત એક નાનકડો પ્રયાસ. આપણી ભક્તિ રચનાઓ અને પવિત્ર સાહિત્યને સરળતાથી સૌ સુધી પહોંચાડવાનો અમારો પ્રયત્ન.',
        footerColExplore: 'Explore',
        footerColInfo: 'Information',
        footerAarti: 'આરતી',
        footerBhajan: 'ભજન',
        footerChalisa: 'ચાલીસા',
        footerStotra: 'સ્તોત્ર',
        footerMantra: 'મંત્ર',
        footerSantvani: 'સંતવાણી',
        footerAbout: 'અમારા વિશે',
        footerPrivacy: 'ગોપનીયતા નીતિ',
        footerContact: 'સંપર્ક કરો',
        footerDownload: 'એપ્લિકેશન ડાઉનલોડ કરો',
        footerRights: '© ANVAY. All Rights Reserved.',
        footerMotto: 'શ્રદ્ધા • ભક્તિ • સંસ્કૃતિ',

        // Privacy Modal
        modalPrivacyTitle: 'ગોપનીયતા નીતિ અને ભક્ત સુરક્ષા સંકલ્પ (Privacy Policy)',
        modalTitle: 'ભાષા પસંદ કરો (Select Language)',
        modalPledge: '🛡️ ૧૦૦% શૂન્ય જાહેરાત અને શૂન્ય ટ્રેકર સંકલ્પ: અન્વય કોઈપણ ભક્તનો અંગત ડેટા, ફોન નંબર, ઈમેલ કે લોકેશન એકત્રિત કરતું નથી.',
        modalSec1Title: '૧. માહિતી સંગ્રહ અને ઉપયોગ',
        modalSec1Desc: 'અમારી એપ્લિકેશન અને વેબસાઇટ ભક્તોની સંપૂર્ણ ગોપનીયતાનું સન્માન કરે છે. અમે કોઈપણ તૃતીય પક્ષની જાહેરાત નેટવર્ક્સ (AdMob, Facebook) નો ઉપયોગ કરતા નથી. તમારા તમામ બુકમાર્ક્સ અને વાંચન પ્રગતિ તમારા ફોનમાં સુરક્ષિત રહે છે.',
        modalSec2Title: '૨. Google Play Data Safety પ્રમાણપત્ર',
        modalSec2Desc: 'ગૂગલ પ્લે સ્ટોર ડેટા સેફ્ટી નીતિ અનુસાર, અન્વય \'No Data Collected or Shared\' અંતર્ગત પ્રમાણિત છે.',
        modalSec3Title: '૩. ઑફલાઇન સ્વાયત્તતા',
        modalSec3Desc: 'એકવાર એપ્લિકેશન ડાઉનલોડ કર્યા પછી, તમામ સ્તોત્રો, આરતી અને ચાલીસા ઇન્ટરનેટ વગર સંપૂર્ણ ઑફલાઇન ચાલે છે.',
        modalContact: 'સંપર્ક: privacy@anvay.org • સંસ્કરણ: ૨.૪.૧ (Build 108)'
      },

      // ----------------------------------------------------------------------
      // ENGLISH
      // ----------------------------------------------------------------------
      en: {
        pageTitle: 'ANVAY अन्वय — Your Daily Spiritual Companion',
        appName: 'ANVAY अन्वय',
        appTagline: 'Your Daily Spiritual Companion',
        navHome: 'Home',
        navFeatures: 'Features',
        navScreens: 'Screenshots',
        navAbout: 'About Us',
        navPrivacy: 'Privacy',
        navDownloadApp: 'Download App',

        // Hero Section
        heroTag: 'Devotion, Faith & Sacred Culture',
        heroTitle: 'ANVAY – Devotion, Faith & Timeless Heritage',
        heroSubtitle: 'Make your daily worship, prayer, and devotion simpler and more joyful.',
        heroDesc: 'A beautiful sanctuary of bhajans, aartis, chalisas, stotras, and sacred mantras now on your mobile. A graceful way to stay connected with our timeless heritage and culture.',
        btnDownloadApk: 'Download APK (v0.10 • 20.4 MB)',
        btnExplore: 'Explore ANVAY',
        statWorksCount: '45+',
        statCollectionsCount: '16',
        statOfflineCount: '100%',
        statAdFreeCount: '0',
        hlWorks: '45+ Sacred Works',
        hlCollections: '16 Collections',
        hlOffline: 'Offline Reading',
        hlAdFree: '100% Ad-Free Experience',

        // 3. Discover the World of Devotion
        discoverTag: 'DISCOVER THE WORLD OF DEVOTION',
        discoverTitle: 'A Beautiful Sanctuary for Your Devotion',
        discoverDesc: 'From your daily pooja routine to sacred auspicious festivals, access essential devotional literature in one sanctuary.',
        discoverBadge: '6 Sacred Categories',
        catAartiTitle: 'Aarti',
        catAartiDesc: 'Immerse in deep devotion with traditional aartis of beloved deities.',
        catBhajanTitle: 'Bhajan',
        catBhajanDesc: 'Rejoice in devotional melody with timeless traditional bhajans.',
        catChalisaTitle: 'Chalisa',
        catChalisaDesc: 'Recite famous 40-verse prayers with high legibility and grace.',
        catStotraTitle: 'Stotra',
        catStotraDesc: 'Connect spiritually with ancient Vedic Sanskrit hymns and sacred shlokas.',
        catMantraTitle: 'Mantra',
        catMantraDesc: 'Sacred Vedic chants for daily japa, meditation, and inner peace.',
        catSantvaniTitle: 'Santvani',
        catSantvaniDesc: 'Discover priceless compositions of saint-poets and divine masters of Gujarat.',

        // 4. Your Daily Spiritual Companion
        companionTag: 'YOUR DAILY SPIRITUAL COMPANION',
        companionTitle: 'Begin Every Day in Sacred Harmony',
        companionDesc: 'Whether your morning prarthana or evening sandhya aarti, ANVAY is always beside you.',
        compNum1: '01',
        compNum2: '02',
        compNum3: '03',
        compNum4: '04',
        compMorningTitle: 'Morning Prayer',
        compMorningDesc: 'Start your day auspiciously with morning Prabhatiya and divine mantras.',
        compDailyTitle: 'Daily Pooja',
        compDailyDesc: 'Easily find and recite your regular daily path, chalisas, and prayers.',
        compPeaceTitle: 'Faith & Serenity',
        compPeaceDesc: 'Dedicate sacred quiet moments to prayer and nurture positive inner peace.',
        compHeritageTitle: 'Preserving Heritage',
        compHeritageDesc: 'Pass on our sacred heritage and devotional wisdom to future generations.',

        // 5. A Reading Experience Made for Everyone
        expTag: 'A READING EXPERIENCE MADE FOR EVERYONE',
        expTitle: 'Your Language, Your Devotion',
        expDesc: 'ANVAY is ergonomically designed for devotees of all generations.',
        expLangTitle: 'Gujarati & Sanskrit',
        expLangDesc: 'Read authentic sacred scriptures in authentic Gujarati and Sanskrit scripts.',
        expPronounceTitle: 'Easy Pronunciation',
        expPronounceDesc: 'Clear diacritical and transliterated guidance for Sanskrit shloka recitation.',
        expMeaningTitle: 'Meaningful Recitation',
        expMeaningDesc: 'Insightful contextual explanations to comprehend and internalize each stanza.',
        expChoiceTitle: 'Personalized Comfort',
        expChoiceDesc: 'Adjust font sizing, script mode, and themes for effortless temple reading.',

        // 6. Screenshots
        screensTag: 'MOBILE INTERFACE ARCHITECTURE • FIGMA 7-SCREEN SUITE',
        screensTitle: 'Screenshots (Application Suite)',
        screensDesc: '7 Verified Production Screens — Sacred, accessible, and distraction-free design.',
        screensSectionTag: 'MOBILE INTERFACE ARCHITECTURE • FIGMA 7-SCREEN SUITE',
        screensSectionTitle: 'Screenshots (Application Suite)',
        screensSectionDesc: '7 Verified Production Screens — Sacred, accessible, and distraction-free design.',
        screensBadge: '7 Verified Figma Frames • Flutter Clean Arch',
        screen1Title: 'Screen 01 • Home (પવિત્ર ગૃહ)',
        screen1CapTitle: 'ANVAY Home',
        screen1CapDesc: 'Sunrise tithi calculation, evening Sandhya special prayer, deity carousel, and instant aarti launcher.',
        screen2Title: 'Screen 02 • Deity Explorer (દેવ દર્શન)',
        screen2CapTitle: 'Deity Explorer',
        screen2CapDesc: 'Comprehensive darshan covering Shiva, Krishna, Devi, Rama, and sacred temple links.',
        screen3Title: 'Screen 03 • Library & Works (સંગ્રહ)',
        screen3CapTitle: 'Library & Works',
        screen3CapDesc: '45+ sacred works, 16 categorized packs, sub-second search, and offline bookmarks.',
        screen4Title: 'Screen 04 • Sacred Pooja Reader (વાંચન મોડ)',
        screen4CapTitle: 'Sacred Pooja Reader',
        screen4CapDesc: 'Large high-legibility fonts, dual-script transliteration, auto-scroll, and screen wake-lock.',
        screen5Title: 'Screen 05 • Reader Settings & Audio (વાચક સુવિધા)',
        screen5CapTitle: 'Reader Settings & Controls',
        screen5CapDesc: 'Docked auto-scroll speed controls (1x, 1.5x), temple bell chime, and elderly-friendly font scaler.',
        screen6Title: 'Screen 06 • Nitya Niyam & Daily Streaks (નિત્ય નિયમ)',
        screen6CapTitle: 'Nitya Niyam & Daily Streaks',
        screen6CapDesc: 'Astronomical Hindu calendar, 7-day sadhana streak tracking, and 16-pack offline synchronization.',
        screen7Title: 'Screen 07 • Settings & Privacy (ગોપનીયતા)',
        screen7CapTitle: 'Privacy & Compliance',
        screen7CapDesc: 'Zero telemetry, 100% offline local storage, Target API 34+ permissions disclosure, and privacy pledge.',
        screen8Title: 'Screen 08 • Infinite Story Reader (અવિરત વાંચન)',
        screen8CapTitle: 'Seamless Story Stream',
        screen8CapDesc: 'Distraction-free continuous katha recitation, dynamic font scaling, Sanskrit shloka cards, and chapter navigation.',

        // 7. Our Promise to You
        promiseTag: 'OUR PROMISE TO YOU',
        promiseTitle: 'Your Devotion, Your Sanctity',
        promiseBadge: '100% Pure & Secure',
        promiseAdFreeTitle: 'Completely Ad-Free',
        promiseAdFreeDesc: 'Zero commercial popups, banners, or video interruptions during prayer.',
        promiseSimpleTitle: 'Clean & Intuitive',
        promiseSimpleDesc: 'Pure, uncluttered ergonomics so you can focus entirely on divine contemplation.',
        promiseOfflineTitle: 'Offline Anywhere',
        promiseOfflineDesc: 'Read all hymns anytime, anywhere, without needing an active internet connection.',
        promisePrivacyTitle: 'Devotee Privacy Respected',
        promisePrivacyDesc: 'Strict zero-PII privacy architecture respecting your data safety rights.',

        // 8. Our Heritage
        heritageTag: 'OUR TIMELESS HERITAGE',
        heritageTitle: 'Our Culture, Our Invaluable Heritage',
        heritageP1: 'For centuries, the Indian devotional tradition has illuminated the sacred path of faith, virtuous values, and righteous living.',
        heritageP2: 'Divine hymns, saintly utterances, sacred stotras, and spiritual compositions are not mere words – they are an immortal pillar of our living culture.',
        heritageP3: 'The mission of ANVAY is to make this sacred heritage effortlessly accessible to devotees and inspire the rising generation.',

        // 9. Explore Our Sacred Literature
        litTag: 'EXPLORE OUR SACRED LITERATURE',
        litTitle: 'Priceless Gems of Saints, Devotees & Scriptures',
        litDesc: 'Our devotional lineage has been blessed with immortal treasures authored by enlightened saints and poets.',
        litBadge: 'Timeless Devotional Literature',
        litVallabhTitle: 'Mahaprabhu Vallabhacharya',
        litVallabhDesc: 'Pushtimarg devotional tradition and sacred nectar compositions like Madhurashtakam.',
        litNarsinhTitle: 'Saint Narsinh Mehta',
        litNarsinhDesc: 'Immortal Prabhatiya and divine verses by the Adi Kavi of Gujarati devotional literature.',
        litMirabaiTitle: 'Saint Mirabai',
        litMirabaiDesc: 'Sublime devotional songs overflowing with unconditional love for Lord Krishna.',
        litGitaTitle: 'Shrimad Bhagavad Gita',
        litGitaDesc: 'Invaluable eternal wisdom on life, righteous action, karma yoga, and spiritual liberation.',
        litTraditionTitle: 'Our Shared Tradition',
        litTraditionDesc: 'Comprehensive sanctuary celebrating diverse Shaiva, Vaishnava, Shakta, and Ramaite bhakti streams.',

        // 10. Download Section
        downloadTag: 'DOWNLOAD APP',
        downloadTitle: 'Your Devotional Companion – ANVAY',
        downloadDesc: 'Make your daily prayer routine effortless. Keep your cherished bhajans, aartis, chalisas, and stotras always by your side.',
        downloadBadge: 'Android Version 0.1 (Build 1)',
        dlApkTitle: 'Direct APK Installation (Android 8.0+)',
        dlApkDesc: 'Install directly on your Android phone, tablet, or home mandir screen. 100% offline and zero ads.',
        btnDownloadApkCard: 'Download APK (v0.10 • 20.4 MB)',
        stepNum1: '1',
        stepNum2: '2',
        stepNum3: '3',
        step1Title: '1. Download APK',
        step1Desc: 'Click the button to download the verified APK package.',
        step2Title: '2. Install File',
        step2Desc: 'Tap the downloaded APK and select \'Install\' on your device.',
        step3Title: '3. Begin Sadhana',
        step3Desc: 'Open and immerse in devotional practice immediately without login.',

        // 11. Closing Message
        closingSanskrit: 'સર્વે ભવન્તુ સુખિનઃ । સર્વે સન્તુ નિરામયાઃ ॥',
        closingTranslation: 'May all beings be happy, may all beings be free from illness, and may peace and prosperity fill every life.',
        closingSalutation: 'In devotion, faith, and goodwill.',

        // 12. Footer
        footerBrandDesc: 'A humble offering dedicated to bhakti, timeless culture, and heritage. Striving to bring sacred literature seamlessly to every home.',
        footerColExplore: 'Explore',
        footerColInfo: 'Information',
        footerAarti: 'Aarti',
        footerBhajan: 'Bhajan',
        footerChalisa: 'Chalisa',
        footerStotra: 'Stotra',
        footerMantra: 'Mantra',
        footerSantvani: 'Santvani',
        footerAbout: 'About Us',
        footerPrivacy: 'Privacy Policy',
        footerContact: 'Contact Us',
        footerDownload: 'Download App',
        footerRights: '© ANVAY. All Rights Reserved.',
        footerMotto: 'Faith • Devotion • Heritage',

        // Privacy Modal
        modalPrivacyTitle: 'Devotee Privacy Policy & Data Safety Pledge',
        modalTitle: 'Select App Language',
        modalPledge: '🛡️ 100% Zero-Ads & Zero-Trackers Pledge: ANVAY never collects any devotee personal data, phone number, email, or location.',
        modalSec1Title: '1. Information Collection & Usage',
        modalSec1Desc: 'Our application and portal respect total devotee privacy. We do not integrate third-party ad networks (AdMob, Facebook). All your bookmarks and reading progress stay safely on your local device.',
        modalSec2Title: '2. Google Play Data Safety Certification',
        modalSec2Desc: 'In compliance with Google Play Data Safety policies, ANVAY is certified under "No Data Collected or Shared".',
        modalSec3Title: '3. 100% Offline Autonomy',
        modalSec3Desc: 'Once the application is downloaded, all stotras, aartis, and chalisas operate completely offline without requiring internet access.',
        modalContact: 'Contact: privacy@anvay.org • Version: 2.4.1 (Build 108)'
      },

      // ----------------------------------------------------------------------
      // HINDI
      // ----------------------------------------------------------------------
      hi: {
        pageTitle: 'अन्वय (ANVAY) — आपका दैनिक भक्ति साथी',
        appName: 'अन्वय (ANVAY)',
        appTagline: 'आपका दैनिक भक्ति साथी',
        navHome: 'होम',
        navFeatures: 'विशेषताएँ',
        navScreens: 'स्क्रीनशॉट्स',
        navAbout: 'हमारे बारे में',
        navPrivacy: 'गोपनीयता',
        navDownloadApp: 'ऐप डाउनलोड करें',

        // Hero Section
        heroTag: 'भक्ति, श्रद्धा और संस्कृति का संगम',
        heroTitle: 'अन्वय – भक्ति, श्रद्धा और संस्कृति का संगम',
        heroSubtitle: 'अपनी दैनिक पूजा, प्रार्थना और भक्ति को बनाएं अधिक सरल और आनंदमय।',
        heroDesc: 'भजन, आरती, चालीसा, स्तोत्र और पवित्र मंत्रों का सुंदर संग्रह अब आपके मोबाइल में। हमारी परंपरा और संस्कृति से जुड़े रहने का एक सरल मार्ग।',
        btnDownloadApk: 'Download APK (v0.10 • 20.4 MB)',
        btnExplore: 'अन्वय एक्सप्लोर करें',
        statWorksCount: '४५+',
        statCollectionsCount: '१६',
        statOfflineCount: '१००%',
        statAdFreeCount: '०',
        hlWorks: '४५+ भक्ति रचनाएँ',
        hlCollections: '१६ विभिन्न संग्रह',
        hlOffline: 'ऑफलाइन पठन की सुविधा',
        hlAdFree: 'विज्ञापनों से मुक्त अनुभव',

        // 3. Discover
        discoverTag: 'DISCOVER THE WORLD OF DEVOTION',
        discoverTitle: 'आपकी भक्ति के लिए एक सुंदर संग्रह',
        discoverDesc: 'आपकी दैनिक पूजा से लेकर विशेष धार्मिक अवसरों तक, आवश्यक भक्ति रचनाएं एक ही स्थान पर प्राप्त करें।',
        discoverBadge: '६ पवित्र श्रेणियाँ',
        catAartiTitle: 'आरती (Aarti)',
        catAartiDesc: 'अपने प्रिय देवी-देवताओं की आरती के साथ भक्ति में लीन हों।',
        catBhajanTitle: 'भजन (Bhajan)',
        catBhajanDesc: 'भक्तिभाव से परिपूर्ण पारंपरिक भजनों का आनंद लें।',
        catChalisaTitle: 'चालीसा (Chalisa)',
        catChalisaDesc: 'प्रसिद्ध चालीसा का सरलता से पाठ करें।',
        catStotraTitle: 'स्तोत्र (Stotra)',
        catStotraDesc: 'प्राचीन स्तोत्रों और पवित्र श्लोकों के साथ आध्यात्मिक जुड़ाव अनुभव करें।',
        catMantraTitle: 'मंत्र (Mantra)',
        catMantraDesc: 'दैनिक जाप और प्रार्थना के लिए पवित्र मंत्र प्राप्त करें।',
        catSantvaniTitle: 'संतवाणी (Santvani)',
        catSantvaniDesc: 'गुजरात के संतों और महान भक्तों की अमूल्य रचनाएँ जानें।',

        // 4. Companion
        companionTag: 'YOUR DAILY SPIRITUAL COMPANION',
        companionTitle: 'प्रत्येक दिन की शुरुआत भक्ति के साथ',
        companionDesc: 'आपकी सुबह की प्रार्थना हो या शाम की आरती, अन्वय सदैव आपके साथ है।',
        compNum1: '०१',
        compNum2: '०२',
        compNum3: '०૩',
        compNum4: '०४',
        compMorningTitle: 'प्रातःकालीन प्रार्थना',
        compMorningDesc: 'प्रभाती और पवित्र मंत्रों के साथ दिन की शुभ शुरुआत करें।',
        compDailyTitle: 'दैनिक पूजा',
        compDailyDesc: 'अपने दैनिक पाठ और आरती सरलता से खोजें और पढ़ें।',
        compPeaceTitle: 'श्रद्धा और शांति',
        compPeaceDesc: 'कुछ समय प्रार्थना के लिए समर्पित करें और मन को सकारात्मक बनाएं।',
        compHeritageTitle: 'परंपरा का संरक्षण',
        compHeritageDesc: 'हमारी संस्कृति और भक्ति साहित्य को आने वाली पीढ़ी तक पहुँचाएँ।',

        // 5. Experience
        expTag: 'A READING EXPERIENCE MADE FOR EVERYONE',
        expTitle: 'आपकी भाषा, आपकी भक्ति',
        expDesc: 'अन्वय हर आयु वर्ग के श्रद्धालुओं के लिए सरल और सुगम बनाई गई है।',
        expLangTitle: 'गुजराती और संस्कृत',
        expLangDesc: 'गुजराती और संस्कृत की पावन रचनाएँ मूल रूप में पढ़ें।',
        expPronounceTitle: 'सरल उच्चारण',
        expPronounceDesc: 'संस्कृत श्लोकों के सटीक उच्चारण में सहायक लिपि व मार्गदर्शन प्राप्त करें।',
        expMeaningTitle: 'अर्थपूर्ण पठन',
        expMeaningDesc: 'पवित्र रचनाओं को समझने और सीखने के लिए अनुकूल व सुंदर अनुभव।',
        expChoiceTitle: 'आपकी पसंद के अनुसार',
        expChoiceDesc: 'अपनी सुविधानुसार पठन की भाषा, फ़ॉन्ट आकार और शैली चुनें।',

        // 6. Screenshots
        screensTag: 'MOBILE INTERFACE ARCHITECTURE • FIGMA 7-SCREEN SUITE',
        screensTitle: 'स्क्रीनशॉट्स (Screenshots)',
        screensDesc: 'फिग्मा प्रमाणित ७ पावन स्क्रीन — बुजुर्गों और युवाओं के लिए सहज अनुभव।',
        screensSectionTag: 'MOBILE INTERFACE ARCHITECTURE • FIGMA 7-SCREEN SUITE',
        screensSectionTitle: 'स्क्रीनशॉट्स (Screenshots)',
        screensSectionDesc: 'फिग्मा प्रमाणित ७ पावन स्क्रीन — बुजुर्गों और युवाओं के लिए सहज अनुभव।',
        screensBadge: '७ प्रमाणित फिग्मा फ्रेम्स • फ़्लटर क्लीन आर्किटेक्चर',
        screen1Title: 'Screen 01 • गृह (Home)',
        screen1CapTitle: 'ANVAY Home',
        screen1CapDesc: 'सूर्योदय तिथि, संध्या विशेष पाठ, देव दर्शन और त्वरित आरती लांचर।',
        screen2Title: 'Screen 02 • देव दर्शन (Deity Explorer)',
        screen2CapTitle: 'Deity Explorer',
        screen2CapDesc: 'शिव, कृष्ण, दुर्गा, हनुमान सहित ३३ पावन देव परंपराएँ और तीर्थ दर्शन।',
        screen3Title: 'Screen 03 • संग्रह (Library & Works)',
        screen3CapTitle: 'Library & Works',
        screen3CapDesc: '४५+ रचनाएँ, १६ संग्रह, त्वरित खोज और ऑफलाइन बुकमार्क्स।',
        screen4Title: 'Screen 04 • पावन वाचन (Sacred Reader)',
        screen4CapTitle: 'Sacred Pooja Reader',
        screen4CapDesc: 'बड़े स्पष्ट अक्षर, संस्कृत उच्चारण, ऑटो-स्क्रॉल और स्क्रीन वेक-लॉक।',
        screen5Title: 'Screen 05 • वाचक सुविधा (Reader Settings)',
        screen5CapTitle: 'Reader Settings & Controls',
        screen5CapDesc: 'ऑटो-स्क्रॉल गति नियंत्रण, मंदिर घंटी ध्वनि और सुगम फ़ॉन्ट आकार विस्तारक।',
        screen6Title: 'Screen 06 • नित्य नियम (Nitya Niyam)',
        screen6CapTitle: 'Nitya Niyam & Daily Streaks',
        screen6CapDesc: 'दैनिक पूजा संकल्प, ७ दिवसीय साधना प्रगति, संध्या पाठ स्मरण और १००% ऑफलाइन रिकॉर्ड।',
        screen7Title: 'Screen 07 • गोपनीयता एवं सेटिंग्स (Privacy & Settings)',
        screen7CapTitle: 'Privacy & Compliance',
        screen7CapDesc: 'शून्य टेलीमेट्री, १००% ऑफ़लाइन सुरक्षित डेटा, प्ले स्टोर अनुपालन और पूर्ण गोपनीयता संकल्प।',
        screen8Title: 'Screen 08 • अनवरत कथा वाचन (Story Stream)',
        screen8CapTitle: 'Seamless Story Stream',
        screen8CapDesc: 'शांत अविरल कथा पाठ, स्पष्ट फ़ॉन्ट आकार, संस्कृत श्लोक कार्ड और अध्याय नेविगेशन।',

        // 7. Promise
        promiseTag: 'OUR PROMISE TO YOU',
        promiseTitle: 'आपकी भक्ति, आपकी पसंद',
        promiseBadge: '१००% शुद्ध एवं सुरक्षित',
        promiseAdFreeTitle: 'कोई विज्ञापन नहीं',
        promiseAdFreeDesc: 'आपकी प्रार्थना और पठन के दौरान कोई अवांछित विज्ञापन नहीं।',
        promiseSimpleTitle: 'सरल और सुगम',
        promiseSimpleDesc: 'स्वच्छ और सरल अनुभव, जिससे आप केवल अपनी भक्ति पर ध्यान केंद्रित कर सकें।',
        promiseOfflineTitle: 'आपके साथ, कहीं भी',
        promiseOfflineDesc: 'एक बार उपलब्ध कराई गई रचनाओं को बिना इंटरनेट के भी पढ़ें।',
        promisePrivacyTitle: 'आपकी गोपनीयता का सम्मान',
        promisePrivacyDesc: 'आपकी व्यक्तिगत जानकारी और निजता को हम सर्वोच्च प्राथमिकता देते हैं।',

        // 8. Heritage
        heritageTag: 'OUR TIMELESS HERITAGE',
        heritageTitle: 'हमारी संस्कृति, हमारी अमूल्य धरोहर',
        heritageP1: 'भारतीय भक्ति परंपरा सदियों से हमें श्रद्धा, संस्कार और जीवन मूल्यों का मार्ग दिखाती आ रही है।',
        heritageP2: 'भगवान के भजन, संतों की वाणी, पवित्र स्तोत्र और धार्मिक रचनाएँ केवल शब्द नहीं – वे हमारी संस्कृति और विरासत का अमूल्य हिस्सा हैं।',
        heritageP3: 'अन्वय का उद्देश्य इस अमूल्य विरासत को सरलता से जन-जन तक पहुँचाना और नई पीढ़ी को इससे जोड़ना है।',

        // 9. Literature
        litTag: 'EXPLORE OUR SACRED LITERATURE',
        litTitle: 'संतों, भक्तों और शास्त्रों की अमूल्य रचनाएँ',
        litDesc: 'हमारी भक्ति परंपरा में अनेक महान संतों, कवियों और भक्तों ने अमूल्य रचनाएँ प्रदान की हैं।',
        litBadge: 'अमूल्य भक्ति साहित्य',
        litVallabhTitle: 'महाप्रभु वल्लभाचार्य',
        litVallabhDesc: 'श्री वल्लभाचार्य जी की पुष्टि भक्ति परंपरा और पवित्र रचनाएँ।',
        litNarsinhTitle: 'संत नरसिंह मेहता',
        litNarsinhDesc: 'गुजराती भक्ति साहित्य के आदि कवि संत नरसिंह मेहता की अमर रचनाएँ।',
        litMirabaiTitle: 'संत मीराबाई',
        litMirabaiDesc: 'श्रीकृष्ण के प्रति अनन्य प्रेम और समर्पण से परिपूर्ण पावन भजन।',
        litGitaTitle: 'श्रीमद्भगवद्गीता',
        litGitaDesc: 'जीवन, कर्म, धर्म और आध्यात्मिक ज्ञान का शाश्वत पावन संदेश।',
        litTraditionTitle: 'हमारी पावन परंपरा',
        litTraditionDesc: 'विभिन्न संतों, भक्तों और पावन धार्मिक परंपराओं की रचनाओं का संगम।',

        // 10. Download
        downloadTag: 'DOWNLOAD APP',
        downloadTitle: 'आपका भक्ति साथी – अन्वय',
        downloadDesc: 'अपनी दैनिक प्रार्थना और पवित्र पाठ को और भी सरल बनाएं। अपने प्रिय भजन, आरती, चालीसा और स्तोत्र सदैव अपने साथ रखें।',
        downloadBadge: 'एंड्रॉइड संस्करण ०.१ (बिल्ड १)',
        dlApkTitle: 'डायरेक्ट APK इंस्टॉलेशन (Android 8.0+)',
        dlApkDesc: 'सीधे अपने एंड्रॉइड स्मार्टफोन, टैबलेट या होम मंदिर स्क्रीन में इंस्टॉल करें। १००% सुरक्षित और विज्ञापन-मुक्त।',
        btnDownloadApkCard: 'Download APK (v0.10 • 20.4 MB)',
        stepNum1: '१',
        stepNum2: '२',
        stepNum3: '३',
        step1Title: '१. डाउनलोड करें',
        step1Desc: 'बटन पर क्लिक करके सुरक्षित APK फ़ाइल प्राप्त करें।',
        step2Title: '२. इंस्टॉल करें',
        step2Desc: 'डाउनलोड की गई फ़ाइल खोलें और \'Install\' चुनें।',
        step3Title: '३. साधना शुरू करें',
        step3Desc: 'बिना किसी लॉगिन के तुरंत भक्ति में लीन हों।',

        // 11. Closing
        closingSanskrit: 'सर्वे भवन्तु सुखिनः । सर्वे सन्तु निरामयाः ॥',
        closingTranslation: 'सभी सुखी रहें, सभी निरोगी रहें और सभी का जीवन शांति एवं समृद्धि से परिपूर्ण हो।',
        closingSalutation: 'भक्ति, श्रद्धा और सद्भावना के साथ।',

        // 12. Footer
        footerBrandDesc: 'भक्ति, संस्कृति और परंपरा को समर्पित एक विनम्र प्रयास। हमारी पावन रचनाओं और आध्यात्मिक साहित्य को सुगमता से सब तक पहुँचाने का प्रयास।',
        footerColExplore: 'Explore',
        footerColInfo: 'Information',
        footerAarti: 'आरती',
        footerBhajan: 'भजन',
        footerChalisa: 'चालीसा',
        footerStotra: 'स्तोत्र',
        footerMantra: 'मंत्र',
        footerSantvani: 'संतवाणी',
        footerAbout: 'हमारे बारे में',
        footerPrivacy: 'गोपनीयता नीति',
        footerContact: 'संपर्क करें',
        footerDownload: 'ऐप डाउनलोड करें',
        footerRights: '© ANVAY. सर्वाधिकार सुरक्षित।',
        footerMotto: 'श्रद्धा • भक्ति • संस्कृति',

        // Privacy Modal
        modalPrivacyTitle: 'भक्त गोपनीयता नीति एवं डेटा सुरक्षा संकल्प',
        modalTitle: 'भाषा चुनें (Select Language)',
        modalPledge: '🛡️ १००% शून्य विज्ञापन और शून्य ट्रैकर संकल्प: अन्वय किसी भी भक्त का व्यक्तिगत डेटा, फोन नंबर, ईमेल या लोकेशन एकत्र नहीं करती है।',
        modalSec1Title: '१. सूचना संग्रह एवं उपयोग',
        modalSec1Desc: 'हमारा ऐप और पोर्टल भक्तों की पूर्ण गोपनीयता का सम्मान करता है। हम किसी भी तृतीय-पक्ष विज्ञापन नेटवर्क (AdMob, Facebook) का उपयोग नहीं करते हैं। आपके सभी बुकमार्क और पठन प्रगति आपके डिवाइस पर सुरक्षित रहती है।',
        modalSec2Title: '२. Google Play Data Safety प्रमाणन',
        modalSec2Desc: 'गूगल प्ले स्टोर डेटा सुरक्षा नीति के अनुसार, अन्वय \'No Data Collected or Shared\' के अंतर्गत प्रमाणित है।',
        modalSec3Title: '३. १००% ऑफलाइन स्वायत्तता',
        modalSec3Desc: 'एक बार ऐप डाउनलोड हो जाने के बाद, सभी स्तोत्र, आरती और चालीसा बिना इंटरनेट के पूरी तरह ऑफलाइन काम करते हैं।',
        modalContact: 'संपर्क: privacy@anvay.org • संस्करण: २.४.१ (Build 108)'
      },

      // ----------------------------------------------------------------------
      // SANSKRIT (Authentic Devanagari Sanskrit)
      // ----------------------------------------------------------------------
      sa: {
        pageTitle: 'अन्वय (ANVAY) — भवतः नित्यभक्तिसहचरः',
        appName: 'अन्वय (ANVAY)',
        appTagline: 'भवतः नित्यभक्तिसहचरः',
        navHome: 'गृहम्',
        navFeatures: 'वैशिष्ट्यानि',
        navScreens: 'चित्राणि',
        navAbout: 'अस्मद्विषये',
        navPrivacy: 'गोपनीयता',
        navDownloadApp: 'अनुप्रयोगं प्राप्नुवन्तु',

        // Hero Section
        heroTag: 'भक्तिः, श्रद्धा, संस्कृतेः सङ्गमश्च',
        heroTitle: 'अन्वय – भक्तिः, श्रद्धा, संस्कृतेः सङ्गमश्च',
        heroSubtitle: 'भवतः नित्यपूजां, प्रार्थनां, भक्तिं च अधिकं सरलाम् आनन्दमयीं च कुर्वन्तु।',
        heroDesc: 'भजनानि, आरार्तिकाः, चालीसाः, स्तोत्राणि, पवित्राः मन्त्राश्च अधुना भवतां चलदूरभाषे। अस्माकं परम्परया संस्कृत्या च सह सम्बद्धतायाः सरलः मार्गः।',
        btnDownloadApk: 'Download APK (v0.10 • 20.4 MB)',
        btnExplore: 'अन्वय अन्वेषणं कुर्वन्तु',
        statWorksCount: '४५+',
        statCollectionsCount: '१६',
        statOfflineCount: '१००%',
        statAdFreeCount: '०',
        hlWorks: '४५+ भक्तिरचनाः',
        hlCollections: '१६ विविधाः सङ्ग्रहाः',
        hlOffline: 'सम्पर्कविहीनं पठनम्',
        hlAdFree: 'विज्ञापनरहितः अनुभवः',

        // 3. Discover
        discoverTag: 'DISCOVER THE WORLD OF DEVOTION',
        discoverTitle: 'भवतः भक्तेः कृते एकः सुन्दरः सङ्ग्रहः',
        discoverDesc: 'भवतः नित्यपूजातः आरभ्य विशिष्टधार्मिकपर्वाणि यावत्, आवश्यकाः भक्तिरचनाः एकत्रैव प्राप्नुवन्तु।',
        discoverBadge: '६ पवित्रश्रेण्यः',
        catAartiTitle: 'आरार्तिका (Aarti)',
        catAartiDesc: 'प्रियदेवतानाम् आरार्तिकया सह भक्तौ लीनाः भवन्तु।',
        catBhajanTitle: 'भजनम् (Bhajan)',
        catBhajanDesc: 'भक्तिभावपूर्णैः पारम्परिकभजनैः सह आनन्दम् अनुभवन्तु।',
        catChalisaTitle: 'चालीसा (Chalisa)',
        catChalisaDesc: 'प्रसिद्धचालीसायाः सुलभतया पारायणं कुर्वन्तु।',
        catStotraTitle: 'स्तोत्रम् (Stotra)',
        catStotraDesc: 'प्राचीनस्तोत्रैः पवित्रश्लोकैश्च सह आध्यात्मिकं सम्बन्धम् अनुभवन्तु।',
        catMantraTitle: 'मन्त्रः (Mantra)',
        catMantraDesc: 'दैनिकजपाय प्रार्थनायै च पवित्राः मन्त्राः।',
        catSantvaniTitle: 'सन्तवाणी (Santvani)',
        catSantvaniDesc: 'गुर्जरप्रदेशस्य सन्तानां भक्तानां च अमूल्याः रचनाः।',

        // 4. Companion
        companionTag: 'YOUR DAILY SPIRITUAL COMPANION',
        companionTitle: 'प्रत्येकदिवसस्य आरम्भः भक्त्या सह',
        companionDesc: 'भवतः प्रातःप्रार्थना भवतु अथवा सायमारार्तिका, अन्वय सर्वदा भवद्भिः सह अस्ति।',
        compNum1: '०१',
        compNum2: '०२',
        compNum3: '०૩',
        compNum4: '०४',
        compMorningTitle: 'प्रातःप्रार्थना',
        compMorningDesc: 'प्रभातियाभिः पवित्रमन्त्रैश्च सह दिनस्य शुभम् आरम्भं कुर्वन्तु।',
        compDailyTitle: 'दैनिकपूजा',
        compDailyDesc: 'स्वकीयान् नित्यपाठान् आरार्तिकाश्च सरलेन अन्विष्य पठन्तु।',
        compPeaceTitle: 'श्रद्धा शान्तिश्च',
        compPeaceDesc: 'किञ्चित् समयं प्रार्थनायै समर्पयन्तु, मनश्च सकारात्मकं कुर्वन्तु।',
        compHeritageTitle: 'परम्परायाः रक्षणम्',
        compHeritageDesc: 'अस्माकं संस्कृतिं भक्तिसाहित्यं च आगामिपीढ्यै समर्पयन्तु।',

        // 5. Experience
        expTag: 'A READING EXPERIENCE MADE FOR EVERYONE',
        expTitle: 'भवतः भाषा, भवतः भक्तिः',
        expDesc: 'अन्वय सर्वेषां वयोवर्गाणां भक्तानां कृते सरला सुगमा च रचिता अस्ति।',
        expLangTitle: 'गुजराती संस्कृतं च',
        expLangDesc: 'गुजराती संस्कृतयोः पवित्राः रचनाः पठन्तु।',
        expPronounceTitle: 'सरलम् उच्चारणम्',
        expPronounceDesc: 'संस्कृतश्लोकानाम् उच्चारणस्य अवगमने सहायकं मार्गदर्शनं प्राप्नुवन्तु।',
        expMeaningTitle: 'अर्थपूर्णं पठनम्',
        expMeaningDesc: 'पवित्ररचनानाम् अवगमनाय शिक्षायै च अनुकूलः अनुभवः।',
        expChoiceTitle: 'भवतः रुच्यनुसारम्',
        expChoiceDesc: 'स्वसौलभ्यानुसारं पठनस्य भाषां शैलीं च चिनोतु।',

        // 6. Screenshots
        screensTag: 'MOBILE INTERFACE ARCHITECTURE • FIGMA 7-SCREEN SUITE',
        screensTitle: 'चित्राणि (Screenshots)',
        screensDesc: 'फिग्मा-प्रमाणिताः ७ पवित्राः प्रदर्शिकाः — ज्येष्ठेभ्यः युवेभ्यश्च सहजः अनुभवः।',
        screensSectionTag: 'MOBILE INTERFACE ARCHITECTURE • FIGMA 7-SCREEN SUITE',
        screensSectionTitle: 'चित्राणि (Screenshots)',
        screensSectionDesc: 'फिग्मा-प्रमाणिताः ७ पवित्राः प्रदर्शिकाः — ज्येष्ठेभ्यः युवेभ्यश्च सहजः अनुभवः।',
        screensBadge: '७ प्रमाणितानि फिग्मा-चित्राणि • फ्लटर-रचना',
        screen1Title: 'Screen 01 • गृहम् (Home)',
        screen1CapTitle: 'ANVAY Home',
        screen1CapDesc: 'सूर्योदयतिथिः, सन्ध्याविशेषपाठः, देवदर्शनं त्वरितारार्तिका च।',
        screen2Title: 'Screen 02 • देवदर्शनम् (Deity Explorer)',
        screen2CapTitle: 'Deity Explorer',
        screen2CapDesc: 'शिव-विष्णु-दुर्गा-हनुमत्-सहिताः ३३ पवित्रदेवपरम्पराः तीर्थदर्शनानि च।',
        screen3Title: 'Screen 03 • सङ्ग्रहः (Library & Works)',
        screen3CapTitle: 'Library & Works',
        screen3CapDesc: '४५+ रचनाः, १६ सङ्ग्रहाः, द्रुतशोधनं सम्पर्करहितं चिह्नीकरणं च।',
        screen4Title: 'Screen 04 • पावनवाचनम् (Sacred Reader)',
        screen4CapTitle: 'Sacred Pooja Reader',
        screen4CapDesc: 'बृहदक्षराणि, संस्कृतोच्चारणम्, स्वतः-सरणं पटजागृतिश्च।',
        screen5Title: 'Screen 05 • वाचकसुविधा (Reader Settings)',
        screen5CapTitle: 'Reader Settings & Controls',
        screen5CapDesc: 'स्वतः-सरणागतिनियन्त्रणं, मन्दिरघण्टानादः ज्येष्ठानां कृते बृहदक्षराणि च।',
        screen6Title: 'Screen 06 • नित्यनियमः (Nitya Niyam)',
        screen6CapTitle: 'Nitya Niyam & Daily Streaks',
        screen6CapDesc: 'दैनिकसङ्कल्पः, ७-दिवसीयसाधनाप्रगतिः, सन्ध्यापाठस्मरणं १००% सम्पर्कविहीना प्रगतिश्च।',
        screen7Title: 'Screen 07 • गोपनीयता विन्यासाश्च (Privacy & Settings)',
        screen7CapTitle: 'Privacy & Compliance',
        screen7CapDesc: 'शून्य-दूरमितिः, १००% सम्पर्कविहीन-सुरक्षित-दत्तांशः गोपनीयता-सङ्कल्पश्च।',
        screen8Title: 'Screen 08 • अविरत-कथा-वाचनम् (Story Stream)',
        screen8CapTitle: 'Seamless Story Stream',
        screen8CapDesc: 'प्रशान्तम् अनवरतं कथापठनं, गत्यात्मक-अक्षरप्रमाणं श्लोकविभागाश्च।',

        // 7. Promise
        promiseTag: 'OUR PROMISE TO YOU',
        promiseTitle: 'भवतः भक्तिः, भवतः रुचिः',
        promiseBadge: '१००% शुद्धं सुरक्षितं च',
        promiseAdFreeTitle: 'विज्ञापनानि न सन्ति',
        promiseAdFreeDesc: 'भवतः प्रार्थनायाः पठनस्य च मध्ये कापि अवांछितानि विज्ञापनानि न भविष्यन्ति।',
        promiseSimpleTitle: 'सरलं सुगमं च',
        promiseSimpleDesc: 'निर्मलः सरलश्च अनुभवः, येन भवन्तः केवलं स्वभक्तौ एकाग्रतां कर्तुं शक्नुवन्ति।',
        promiseOfflineTitle: 'भवद्भिः सह, कुत्रापि',
        promiseOfflineDesc: 'सकृत् प्राप्ताः रचनाः अन्तर्जालं विनापि पठन्तु।',
        promisePrivacyTitle: 'भवतः गोपनीयतायाः आदरः',
        promisePrivacyDesc: 'भवतां व्यक्तिगतसूचनां गोपनीयतां च वयं सर्वोपरि मन्यामहे।',

        // 8. Heritage
        heritageTag: 'OUR TIMELESS HERITAGE',
        heritageTitle: 'अस्माकं संस्कृतिः, अस्माकं अमूल्या धरोहरः',
        heritageP1: 'भारतीया भक्तिपरम्परा शताब्दिभ्यः अस्मान् श्रद्धायाः, संस्काराणां, जीवनमूल्यानां च मार्गं दर्शयति।',
        heritageP2: 'भगवतः भजनानि, सन्तानां वाणी, पवित्राणि स्तोत्राणि च न केवलं शब्दाः – अस्माकं संस्कृतेः विरासतस्य च अमूल्यः भागः अस्ति।',
        heritageP3: 'अन्वयस्य उद्देश्यम् इमम् अमूल्यं वारसं सुलभतया जनेभ्यः प्रापणं नवीनां पीढीं च अनेन सह योजनम् अस्ति।',

        // 9. Literature
        litTag: 'EXPLORE OUR SACRED LITERATURE',
        litTitle: 'सन्तानां, भक्तानां शास्त्राणां च अमूल्याः रचनाः',
        litDesc: 'अस्माकं भक्तिपरम्परायां बहुभिः महानुभावैः सन्तैः, कविभिः भक्तैश्च अमूल्याः रचनाः प्रदत्ताः।',
        litBadge: 'अमूल्यं भक्तिसाहित्यम्',
        litVallabhTitle: 'महाप्रभु वल्लभाचार्यः',
        litVallabhDesc: 'श्रीवल्लभाचार्यस्य पुष्टिभक्तिपरम्परा पवित्राः रचनाश्च।',
        litNarsinhTitle: 'सन्त नरसिंह मेहता',
        litNarsinhDesc: 'गुर्जरभक्तिसाहित्यस्य आदिकवेः सन्त नरसिंहस्य अमराः रचनाः।',
        litMirabaiTitle: 'सन्त मीराबाई',
        litMirabaiDesc: 'श्रीकृष्णं प्रति अनन्यभक्तिपूर्णाः पदाः भजनानि च।',
        litGitaTitle: 'श्रीमद्भगवद्गीता',
        litGitaDesc: 'जीवनस्य, कर्मणः, धर्मस्य आध्यात्मिकज्ञानस्य च अमूल्यः पावनसन्देशः।',
        litTraditionTitle: 'अस्माकं परम्परा',
        litTraditionDesc: 'विविधसन्तानां, भक्तानां धार्मिकपरम्पराणां च रचनानां सङ्गमः।',

        // 10. Download
        downloadTag: 'DOWNLOAD APP',
        downloadTitle: 'भवतः भक्तिसहचरः – अन्वय',
        downloadDesc: 'भवतः दैनिकप्रार्थनां पावनपाठं च अधिकं सुलभं कुर्वन्तु। स्वप्रियाणि भजनानि, आरार्तिकाः, चालीसाः स्तोत्राणि च सर्वदा स्वसह स्थापयन्तु।',
        downloadBadge: 'एण्ड्रोइड् संस्करणम् ०.१ (बिल्ड १)',
        dlApkTitle: 'साक्षात् APK संस्थापनम् (Android 8.0+)',
        dlApkDesc: 'साक्षात् स्वस्य एण्ड्रोइड् चलदूरभाषे, पट्टिकायां वा संस्थापयन्तु। १००% सुरक्षितं विज्ञापनरहितं च।',
        btnDownloadApkCard: 'Download APK (v0.10 • 20.4 MB)',
        stepNum1: '१',
        stepNum2: '२',
        stepNum3: '३',
        step1Title: '१. डाउनलोड कुर्वन्तु',
        step1Desc: 'पिञ्जं नुत्वा सुरक्षितां APK सञ्चिकां प्राप्नुवन्तु।',
        step2Title: '२. संस्थापयन्तु',
        step2Desc: 'सञ्चिकाम् उद्घाट्य \'Install\' इति विकल्पं चिनोतु।',
        step3Title: '३. साधनाम् आरभन्तु',
        step3Desc: 'प्रवेशं विना एव तत्क्षणमेव भक्तौ निमग्नाः भवन्तु।',

        // 11. Closing
        closingSanskrit: 'सर्वे भवन्तु सुखिनः । सर्वे सन्तु निरामयाः ॥',
        closingTranslation: 'सर्वे सुखिनः भवन्तु, सर्वे रोगात् मुक्ताः भवन्तु, सर्वेषां जीवनं शान्त्या समृद्ध्या च परिपूर्णं भवतु।',
        closingSalutation: 'भक्त्या, श्रद्धया, सद्भावेन च।',

        // 12. Footer
        footerBrandDesc: 'भक्तये, संस्कृतये परम्परायै च समर्पितः एकः विनम्रः प्रयासः। अस्माकं पावनरचनाः सुलभतया सर्वान् प्रापयितुम् अस्माकं यत्नः।',
        footerColExplore: 'Explore',
        footerColInfo: 'Information',
        footerAarti: 'आरार्तिका',
        footerBhajan: 'भजनम्',
        footerChalisa: 'चालीसा',
        footerStotra: 'स्तोत्रम्',
        footerMantra: 'मन्त्रः',
        footerSantvani: 'सन्तवाणी',
        footerAbout: 'अस्मद्विषये',
        footerPrivacy: 'गोपनीयतानीतिः',
        footerContact: 'सम्पर्कं कुर्वन्तु',
        footerDownload: 'अनुप्रयोगं प्राप्नुवन्तु',
        footerRights: '© ANVAY. सर्वाधिकारः सुरक्षितः।',
        footerMotto: 'श्रद्धा • भक्तिः • संस्कृतिः',

        // Privacy Modal
        modalPrivacyTitle: 'भक्तगोपनीयतानीतिः दत्तसुरक्षासङ्कल्पश्च',
        modalTitle: 'भाषां चिनोतु (Select Language)',
        modalPledge: '🛡️ १००% शून्य-विज्ञापनं शून्य-अनुगमक-सङ्कल्पः: अन्वय कस्यापि भक्तस्य व्यक्तिगतं दत्तं, चलदूरभाषसंख्यां, ईमेल वा न गृह्णाति।',
        modalSec1Title: '१. सूचनासङ्ग्रहः उपयोगश्च',
        modalSec1Desc: 'अस्माकं अनुप्रयोगः भक्तानां पूर्णगोपनीयतायाः आदरं करोति। वयं कस्यापि तृतीयपक्षविज्ञापनजालस्य उपयोगं न कुर्मः।',
        modalSec2Title: '२. Google Play Data Safety प्रमाणनम्',
        modalSec2Desc: 'गूगल प्ले स्टोर नीत्यनुसारं, अन्वय \'No Data Collected or Shared\' इत्यन्तर्गतं प्रमाणिता अस्ति।',
        modalSec3Title: '३. सम्पर्कविहीना स्वायत्तता',
        modalSec3Desc: 'अनुप्रयोगं प्राप्य सर्वाणि स्तोत्राणि अन्तर्जालं विना पूर्णतया कार्यं कुर्वन्ति।',
        modalContact: 'सम्पर्कः: privacy@anvay.org • संस्करणम्: २.४.१ (Build 108)'
      }
    };
  }

  init() {
    try {
      const saved = localStorage.getItem(this.storageKey);
      if (saved && this.dictionary[saved]) {
        this.currentLang = saved;
      } else {
        this.currentLang = 'en';
      }
    } catch (_) {
      this.currentLang = 'en';
    }

    this.renderLanguageModal();
    this.applyLocalization(this.currentLang);
    this.bindEvents();
  }

  renderLanguageModal() {
    const grid = document.getElementById('lang-modal-grid');
    if (!grid) return;

    // Use canonical .lang-choice-btn CSS styling
    grid.innerHTML = this.languages.map(lang => `
      <button type="button" class="lang-choice-btn ${lang.code === this.currentLang ? 'active' : ''}" data-code="${lang.code}">
        <span class="lang-choice-native">${lang.name}</span>
        <span class="lang-choice-eng">${lang.englishName}</span>
      </button>
    `).join('');
  }

  setLanguage(langCode) {
    if (!this.dictionary[langCode]) return;
    this.currentLang = langCode;
    try {
      localStorage.setItem(this.storageKey, langCode);
    } catch (_) {}

    this.applyLocalization(langCode);
    this.renderLanguageModal();

    // Trigger anonymous telemetry for language change
    try {
      const telemetry = window.anvayTelemetry || window.bhaktiTelemetry;
      if (telemetry) {
        telemetry.trackEvent('language_changed', 'preferences', { language: langCode });
      }
    } catch (_) {}
  }

  applyLocalization(langCode) {
    document.documentElement.lang = langCode;
    const trans = this.dictionary[langCode] || this.dictionary.gu;

    // Update document title
    if (trans.pageTitle) {
      document.title = trans.pageTitle;
    }

    // Update all elements with data-i18n
    document.querySelectorAll('[data-i18n]').forEach(el => {
      const key = el.getAttribute('data-i18n');
      if (trans[key] !== undefined) {
        el.textContent = trans[key];
      }
    });

    // Update primary button display in header
    const primaryScriptBtn = document.getElementById('btn-primary-script');
    if (primaryScriptBtn) {
      const current = this.languages.find(l => l.code === langCode);
      if (current) {
        primaryScriptBtn.textContent = current.name;
      }
    }
  }

  openModal() {
    const modal = document.getElementById('lang-modal');
    if (modal) {
      modal.classList.add('active');
      document.body.style.overflow = 'hidden';
    }
  }

  closeModal() {
    const modal = document.getElementById('lang-modal');
    if (modal) {
      modal.classList.remove('active');
      document.body.style.overflow = '';
    }
  }

  bindEvents() {
    const openBtn = document.getElementById('btn-open-lang-modal');
    const closeBtn = document.getElementById('btn-close-lang-modal');
    const modal = document.getElementById('lang-modal');
    const grid = document.getElementById('lang-modal-grid');

    if (openBtn) {
      openBtn.addEventListener('click', (e) => {
        e.preventDefault();
        e.stopPropagation();
        this.openModal();
      });
    }

    if (closeBtn) {
      closeBtn.addEventListener('click', () => this.closeModal());
    }

    if (modal) {
      modal.addEventListener('click', e => {
        if (e.target === modal) this.closeModal();
      });
    }

    // Event delegation on grid for 100% reliable click interception
    if (grid) {
      grid.addEventListener('click', (e) => {
        const btn = e.target.closest('.lang-choice-btn');
        if (!btn) return;
        const code = btn.getAttribute('data-code');
        if (code) {
          this.setLanguage(code);
          this.closeModal();
        }
      });
    }
  }
}

/* ==========================================================================
   2. Privacy Policy Modal Service
   ========================================================================== */
class PrivacyModalService {
  constructor() {
    this.modal = document.getElementById('privacy-modal');
  }

  init() {
    if (!this.modal) return;

    // Attach open handlers
    document.querySelectorAll('.btn-open-privacy, [href="#privacy"]').forEach(el => {
      el.addEventListener('click', (e) => {
        e.preventDefault();
        this.open();
      });
    });

    const closeBtn = document.getElementById('btn-close-privacy-modal');
    if (closeBtn) {
      closeBtn.addEventListener('click', () => this.close());
    }

    this.modal.addEventListener('click', (e) => {
      if (e.target === this.modal) this.close();
    });

    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && this.modal.classList.contains('active')) {
        this.close();
      }
    });
  }

  open() {
    if (this.modal) {
      this.modal.classList.add('active');
      document.body.style.overflow = 'hidden';
    }
  }

  close() {
    if (this.modal) {
      this.modal.classList.remove('active');
      document.body.style.overflow = '';
    }
  }
}

/* ==========================================================================
   3. Navigation, Telemetry & Download Tracking Service
   ========================================================================== */
class UINavigationService {
  constructor() {
    this.header = document.querySelector('.site-header');
    this.mobileToggle = document.getElementById('btn-mobile-toggle');
    this.navLinks = document.querySelector('.nav-links');
  }

  init() {
    this.initScrollHeader();
    this.initMobileMenu();
    this.initSmoothScroll();
    this.initDownloadTracking();
    this.initPageTelemetry();
  }

  initScrollHeader() {
    if (!this.header) return;
    window.addEventListener('scroll', () => {
      if (window.scrollY > 40) {
        this.header.classList.add('scrolled');
      } else {
        this.header.classList.remove('scrolled');
      }
    }, { passive: true });
  }

  initMobileMenu() {
    if (!this.mobileToggle || !this.navLinks) return;
    this.mobileToggle.addEventListener('click', () => {
      this.navLinks.classList.toggle('active');
      this.mobileToggle.classList.toggle('active');
    });

    // Close on link click
    this.navLinks.querySelectorAll('a').forEach(link => {
      link.addEventListener('click', () => {
        this.navLinks.classList.remove('active');
        this.mobileToggle.classList.remove('active');
      });
    });
  }

  initSmoothScroll() {
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
      anchor.addEventListener('click', (e) => {
        const targetId = anchor.getAttribute('href');
        if (targetId === '#' || targetId === '#privacy') return;

        const targetEl = document.querySelector(targetId);
        if (targetEl) {
          e.preventDefault();
          const headerOffset = 80;
          const elementPosition = targetEl.getBoundingClientRect().top;
          const offsetPosition = elementPosition + window.pageYOffset - headerOffset;

          window.scrollTo({
            top: offsetPosition,
            behavior: 'smooth'
          });
        }
      });
    });
  }

  trackEvent(eventName, category, metadata) {
    try {
      const payload = {
        eventName,
        category: category || 'portal',
        platform: 'web',
        metadata: metadata || {}
      };

      const dataStr = JSON.stringify(payload);

      if (navigator.sendBeacon) {
        const blob = new Blob([dataStr], { type: 'application/json' });
        navigator.sendBeacon('/api/events', blob);
      } else {
        fetch('/api/events', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: dataStr,
          keepalive: true
        }).catch(() => {});
      }
    } catch (_) {}
  }

  initDownloadTracking() {
    // Intercept all APK download buttons
    document.querySelectorAll('a[href$=".apk"], .btn-apk-download').forEach(link => {
      link.addEventListener('click', () => {
        const source = link.getAttribute('data-download-source') || link.className || 'web_portal';
        const href = link.getAttribute('href') || '';
        const filename = href.split('/').pop() || 'anvay-v0.8-arm64-v8a.apk';
        this.trackEvent('apk_download', 'download', {
          source,
          filename,
          version: '0.10'
        });
      });
    });

    // Checksum Copy Button
    const copyChecksumBtn = document.getElementById('btn-copy-checksum');
    if (copyChecksumBtn) {
      copyChecksumBtn.addEventListener('click', async () => {
        const codeEl = document.getElementById('apk-sha256-code');
        if (codeEl) {
          try {
            await navigator.clipboard.writeText(codeEl.textContent.trim());
            const orig = copyChecksumBtn.textContent;
            copyChecksumBtn.textContent = 'Copied! ✓';
            setTimeout(() => { copyChecksumBtn.textContent = orig; }, 2000);
          } catch (_) {}
        }
      });
    }
  }

  initPageTelemetry() {
    this.trackEvent('portal_page_view', 'engagement', {
      screen: 'home_portal',
      referrer: document.referrer || 'direct'
    });
  }
}

/* ==========================================================================
   4. Application Bootstrap
   ========================================================================== */
document.addEventListener('DOMContentLoaded', () => {
  const l10n = new LocalizationService();
  l10n.init();

  const privacyModal = new PrivacyModalService();
  privacyModal.init();

  const nav = new UINavigationService();
  nav.init();

  window.anvayTelemetry = nav;
  window.bhaktiTelemetry = nav;
});
