import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'app_locale.dart';
import 'story_strings.dart';

/// Central devotional localization service providing translations across
/// 7 Indian languages (Gujarati, Hindi, Sanskrit, Marathi, Bengali, Tamil, Telugu) + English.
class AppLocalizations {
  final Locale locale;
  final Map<String, String> _customOverrides;

  AppLocalizations(this.locale, [this._customOverrides = const {}]);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      AppLocalizationsDelegate();

  static const Map<String, Map<String, String>> _bundledValues = {
    'gu': {
      'appName': 'અન્વય',
      'appNameSub': 'ANVAY',
      'appTagline': 'સચિત્ર ભારતીય કથા વિશ્વ',
      'tabHome': 'ગૃહ',
      'tabWorlds': 'વિશ્વ',
      'tabDeities': 'દેવ દર્શન',
      'tabLibrary': 'સંગ્રહ',
      'tabNiyam': 'નિત્ય નિયમ',
      'tabSearch': 'શોધો',
      'tabSaved': 'સાચવેલ',
      'tabSettings': 'સેટિંગ્સ',
      'startChanting': 'પાઠ શરૂ કરો',
      'recite': 'વાંચો',
      'offlineReady': '૭૫+ કથાઓ ઑફલાઇન',
      'viewAll': 'બધા જુઓ',
      'categories': 'પ્રકાર અનુસાર સંગ્રહ',
      'allWorks': 'સંપૂર્ણ ગ્રંથાલય',
      'masterStotras': 'લોકપ્રિય મહાસ્તોત્રો',
      'dualScript': 'બેવડી લિપિ',
      'morningRoutine': 'સવારનો નિત્ય નિયમ',
      'eveningRoutine': 'સંધ્યા નિત્ય નિયમ',
      'offlineStatus': 'ઑફલાઇન પેક સ્થિતિ',
      'searchHint': 'લખો: શિવ તાંડવ, Shiv, Hanuman, અષ્ટક...',
      'noResults': 'કોઈ પરિણામ મળ્યું નથી.',
      'languageSettings': 'ભાષા અને વાંચન પસંદગીઓ',
      'interfaceLanguage': 'એપ ઇન્ટરફેસ ભાષા (7 Indian + English)',
      'scriptDisplay': 'પૂજા વાચક લિપિ પ્રદર્શન',
      'keepAwake': 'સ્ક્રીન હંમેશા ચાલુ રાખો',
      'keepAwakeDesc': 'કથા વાંચતી વખતે સ્ક્રીન ચાલુ રહેશે',
      'autoScroll': 'આપોઆપ સ્ક્રોલ (Auto-Scroll)',
      'autoScrollDesc': 'વાચક ખોલતાં જ શાંત ગતિએ સ્ક્રોલ શરૂ કરો',
      'autoSync': '૧૬ પવિત્ર પેક ઓટો-સિંક',
      'autoSyncDesc': 'નવી રચનાઓ આપોઆપ ઉપકરણમાં સાચવો',
      'poojaMode': 'પૂજા મોડ',
      'back': 'પાછા',
      'clear': 'સાફ કરો',
      'durationMin': 'મિનિટ',
      // Section headers
      'deitySectionHeader': 'પ્રધાન કુલ પરંપરા દર્શન',
      'deitySectionSubtitle': 'ઇષ્ટદેવ પસંદ કરી રચનાઓ મેળવો',
      'deityDarshanHeader': '🌺 દેવ દર્શન (Deity Darshan)',
      'categoriesSectionHeader': 'પ્રકાર અનુસાર સંગ્રહ (Categories)',
      'masterStotrasSectionHeader': 'લોકપ્રિય મહાસ્તોત્રો (Master Stotras)',
      'dualScriptBadge': 'બેવડી લિપિ (Dual-Script)',
      'libraryTitle': 'સંગ્રહ ખજાનો (Library)',
      'libraryTagline': 'શાશ્વત મંત્રો, સ્તોત્ર અને આરતી ભંડાર',
      'searchTitle': 'શોધો (Search)',
      'searchSubtitle': 'ગુજરાતી કે English ઉચ્ચારણ દ્વારા શોધો',
      'nityaNiyamTitle': 'દૈનિક નિત્ય નિયમ અને સાધના',
      'nityaNiyamSubtitle': 'આપના દૈનિક સવાર-સાંજ પાઠનો ક્રમ અને ઑફલાઇન સંગ્રહ',
      'morningRoutineSection': '🌅 સવારનો નિત્ય નિયમ (Morning Routine)',
      'eveningRoutineSection': '🪔 સંધ્યા નિત્ય નિયમ (Evening Routine)',
      'offlinePackStatus': '💾 ઑફલાઇન પેક સ્થિતિ',
      'allStored': '૧૦૦% સંગ્રહિત',
      'noWorks': 'કોઈ રચના મળી નથી.',
      'noStotra': 'કોઈ સ્તોત્ર ઉપલબ્ધ નથી.',
      'pathProgress': 'પાઠ પ્રગતિ:',
      'shlok': 'શ્લોક',
      'autoScrollBtn': 'ઓટો-સ્ક્રોલ',
      'pauseBtn': 'થોભો',
      'newDeity': 'નવું દેવ',
      'pathActive': 'પાઠ ચાલુ',
      'deityWorks': 'રચનાઓ',
      'viewDeity': 'દર્શન કરો →',
      'sacredQuote': '॥ મન પવિત્ર રાખવું એ જ સર્વોત્તમ પૂજા છે ॥',
      'sacredQuoteSub': 'જ્યાં ભક્તિ ત્યાં પરમાત્માનો વાસ',
      'sadhanaSections': 'વાચક સેટિંગ્સ',
      'noPoojaSelected': 'કોઈ રચના પસંદ કરેલ નથી.',
      'wakeLock': 'વેક-લૉક: ',
      'wakeLockOn': 'ચાલુ ●',
      'scriptSelect': 'ગુજરાતી',
      'scriptDual': 'બંને (Dual)',
      'scriptEnglish': 'English',
      'primaryLang': 'મૂળ',
      'langAvailable': 'ભાષાઓ ઉપલબ્ધ',
      'langDesc':
          'પસંદ કરેલ ભાષામાં સમગ્ર એપ અને સ્તોત્ર શીર્ષકો દર્શાવવામાં આવશે.',
      'scriptOriginal': 'મૂળ લિપિ (પરંપરાગત)',
      'routinePaath': 'પાઠ સેટ',
      'minuteShort': 'મિ.',
      'worksCount': 'પાઠ',
      'totalDeities': 'Deities',
      'apiActive': 'API કનેક્શન: સક્રિય (MongoDB Atlas Live Sync • 8 Locales)',
      'offlineMode': 'ઑફલાઇન મોડ: ૧૬ પેક સંગ્રહિત',
      'serverError': 'સર્વર જોડાણમાં ક્ષતિ આવી છે',
      'cacheError': 'ઑફલાઇન ડેટા ઉપલબ્ધ નથી',
      'notFoundError': 'વિગત મળી નથી',
      'workNotFound': 'રચના મળી નથી',
      'deityNotFound': 'ઇષ્ટદેવ મળ્યા નથી',
      'loadError': 'ક્ષતિ આવી છે',
      'retry': 'ફરીથી પ્રયાસ કરો',
      'unableToLoadWork': 'રચના લોડ થઈ શકી નથી',
      'familyShaiva': 'શૈવ કુલ',
      'familyVaishnava': 'વૈષ્ણવ કુલ',
      'familyShakta': 'શાક્ત / દેવી',
      'familyNavgrah': 'નવગ્રહ',
      'familyOther': 'અન્ય',
      'formStotra': 'સ્તોત્ર',
      'formAshtak': 'અષ્ટક',
      'formAarti': 'આરતી',
      'formChalisa': 'ચાલીસા',
      'formStuti': 'સ્તુતિ',
      'formKavach': 'કવચ',
      'formSahastranama': 'સહસ્રનામ',
      'formMantra': 'મંત્ર',
      'formBhajan': 'ભજન',
      'categoryAartiSub': 'સંધ્યા-મંગળા પાઠ',
      'categoryChalisaSub': '૪૦ ચોપાઈ પાઠ સંગ્રહ',
      'categoryAshtakSub': 'આઠ પવિત્ર શ્લોકાવલી',
      'categoryStotraSub': 'શાસ્ત્રોક્ત સ્તોત્ર ભંડાર',
      'privacyPolicyTitle': 'ગોપનીયતા નીતિ અને સુરક્ષા',
      'privacyPolicySub': 'ગૂગલ પ્લે સ્ટોર ડેટા સેફ્ટી પ્રમાણિત',
      'playCertifiedBadge': 'Play પ્રમાણિત',
      'devoteePrivacyPledge': 'ભક્ત ગોપનીયતા સંકલ્પ',
      'privacyPledgeDesc':
          'ANVAY ગૂગલ પ્લે સ્ટોરની કડક સુરક્ષા માર્ગદર્શિકા અનુસાર સંપૂર્ણ પ્રમાણિત છે. તમારી કોઈ અંગત પૂજા કે સાધના માહિતી ક્યારેય એકત્રિત કે વેચવામાં આવતી નથી.',
      'zeroAds': 'ઝીરો જાહેરાતો (Zero Ads)',
      'offlineCapable': '૧૦૦% ઑફલાઇન સક્ષમ',
      'noTracking': 'કોઈ ટ્રેકિંગ કૂકીઝ નહિ',
      'secureStorage': 'સ્થાનિક સ્ટોરેજ સુરક્ષિત',
      'dataSafetyHeader': 'ગૂગલ પ્લે ડેટા સેફ્ટી (Data Safety)',
      'noAccountRequired': 'કોઈ વ્યક્તિગત એકાઉન્ટ જરૂરી નથી',
      'noAccountDesc':
          'તમે કોઈપણ ઈમેલ કે ફોન નંબર વિના તમામ સ્તોત્રો, મંત્રો અને આરતીઓ વાંચી શકો છો.',
      'encryptedInTransit': 'ટ્રાન્ઝિટમાં એન્ક્રિપ્ટેડ (TLS 1.3 / HTTPS)',
      'encryptedDesc':
          'સર્વર સાથે થતી તમામ API વિનંતીઓ HTTPS / TLS સુરક્ષા કવચ દ્વારા સુરક્ષિત છે.',
      'dataDeletionRight': 'ડેટા ડિલીટ કરવાનો સંપૂર્ણ અધિકાર',
      'dataDeletionDesc':
          'તમારા સ્થાનિક નિત્ય નિયમ અને વાંચન પસંદગીઓ તમે ઇચ્છો ત્યારે સાફ કરી શકો છો.',
      'permissionsHeader': 'એન્ડ્રોઇડ પરમિશન નિયંત્રણ (Permissions)',
      'wakeLockPerm': 'સ્ક્રીન વેક-લૉક (WAKE_LOCK)',
      'wakeLockPermDesc':
          'પૂજા કે પાઠ વાંચન સમયે સ્ક્રીન બંધ ન થવા દેવા માટે વૈકલ્પિક રીતે વપરાય છે.',
      'negativePermissionCard':
          'સંપૂર્ણ સુરક્ષિત માળખું: આ એપ ક્યારેય તમારું લોકેશન, કેમેરા, માઇક્રોફોન કે કોન્ટેક્ટ્સ વાંચવાની મંજૂરી માંગતી નથી.',
      'legalHeader': 'કાનૂની દસ્તાવેજો અને સ્ત્રોતો',
      'canonicalAttribution': 'શાસ્ત્રોક્ત સ્ત્રોતો (Canonical Sources)',
      'canonicalAttributionDesc':
          'મહર્ષિ વેદવ્યાસ, આદિ શંકરાચાર્ય, ગોસ્વામી તુલસીદાસજી પ્રમાણિત પાઠ',
      'contactHeader': 'સંપર્ક અને ફરિયાદ નિવારણ (Grievance Redressal)',
      'contactOfficerDesc':
          'જો તમને ગોપનીયતા અથવા શાસ્ત્ર શુદ્ધતા વિશે કોઈ પ્રશ્ન હોય, તો અમારા Data Protection Officer નો સંપર્ક કરો:',
      'copyEmail': 'કોપી કરો',
      'copied': 'ઈમેલ કોપી થયો',
      'termsOfUse': 'વપરાશની શરતો (Terms of Use)',
      'termsOfUseSub': 'બિન-વ્યાવસાયિક ધાર્મિક સેવા લાયસન્સ',
      'openSourceSoftware': 'ઓપન સોર્સ સોફ્ટવેર (Open Source Software)',
      'openSourceSoftwareSub': 'Flutter, Noto Sans, MongoDB Atlas',
      'dataManagementHeader': 'ડેટા વ્યવસ્થાપન અને અધિકાર (User Control)',
      'dataManagementSub': 'GDPR & Digital Personal Data Protection (DPDP)',
      'exportDataBtn': 'ડેટા એક્સપોર્ટ કરો',
      'exportDataSub': 'નિત્ય નિયમ JSON બેકઅપ',
      'clearDataBtn': 'ડેટા સાફ કરો',
      'clearDataSub': 'તમામ સ્થાનિક સેટિંગ્સ રિસેટ',
      'confirmClearTitle': 'શું તમે સ્થાનિક ડેટા સાફ કરવા માંગો છો?',
      'confirmClearDesc':
          'આનાથી તમારા સાચવેલા વાંચન સેટિંગ્સ અને નિત્ય નિયમ રિસેટ થશે.',
      'cancel': 'રદ કરો',
      'confirm': 'સાફ કરો',
      'dataClearedSuccess': 'તમામ સ્થાનિક ડેટા સફળતાપૂર્વક સાફ થયો.',
      'dataExportSuccess': 'ડેટા બેકઅપ JSON સફળતાપૂર્વક તૈયાર થયો.',
      'notificationPerm': 'સંધ્યા અને પ્રાતઃ રીમાઇન્ડર',
      'notificationPermDesc': 'નિત્ય નિયમ સમય અને તિથિ સૂચના માટે જરૂરી છે.',
      'foregroundAudioPerm': 'બેકગ્રાઉન્ડ શ્રવણ સેવા',
      'foregroundAudioPermDesc':
          'સ્તોત્ર શ્રવણ ચાલુ રાખવા માટે જ્યારે એપ બેકગ્રાઉન્ડમાં હોય.',
      // Semantics Labels & Action Hints
      'semanticsTabHome': 'ગૃહ પૃષ્ઠ',
      'semanticsTabWorlds': 'કથા વિશ્વ',
      'semanticsTabDeities': 'સર્વ દેવ દર્શન',
      'semanticsTabLibrary': 'સંપૂર્ણ સંગ્રહ',
      'semanticsTabNiyam': 'દૈનિક નિત્ય નિયમ',
      'semanticsTabSearch': 'શોધ પૃષ્ઠ',
      'semanticsTabSaved': 'સાચવેલી કથાઓ',
      'semanticsTabSettings': 'સેટિંગ્સ',
      'readWorkHint': 'સંપૂર્ણ પાઠ વાંચવા માટે',
      'openReaderHint': 'સંપૂર્ણ વાંચન મોડ ખોલવા માટે',
      'pauseRecitation': 'પાઠ થોભો',
      'playRecitation': 'પાઠ શરૂ કરો',
      'clearOngoingLabel': 'પાઠ સમાપ્ત કરો',
      'clearOngoingHint': 'ચાલુ પાઠ દૂર કરવા માટે',
      'selectLanguageHint': 'ભાષા પસંદ કરવા માટે',
      'viewDeityWorksHint': 'રચનાઓ જોવા માટે',
      'semanticsAutoScrollPlay': 'ઓટો-સ્ક્રોલ શરૂ કરો',
      'semanticsAutoScrollPause': 'ઓટો-સ્ક્રોલ થોભો',
      'semanticsFontDecrease': 'અક્ષરનું કદ નાનું કરો',
      'semanticsFontIncrease': 'અક્ષરનું કદ મોટું કરો',
      'semanticsBack': 'પાછા જાઓ',
      'semanticsSelectScript': 'લિપિ પસંદ કરો',
      // KATHA Embedded Storytelling
      'kathaTitle': 'કથા',
      'kathaSubtitle': 'પવિત્ર ભારતીય કથા સાહિત્ય',
      'kathaBannerTitle': 'કથા મંચ — રામાયણ, મહાભારત અને જાતક કથાઓ',
      'kathaBannerSubtitle': 'પ્રમાણિત સ્રોતો સાથે શાશ્વત ઊર્ધ્વ વાચન ફીડ',
      'kathaBannerTag': 'પવિત્ર ગાથાઓ',
      'kathaExploreByUniverse': 'સંગ્રહ અનુસાર કથાઓ',
      'kathaExploreSubtitle': 'મહાકાવ્યો અને પુરાણોની પ્રમાણિત ગાથાઓ',
      'kathaContinueReading': 'ચાલુ વાચન',
      'kathaPercentCompleted': 'પૂર્ણ',
      'kathaKeepReading': 'વાંચન ચાલુ રાખો',
      'kathaReadNext': 'આગળ વાંચો',
      'kathaStoriesCount': 'કથાઓ',
      'kathaMajorStories': 'પ્રમુખ કથાઓ',
      'kathaComingSoon': 'ટૂંક સમયમાં',
      'kathaVerifiedSource': 'પ્રમાણિત સ્રોત',
      'kathaRetellingApproach': 'પરંપરા અને સંકલન નોંધ',
      'kathaBeginReading': 'વાંચન શરૂ કરો',
      'kathaFailedToLoad': 'કથા લોડ કરવામાં નિષ્ફળ',
      'kathaRetry': 'ફરી પ્રયાસ કરો',
      'kathaSourcesAndFidelity': 'સંદર્ભ અને પ્રમાણિકતા',
      'kathaBookmarks': 'મારા બુકમાર્ક્સ',
      'kathaBookmarksSubtitle': 'સાચવેલી કથાઓ અને પ્રસંગો',
      'kathaTabStories': 'કથાઓ',
      'kathaTabExcerpts': 'અંશ',
      'kathaNoBookmarksYet': 'હજી સુધી કોઈ કથા બુકમાર્ક કરેલ નથી.',
      'kathaNoExcerptsYet': 'હજી સુધી કોઈ અંશ બુકમાર્ક કરેલ નથી.',
      'kathaSearchTitle': 'કથા શોધો',
      'kathaSearchHint': 'કથાનું નામ, પાત્ર કે વિષય શોધો...',
      'kathaSemanticsStoryCard': 'કથા વાંચવા માટે ટેપ કરો',
      'kathaSemanticsUniverseCard': 'આ સંગ્રહની કથાઓ જોવા માટે ટેપ કરો',
      'kathaSemanticsBanner': 'કથા વિભાગ ખોલવા માટે ટેપ કરો',
      'kathaSemanticsUnavailable': 'હાલમાં અનુપલબ્ધ',
      // KATHA Reader Overhaul Keys
      'kathaReaderSwipeToContinue': 'આગળ વાંચવા ઉપર સ્વાઇપ કરો',
      'kathaReaderSwipeForNextStory': 'આગળની કથા માટે ઉપર સ્વાઇપ કરો',
      'kathaReaderNextUp': 'આગળની કથા',
      'kathaReaderReadNextStory': 'આગળની કથા વાંચો',
      'kathaReaderWisdomUnlocked': 'ગાથા પરિપૂર્ણ!',
      'kathaReaderCompleted': 'સંપૂર્ણ',
      'kathaReaderScenesRead': 'દ્રશ્યો વાંચ્યા',
      'kathaReaderReadAgain': 'ફરી વાંચો',
      'kathaReaderAllStories': 'સમગ્ર સંગ્રહ',
      'kathaReaderShareCard': 'સ્ટોરી કાર્ડ શેર કરો',
      'kathaReaderSharing': 'કથા શેર કરી રહ્યાં છીએ...',
      'kathaReaderShareReady': 'સ્ટોરી કાર્ડ શેર માટે તૈયાર છે!',
      'kathaReaderSaveScene': 'સાચવો',
      'kathaReaderBookmarkScene': 'બુકમાર્ક કરો',
      'kathaReaderRemoveBookmark': 'બુકમાર્ક હટાવો',
      'kathaReaderShare': 'શેર',
      'kathaReaderAdjustFont': 'ફોન્ટ કદ બદલો',
      'kathaReaderReport': 'ભૂલ',
      'kathaReaderReportIssue': 'ભૂલ જણાવો',
      'kathaReaderClose': 'વાચક બંધ કરો',
      'kathaReaderCloseCompletion': 'બંધ કરો',
    },
    'hi': {
      'appName': 'अन्वय',
      'appNameSub': 'ANVAY',
      'appTagline': 'सचित्र भारतीय कथा विश्व',
      'tabHome': 'गृह',
      'tabWorlds': 'कथा विश्व',
      'tabDeities': 'देव दर्शन',
      'tabLibrary': 'संग्रह',
      'tabNiyam': 'नित्य नियम',
      'tabSearch': 'खोजें',
      'tabSaved': 'सहेजे गए',
      'tabSettings': 'सेटिंग्स',
      'startChanting': 'पाठ आरंभ करें',
      'recite': 'पढ़ें',
      'offlineReady': '७५+ कथाएं ऑफ़लाइन',
      'viewAll': 'सभी देखें',
      'categories': 'प्रकार अनुसार संग्रह',
      'allWorks': 'संपूर्ण ग्रंथालय',
      'masterStotras': 'लोकप्रिय महास्तोत्र',
      'dualScript': 'द्वि-लिपि',
      'morningRoutine': 'प्रातः नित्य नियम',
      'eveningRoutine': 'संध्या नित्य नियम',
      'offlineStatus': 'ऑफ़लाइन पैक स्थिति',
      'searchHint': 'लिखें: शिव तांडव, Shiv, Hanuman, अष्टक...',
      'noResults': 'कोई परिणाम नहीं मिला।',
      'languageSettings': 'भाषा एवं पठन प्राथमिकताएं',
      'interfaceLanguage': 'ऐप इंटरफ़ेस भाषा (7 Indian + English)',
      'scriptDisplay': 'पूजा वाचक लिपि प्रदर्शन',
      'keepAwake': 'स्क्रीन सदैव चालू रखें',
      'keepAwakeDesc': 'कथा पढ़ते समय स्क्रीन चालू रहेगी',
      'autoScroll': 'स्वचालित स्क्रॉल (Auto-Scroll)',
      'autoScrollDesc': 'पाठ खोलते ही शांत गति से स्क्रॉल करें',
      'autoSync': '१६ पावन पैक ऑटो-सिंक',
      'autoSyncDesc': 'नई रचनाएं स्वचालित रूप से सहेजें',
      'poojaMode': 'पूजा मोड',
      'back': 'पीछे',
      'clear': 'साफ़ करें',
      'durationMin': 'मिनट',
      'deitySectionHeader': 'प्रमुख कुल परंपरा दर्शन',
      'deitySectionSubtitle': 'इष्टदेव चुनकर रचनाएं पाएं',
      'deityDarshanHeader': '🌺 देव दर्शन (Deity Darshan)',
      'categoriesSectionHeader': 'प्रकार अनुसार संग्रह (Categories)',
      'masterStotrasSectionHeader': 'लोकप्रिय महास्तोत्र (Master Stotras)',
      'dualScriptBadge': 'द्वि-लिपि (Dual-Script)',
      'libraryTitle': 'संग्रह खजाना (Library)',
      'libraryTagline': 'शाश्वत मंत्र, स्तोत्र एवं आरती भंडार',
      'searchTitle': 'खोजें (Search)',
      'searchSubtitle': 'गुजराती या English उच्चारण से खोजें',
      'nityaNiyamTitle': 'दैनिक नित्य नियम एवं साधना',
      'nityaNiyamSubtitle': 'आपका दैनिक सुबह-शाम पाठ क्रम एवं ऑफलाइन संग्रह',
      'morningRoutineSection': '🌅 प्रातः नित्य नियम (Morning Routine)',
      'eveningRoutineSection': '🪔 संध्या नित्य नियम (Evening Routine)',
      'offlinePackStatus': '💾 ऑफ़लाइन पैक स्थिति',
      'allStored': '१००% सहेजा',
      'noWorks': 'कोई रचना नहीं मिली।',
      'noStotra': 'कोई स्तोत्र उपलब्ध नहीं।',
      'pathProgress': 'पाठ प्रगति:',
      'shlok': 'श्लोक',
      'autoScrollBtn': 'ऑटो-स्क्रॉल',
      'pauseBtn': 'रोकें',
      'newDeity': 'नया देव',
      'pathActive': 'पाठ जारी',
      'deityWorks': 'रचनाएं',
      'viewDeity': 'दर्शन करें →',
      'sacredQuote': '॥ मन पवित्र रखना ही सर्वोत्तम पूजा है ॥',
      'sacredQuoteSub': 'जहाँ भक्ति वहाँ परमात्मा का वास',
      'sadhanaSections': 'पठन सेटिंग्स',
      'noPoojaSelected': 'कोई रचना नहीं चुनी।',
      'wakeLock': 'वेक-लॉक: ',
      'wakeLockOn': 'चालू ●',
      'scriptSelect': 'गुजराती',
      'scriptDual': 'दोनों (Dual)',
      'scriptEnglish': 'English',
      'primaryLang': 'मूल',
      'langAvailable': 'भाषाएं उपलब्ध',
      'langDesc': 'चुनी गई भाषा में पूरी ऐप और स्तोत्र शीर्षक दिखाए जाएंगे।',
      'scriptOriginal': 'मूल लिपि (पारंपरिक)',
      'routinePaath': 'पाठ सेट',
      'minuteShort': 'मि.',
      'worksCount': 'पाठ',
      'totalDeities': 'Deities',
      'apiActive': 'API कनेक्शन: सक्रिय (MongoDB Atlas Live Sync • 8 Locales)',
      'offlineMode': 'ऑफ़लाइन मोड: १६ पैक सहेजे',
      'serverError': 'सर्वर कनेक्शन त्रुटि',
      'cacheError': 'ऑफ़लाइन डेटा उपलब्ध नहीं है',
      'notFoundError': 'वांछित जानकारी नहीं मिली',
      'workNotFound': 'रचना नहीं मिली',
      'deityNotFound': 'इष्टदेव नहीं मिले',
      'loadError': 'कुछ त्रुटि हुई है',
      'retry': 'पुनः प्रयास करें',
      'unableToLoadWork': 'रचना लोड नहीं हो सकी',
      'familyShaiva': 'शैव कुल',
      'familyVaishnava': 'वैष्णव कुल',
      'familyShakta': 'शाक्त / देवी',
      'familyNavgrah': 'नवग्रह',
      'familyOther': 'अन्य',
      'formStotra': 'स्तोत्र',
      'formAshtak': 'अष्टक',
      'formAarti': 'आरती',
      'formChalisa': 'चालीसा',
      'formStuti': 'स्तुति',
      'formKavach': 'कवच',
      'formSahastranama': 'सहस्रनाम',
      'formMantra': 'मंत्र',
      'formBhajan': 'भजन',
      'categoryAartiSub': 'संध्या एवं प्रातः कालीन प्रार्थना',
      'categoryChalisaSub': '४० चौपाई पाठ संग्रह',
      'categoryAshtakSub': 'आठ पावन श्लोकावली',
      'categoryStotraSub': 'शास्त्रोक्त महास्तोत्र भंडार',
      'privacyPolicyTitle': 'गोपनीयता नीति एवं सुरक्षा',
      'privacyPolicySub': 'गूगल प्ले स्टोर डेटा सुरक्षा प्रमाणित',
      'playCertifiedBadge': 'Play प्रमाणित',
      'devoteePrivacyPledge': 'भक्त गोपनीयता संकल्प',
      'privacyPledgeDesc':
          'ANVAY गूगल प्ले स्टोर के सख्त सुरक्षा नियमों के अनुसार पूर्णतः प्रमाणित है। आपकी कोई भी निजी पूजा या साधना जानकारी कभी एकत्र या बेची नहीं जाती।',
      'zeroAds': 'शून्य विज्ञापन (Zero Ads)',
      'offlineCapable': '१००% ऑफ़लाइन सक्षम',
      'noTracking': 'कोई ट्रैकिंग कुकीज़ नहीं',
      'secureStorage': 'स्थानीय स्टोरेज सुरक्षित',
      'dataSafetyHeader': 'गूगल प्ले डेटा सुरक्षा (Data Safety)',
      'noAccountRequired': 'किसी खाते की आवश्यकता नहीं',
      'noAccountDesc':
          'आप बिना किसी ईमेल या फ़ोन नंबर के सभी स्तोत्र, मंत्र और आरतियाँ पढ़ सकते हैं।',
      'encryptedInTransit': 'पारगमन में एन्क्रिप्टेड (TLS 1.3 / HTTPS)',
      'encryptedDesc':
          'सर्वर के साथ होने वाले सभी API अनुरोध HTTPS / TLS सुरक्षा द्वारा सुरक्षित हैं।',
      'dataDeletionRight': 'डेटा हटाने का पूर्ण अधिकार',
      'dataDeletionDesc':
          'आपकी स्थानीय प्राथमिकताएं एवं नित्य नियम आप कभी भी साफ़ कर सकते हैं।',
      'permissionsHeader': 'एंड्रॉइड अनुमतियाँ (Permissions)',
      'wakeLockPerm': 'स्क्रीन वेक-लॉक (WAKE_LOCK)',
      'wakeLockPermDesc':
          'पूजा या पाठ के समय स्क्रीन बंद न होने देने के लिए प्रयुक्त होता है।',
      'negativePermissionCard':
          'पूर्णतः सुरक्षित ढाँचा: यह ऐप कभी भी आपका लोकेशन, कैमरा, माइक्रोफोन या कॉन्टैक्ट्स की अनुमति नहीं मांगता।',
      'legalHeader': 'कानूनी दस्तावेज एवं स्रोत',
      'canonicalAttribution': 'शास्त्रोक्त स्रोत (Canonical Sources)',
      'canonicalAttributionDesc':
          'महर्षि वेदव्यास, आदि शंकराचार्य, गोस्वामी तुलसीदासजी प्रमाणित पाठ',
      'contactHeader': 'संपर्क एवं शिकायत निवारण (Grievance Redressal)',
      'contactOfficerDesc':
          'यदि आपको गोपनीयता या शास्त्र शुद्धता के विषय में कोई प्रश्न हो, तो हमारे Data Protection Officer से संपर्क करें:',
      'copyEmail': 'कॉपी करें',
      'copied': 'ईमेल कॉपी किया गया',
      'termsOfUse': 'उपयोग की शर्तें (Terms of Use)',
      'termsOfUseSub': 'गैर-व्यावसायिक धार्मिक सेवा लाइसेंस',
      'openSourceSoftware': 'ओपन सोर्स सॉफ्टवेयर (Open Source Software)',
      'openSourceSoftwareSub': 'Flutter, Noto Sans, MongoDB Atlas',
      'dataManagementHeader':
          'डेटा प्रबंधन और उपयोगकर्ता अधिकार (User Control)',
      'dataManagementSub': 'GDPR & Digital Personal Data Protection (DPDP)',
      'exportDataBtn': 'डेटा निर्यात करें',
      'exportDataSub': 'नित्य नियम JSON बैकअप',
      'clearDataBtn': 'डेटा साफ़ करें',
      'clearDataSub': 'सभी स्थानीय सेटिंग्स रीसेट करें',
      'confirmClearTitle': 'क्या आप स्थानीय डेटा साफ़ करना चाहते हैं?',
      'confirmClearDesc':
          'इससे आपकी सहेजी गई पठन सेटिंग्स और नित्य नियम रीसेट हो जाएंगे।',
      'cancel': 'रद्द करें',
      'confirm': 'साफ़ करें',
      'dataClearedSuccess': 'सभी स्थानीय डेटा सफलतापूर्वक साफ़ कर दिया गया।',
      'dataExportSuccess': 'डेटा बैकअप JSON सफलतापूर्वक तैयार किया गया।',
      'notificationPerm': 'संध्या एवं प्रातः स्मरण (Notifications)',
      'notificationPermDesc':
          'नित्य नियम समय और पावन तिथि सूचना के लिए आवश्यक।',
      'foregroundAudioPerm': 'पृष्ठभूमि श्रवण सेवा (Foreground Audio)',
      'foregroundAudioPermDesc':
          'ऐप बंद होने पर भी स्तोत्र ऑडियो निरंतर सुनने के लिए।',
      // Semantics Labels & Action Hints
      'semanticsTabHome': 'गृह पृष्ठ',
      'semanticsTabWorlds': 'कथा विश्व',
      'semanticsTabDeities': 'सर्व देव दर्शन',
      'semanticsTabLibrary': 'सम्पूर्ण संग्रह',
      'semanticsTabNiyam': 'दैनिक नित्य नियम',
      'semanticsTabSearch': 'खोज पृष्ठ',
      'semanticsTabSaved': 'सहेजी गई कथाएं',
      'semanticsTabSettings': 'सेटिंग्स',
      'readWorkHint': 'सम्पूर्ण पाठ पढ़ने के लिए',
      'openReaderHint': 'पूर्ण पठन मोड खोलने के लिए',
      'pauseRecitation': 'पाठ रोकें',
      'playRecitation': 'पाठ शुरू करें',
      'clearOngoingLabel': 'पाठ समाप्त करें',
      'clearOngoingHint': 'जारी पाठ हटाने के लिए',
      'selectLanguageHint': 'भाषा चुनने के लिए',
      'viewDeityWorksHint': 'रचनाएं देखने के लिए',
      'semanticsAutoScrollPlay': 'ऑटो-स्क्रॉल शुरू करें',
      'semanticsAutoScrollPause': 'ऑटो-स्क्रॉल रोकें',
      'semanticsFontDecrease': 'अक्षर आकार घटाएं',
      'semanticsFontIncrease': 'अक्षर आकार बढ़ाएं',
      'semanticsBack': 'वापस जाएं',
      'semanticsSelectScript': 'लिपि चुनें',
      // KATHA Embedded Storytelling
      'kathaTitle': 'कथा',
      'kathaSubtitle': 'पवित्र भारतीय कथा साहित्य',
      'kathaBannerTitle': 'कथा मंच — रामायण, महाभारत एवं जातक कथाएँ',
      'kathaBannerSubtitle': 'प्रामाणिक संदर्भों के साथ पावन ऊर्ध्व वाचन',
      'kathaBannerTag': 'पावन गाथाएँ',
      'kathaExploreByUniverse': 'गाथा संग्रह (Universe)',
      'kathaExploreSubtitle': 'महाकाव्यों और पुराणों की प्रामाणिक गाथाएँ',
      'kathaContinueReading': 'जारी रखें',
      'kathaPercentCompleted': 'पूर्ण',
      'kathaKeepReading': 'वाचन जारी रखें',
      'kathaReadNext': 'आगे पढ़ें',
      'kathaStoriesCount': 'कथाएँ',
      'kathaMajorStories': 'प्रमुख कथाएँ',
      'kathaComingSoon': 'शीघ्र उपलब्ध',
      'kathaVerifiedSource': 'प्रमाणित स्रोत',
      'kathaRetellingApproach': 'परंपरा एवं संकलन संदर्भ',
      'kathaBeginReading': 'वाचन आरंभ करें',
      'kathaFailedToLoad': 'कथा लोड करने में विफल',
      'kathaRetry': 'पुनः प्रयास करें',
      'kathaSourcesAndFidelity': 'संदर्भ एवं प्रामाणिकता',
      'kathaBookmarks': 'सहेजी गई कथाएँ (Bookmarks)',
      'kathaBookmarksSubtitle': 'सहेजी गई कथाएँ और प्रसंग',
      'kathaTabStories': 'कथाएँ',
      'kathaTabExcerpts': 'प्रसंग',
      'kathaNoBookmarksYet': 'अभी तक कोई कथा सहेजी नहीं गई है।',
      'kathaNoExcerptsYet': 'अभी तक कोई प्रसंग सहेजा नहीं गया है।',
      'kathaSearchTitle': 'कथा खोजें',
      'kathaSearchHint': 'कथा का नाम, पात्र या विषय खोजें...',
      'kathaSemanticsStoryCard': 'कथा पढ़ने के लिए टैप करें',
      'kathaSemanticsUniverseCard': 'इस संग्रह की कथाएँ देखने के लिए टैप करें',
      'kathaSemanticsBanner': 'कथा अनुभाग खोलने के लिए टैप करें',
      'kathaSemanticsUnavailable': 'वर्तमान में अनुपलब्ध',
      // KATHA Reader Overhaul Keys
      'kathaReaderSwipeToContinue': 'आगे पढ़ने के लिए ऊपर स्वाइप करें',
      'kathaReaderSwipeForNextStory': 'अगली कथा के लिए ऊपर स्वाइप करें',
      'kathaReaderNextUp': 'अगली कथा',
      'kathaReaderReadNextStory': 'अगली कथा पढ़ें',
      'kathaReaderWisdomUnlocked': 'गाथा संपूर्ण!',
      'kathaReaderCompleted': 'संपूर्ण',
      'kathaReaderScenesRead': 'दृश्य पढ़े',
      'kathaReaderReadAgain': 'फिर पढ़ें',
      'kathaReaderAllStories': 'सभी कथाएं',
      'kathaReaderShareCard': 'स्टोरी कार्ड शेयर करें',
      'kathaReaderSharing': 'कथा शेयर की जा रही है...',
      'kathaReaderShareReady': 'स्टोरी कार्ड शेयर के लिए तैयार है!',
      'kathaReaderSaveScene': 'सहेजें',
      'kathaReaderBookmarkScene': 'बुकमार्क करें',
      'kathaReaderRemoveBookmark': 'बुकमार्क हटाएं',
      'kathaReaderShare': 'शेयर',
      'kathaReaderAdjustFont': 'फ़ॉन्ट आकार बदलें',
      'kathaReaderReport': 'रिपोर्ट',
      'kathaReaderReportIssue': 'समस्या रिपोर्ट करें',
      'kathaReaderClose': 'रीडर बंद करें',
      'kathaReaderCloseCompletion': 'बंद करें',
    },
    'sa': {
      'appName': 'अन्वय',
      'appNameSub': 'ANVAY',
      'appTagline': 'शाश्वत मन्त्राः स्तोत्राणि च आरती संग्रहः',
      'tabHome': 'गृहम्',
      'tabDeities': 'देव दर्शनम्',
      'tabLibrary': 'संग्रहः',
      'tabNiyam': 'नित्य नियमः',
      'tabSearch': 'अन्वेषणम्',
      'tabSettings': 'विन्यासाः',
      'startChanting': 'पाठं प्रारभताम्',
      'recite': 'पठतु',
      'offlineReady': '४५ रचनाः ऑफ़लाइन',
      'viewAll': 'सर्वं पश्यन्तु',
      'categories': 'प्रकारानुसार संग्रहः',
      'allWorks': 'सम्पूर्ण ग्रन्थालयः',
      'masterStotras': 'लोकप्रियाः महास्तोत्राणि',
      'dualScript': 'द्वि-लिपिः',
      'morningRoutine': 'प्रातः नित्य नियमः',
      'eveningRoutine': 'सायं नित्य नियमः',
      'offlineStatus': 'ऑफ़लाइन स्थितिः',
      'searchHint': 'लिखतु: शिव ताण्डव, Shiv, Hanuman, अष्टकम्...',
      'noResults': 'किमपि न प्राप्तम्।',
      'languageSettings': 'भाषा पठन प्राथम्यानुगुणं',
      'interfaceLanguage': 'अनुप्रयोग भाषा (7 Indian + English)',
      'scriptDisplay': 'पूजा वाचक लिपि प्रदर्शनम्',
      'keepAwake': 'पटलं सदैव प्रदीप्तं स्थापयतु',
      'keepAwakeDesc': 'पाठ काले पटलं न पिदधीत',
      'autoScroll': 'स्वचालित स्क्रॉल (Auto-Scroll)',
      'autoScrollDesc': 'पाठारम्भे मन्दगत्या स्क्रॉल करोतु',
      'autoSync': '१६ पावन सञ्चयाः ऑटो-सिङ्क्',
      'autoSyncDesc': 'नवीन रचनाः स्वयमेव सञ्चिनोतु',
      'poojaMode': 'पूजा विधिः',
      'back': 'प्रतिगच्छतु',
      'clear': 'शोधयतु',
      'durationMin': 'निमेषाः',
      'deitySectionHeader': 'प्रमुख कुल परम्परा दर्शनम्',
      'deitySectionSubtitle': 'इष्टदेवं चित्वा रचनाः प्राप्नुयात्',
      'deityDarshanHeader': '🌺 देव दर्शनम् (Deity Darshan)',
      'categoriesSectionHeader': 'प्रकारानुसार संग्रहः (Categories)',
      'masterStotrasSectionHeader': 'लोकप्रियाः महास्तोत्राणि (Master Stotras)',
      'dualScriptBadge': 'द्वि-लिपिः (Dual-Script)',
      'libraryTitle': 'संग्रह खजाना (Library)',
      'libraryTagline': 'शाश्वत मन्त्राः स्तोत्राणि च आरती संग्रहः',
      'searchTitle': 'अन्वेषणम् (Search)',
      'searchSubtitle': 'गुजराती वा English उच्चारणेन अन्वेषयतु',
      'nityaNiyamTitle': 'दैनिक नित्य नियमः साधना च',
      'nityaNiyamSubtitle': 'प्रातः सायं पाठक्रमः ऑफ्लाइन संग्रहश्च',
      'morningRoutineSection': '🌅 प्रातः नित्य नियमः (Morning Routine)',
      'eveningRoutineSection': '🪔 सायं नित्य नियमः (Evening Routine)',
      'offlinePackStatus': '💾 ऑफ़लाइन स्थितिः',
      'allStored': '१००% सञ्चितम्',
      'noWorks': 'काऽपि रचना न प्राप्ता।',
      'noStotra': 'किमपि स्तोत्रं नोपलब्धम्।',
      'pathProgress': 'पाठ प्रगतिः:',
      'shlok': 'श्लोकः',
      'autoScrollBtn': 'ऑटो-स्क्रॉल',
      'pauseBtn': 'विरमतु',
      'newDeity': 'नवीन देवः',
      'pathActive': 'पाठः प्रचलति',
      'deityWorks': 'रचनाः',
      'viewDeity': 'दर्शनं कुरुतु →',
      'sacredQuote': '॥ मनः पवित्रं रक्षणमेव सर्वोत्तमा पूजा ॥',
      'sacredQuoteSub': 'यत्र भक्तिः तत्र परमात्मा वसति',
      'sadhanaSections': 'साधना वाचक विन्यासाः',
      'noPoojaSelected': 'काऽपि रचना न चिता।',
      'wakeLock': 'वेक-लॉक: ',
      'wakeLockOn': 'प्रचलति ●',
      'scriptSelect': 'गुजराती',
      'scriptDual': 'उभे (Dual)',
      'scriptEnglish': 'English',
      'primaryLang': 'मूलम्',
      'langAvailable': 'भाषाः उपलब्धाः',
      'langDesc': 'चितायां भाषायाम् समग्रः अनुप्रयोगः दर्श्यते।',
      'scriptOriginal': 'मूल लिपिः (पारम्परिकी)',
      'routinePaath': 'पाठ समूहः',
      'minuteShort': 'नि.',
      'worksCount': 'पाठः',
      'totalDeities': 'Deities',
      'apiActive':
          'API सम्पर्कः: सक्रियः (MongoDB Atlas Live Sync • 8 Locales)',
      'offlineMode': 'ऑफ़लाइन विधिः: १६ सञ्चयाः',
      'serverError': 'सर्वर संयोजन दोषः',
      'cacheError': 'ऑफलाइन दत्तांशः अनुपलब्धः',
      'notFoundError': 'विवरणं न प्राप्तम्',
      'workNotFound': 'रचना न प्राप्ता',
      'deityNotFound': 'इष्टदेवः न प्राप्तः',
      'loadError': 'काचित् त्रुटिः संजाता',
      'retry': 'पुनः प्रयतताम्',
      'unableToLoadWork': 'रचना उद्घाटयितुं न शक्यते',
      'familyShaiva': 'शैवकुलम्',
      'familyVaishnava': 'वैष्णवकुलम्',
      'familyShakta': 'शाक्त / देवी',
      'familyNavgrah': 'नवग्रहाः',
      'familyOther': 'अन्य',
      'formStotra': 'स्तोत्रम्',
      'formAshtak': 'अष्टकम्',
      'formAarti': 'नीराजनम्',
      'formChalisa': 'चालीसा',
      'formStuti': 'स्तुतिः',
      'formKavach': 'कवचम्',
      'formSahastranama': 'सहस्रनाम',
      'formMantra': 'मन्त्रः',
      'formBhajan': 'भजनम्',
      'categoryAartiSub': 'सायं-प्रातः प्रार्थनाः',
      'categoryChalisaSub': 'चत्वारिंशत् चौपाई संग्रहः',
      'categoryAshtakSub': 'अष्ट पावन श्लोकावली',
      'categoryStotraSub': 'शास्त्रोक्त स्तोत्र निधिः',
      'privacyPolicyTitle': 'गोपनीयता नीतिः सुरक्षा च',
      'privacyPolicySub': 'गूगल प्ले डेटा सुरक्षा प्रमाणीकृतम्',
      'playCertifiedBadge': 'Play प्रमाणीकृतम्',
      'devoteePrivacyPledge': 'भक्त गोपनीयता संकल्पः',
      'privacyPledgeDesc':
          'ANVAY गूगल प्ले सुरक्षा नियमानुसारेण पूर्णतः प्रमाणीकृतम्। भवतः कोऽपि व्यक्तिगतः पूजा विवरणं नैव संगृह्यते वा विक्रीयते।',
      'zeroAds': 'विज्ञापनाविरहितम् (Zero Ads)',
      'offlineCapable': 'शतप्रतिशतं ऑफ़लाइन सक्षमम्',
      'noTracking': 'ट्रैकिंग रहितम्',
      'secureStorage': 'स्थानिक संग्रहः सुरक्षितः',
      'dataSafetyHeader': 'गूगल प्ले डेटा सुरक्षा (Data Safety)',
      'noAccountRequired': 'खाता नावश्यकम्',
      'noAccountDesc':
          'भवान् किमपि ईमेलं दूरभाषसंख्यां विना सर्वाणि स्तोत्राणि मन्त्राणि च पठितुं शक्नोति।',
      'encryptedInTransit': 'सुरक्षित संप्रेषणम् (TLS 1.3 / HTTPS)',
      'encryptedDesc':
          'सर्वर-सम्बन्धिताः सर्वे अनुरोधाः HTTPS / TLS सुरक्षिताः सन्ति।',
      'dataDeletionRight': 'डेटा विलोपनाधिकारः',
      'dataDeletionDesc':
          'भवतः नित्यनियमाः पठनविकल्पाः च यथेच्छं निष्कासयितुं शक्यन्ते।',
      'permissionsHeader': 'Android अनुमति नियन्त्रणम्',
      'wakeLockPerm': 'पटल प्रदीपनम् (WAKE_LOCK)',
      'wakeLockPermDesc': 'पूजाकाले पटलपिधाननिवारणाय प्रयुज्यते।',
      'negativePermissionCard':
          'सर्वथा सुरक्षितम्: एषः अनुप्रयोगः भवतः स्थानं, छायाचित्रकं, सम्पर्कसूचीं वा नैव याचते।',
      'legalHeader': 'विधि दस्तावेजाः स्रोतांसि च',
      'canonicalAttribution': 'शास्त्रोक्त स्रोतांसि (Canonical Sources)',
      'canonicalAttributionDesc':
          'महर्षि वेदव्यास, आदि शङ्कराचार्य, गोस्वामी तुलसीदास प्रमाणीकृतः पाठः',
      'contactHeader': 'सम्पर्कः तक्रार निवारणं च',
      'contactOfficerDesc':
          'गोपनीयताविषये शङ्का अस्ति चेत् Data Protection Officer इत्यस्मै सम्पर्कं कुर्वन्तु:',
      'copyEmail': 'प्रतिलिपिं कुरु',
      'copied': 'ईमेल प्रतिलिपि कृता',
      'termsOfUse': 'उपयोगनियमाः (Terms of Use)',
      'termsOfUseSub': 'अव्यावसायिक-धार्मिकसेवा-अनुज्ञापत्रम्',
      'openSourceSoftware': 'सुलभस्रोत-तन्त्रांशः (Open Source Software)',
      'openSourceSoftwareSub': 'Flutter, Noto Sans, MongoDB Atlas',
      'dataManagementHeader': 'दत्तांशप्रबन्धनम् अधिकारश्च (User Control)',
      'dataManagementSub': 'GDPR & Digital Personal Data Protection (DPDP)',
      'exportDataBtn': 'दत्तांशं निर्हरतु',
      'exportDataSub': 'नित्यनियम JSON प्रतिरक्षणम्',
      'clearDataBtn': 'दत्तांशं मार्जयतु',
      'clearDataSub': 'सर्वाः स्थानीयसंस्थापनाः पुनः स्थापयतु',
      'confirmClearTitle': 'किं भवान् स्थानीयदत्तांशं मार्जयितुम् इच्छति?',
      'confirmClearDesc':
          'अनेन भवतः रक्षितपठनसंस्थापनानि नित्यनियमाश्च पुनः स्थापिताः भविष्यन्ति।',
      'cancel': 'त्यजतु',
      'confirm': 'मार्जयतु',
      'dataClearedSuccess': 'सर्वः स्थानीयदत्तांशः सफलतापूर्वकं मार्जितः।',
      'dataExportSuccess': 'दत्तांशप्रतिरक्षणं JSON सफलतापूर्वकं निर्मितम्।',
      'notificationPerm': 'सन्ध्या-प्रातः-स्मरणम् (Notifications)',
      'notificationPermDesc': 'नित्यनियमसमयस्य पावनतिथिसूचनायै आवश्यकम्।',
      'foregroundAudioPerm': 'पृष्ठभूमि-श्रावणसेवा (Foreground Audio)',
      'foregroundAudioPermDesc':
          'यदा याचना पृष्ठभूमौ भवति तदापि स्तोत्रश्रवणं निरन्तरं कर्तुम्।',
      // Semantics Labels & Action Hints
      'semanticsTabHome': 'गृहपृष्ठम्',
      'semanticsTabDeities': 'सर्वदेवदर्शनम्',
      'semanticsTabLibrary': 'सम्पूर्णसङ्ग्रहः',
      'semanticsTabNiyam': 'दैनिकनित्यनियमः',
      'semanticsTabSearch': 'अन्वेषणपृष्ठम्',
      'semanticsTabSettings': 'संस्थापनानि',
      'readWorkHint': 'सम्पूर्णपाठं पठितुम्',
      'openReaderHint': 'पूर्णपठनमोडम् उद्घाटयितुम्',
      'pauseRecitation': 'पाठं स्थगयतु',
      'playRecitation': 'पाठं प्रारभताम्',
      'clearOngoingLabel': 'पाठं समापयतु',
      'clearOngoingHint': 'प्रचलितं पाठम् अपनयितुम्',
      'selectLanguageHint': 'भाषां चेतुम्',
      'viewDeityWorksHint': 'रचनाः द्रष्टुम्',
      'semanticsAutoScrollPlay': 'स्वयंचलितपठनं प्रारभताम्',
      'semanticsAutoScrollPause': 'स्वयंचलितपठनं स्थगयतु',
      'semanticsFontDecrease': 'अक्षराकारं ह्रासयतु',
      'semanticsFontIncrease': 'अक्षराकारं वर्धयतु',
      'semanticsBack': 'प्रतिनिवर्तताम्',
      'semanticsSelectScript': 'लिपिं चिनोतु',
    },
    'mr': {
      'appName': 'अन्वय',
      'appNameSub': 'ANVAY',
      'appTagline': 'शाश्वत मंत्र, स्तोत्रे आणि आरती संग्रह',
      'tabHome': 'मुख्य',
      'tabDeities': 'देव दर्शन',
      'tabLibrary': 'संग्रह',
      'tabNiyam': 'नित्य नियम',
      'tabSearch': 'शोधा',
      'tabSettings': 'सेटिंग्ज',
      'startChanting': 'पठण सुरू करा',
      'recite': 'वाचा',
      'offlineReady': '४५ रचना ऑफलाइन',
      'viewAll': 'सर्व पहा',
      'categories': 'प्रकारानुसार संग्रह',
      'allWorks': 'संपूर्ण ग्रंथालय',
      'masterStotras': 'लोकप्रिय महास्तोत्रे',
      'dualScript': 'द्वि-लिपी',
      'morningRoutine': 'सकाळचा नित्य नियम',
      'eveningRoutine': 'संध्याकाळचा नित्य नियम',
      'offlineStatus': 'ऑफलाइन पॅक स्थिती',
      'searchHint': 'टाईप करा: शिव तांडव, Shiv, Hanuman, अष्टक...',
      'noResults': 'काहीही आढळले नाही.',
      'languageSettings': 'भाषा आणि वाचन प्राधान्ये',
      'interfaceLanguage': 'अ‍ॅप इंटरफेस भाषा (7 Indian + English)',
      'scriptDisplay': 'पूजा वाचक लिपी प्रदर्शन',
      'keepAwake': 'स्क्रीन नेहमी चालू ठेवा',
      'keepAwakeDesc': 'पूजा पठणादरम्यान स्क्रीन बंद होऊ नये',
      'autoScroll': 'स्वयंचलित स्क्रोल (Auto-Scroll)',
      'autoScrollDesc': 'वाचन सुरू करताच संथ गतीने स्क्रोल करा',
      'autoSync': '१६ पावन पॅक ऑटो-सिंक',
      'autoSyncDesc': 'नवीन रचना आपोआप डिव्हाइसवर जतन करा',
      'poojaMode': 'पूजा मोड',
      'back': 'मागे',
      'clear': 'साफ करा',
      'durationMin': 'मिनिटे',
      'deitySectionHeader': 'प्रमुख कुल परंपरा दर्शन',
      'deitySectionSubtitle': 'इष्टदेव निवडून रचना मिळवा',
      'deityDarshanHeader': '🌺 देव दर्शन (Deity Darshan)',
      'categoriesSectionHeader': 'प्रकारानुसार संग्रह (Categories)',
      'masterStotrasSectionHeader': 'लोकप्रिय महास्तोत्रे (Master Stotras)',
      'dualScriptBadge': 'द्वि-लिपी (Dual-Script)',
      'libraryTitle': 'संग्रह खजिना (Library)',
      'libraryTagline': 'शाश्वत मंत्र, स्तोत्रे आणि आरती संग्रह',
      'searchTitle': 'शोधा (Search)',
      'searchSubtitle': 'गुजराती किंवा English उच्चाराने शोधा',
      'nityaNiyamTitle': 'दैनिक नित्य नियम आणि साधना',
      'nityaNiyamSubtitle':
          'आपला दैनिक सकाळ-संध्याकाळ पाठाचा क्रम आणि ऑफलाइन संग्रह',
      'morningRoutineSection': '🌅 सकाळचा नित्य नियम (Morning Routine)',
      'eveningRoutineSection': '🪔 संध्याकाळचा नित्य नियम (Evening Routine)',
      'offlinePackStatus': '💾 ऑफलाइन पॅक स्थिती',
      'allStored': '१००% जतन',
      'noWorks': 'कोणतीही रचना आढळली नाही.',
      'noStotra': 'कोणतेही स्तोत्र उपलब्ध नाही.',
      'pathProgress': 'पाठ प्रगती:',
      'shlok': 'श्लोक',
      'autoScrollBtn': 'ऑटो-स्क्रोल',
      'pauseBtn': 'थांबा',
      'newDeity': 'नवीन देव',
      'pathActive': 'पाठ सुरू',
      'deityWorks': 'रचना',
      'viewDeity': 'दर्शन करा →',
      'sacredQuote': '॥ मन पवित्र ठेवणे हीच सर्वोत्तम पूजा ॥',
      'sacredQuoteSub': 'जेथे भक्ती तेथे परमात्म्याचे वास',
      'sadhanaSections': 'साधना आणि वाचक सेटिंग्ज',
      'noPoojaSelected': 'कोणतीही रचना निवडलेली नाही.',
      'wakeLock': 'वेक-लॉक: ',
      'wakeLockOn': 'चालू ●',
      'scriptSelect': 'गुजराती',
      'scriptDual': 'दोन्ही (Dual)',
      'scriptEnglish': 'English',
      'primaryLang': 'मूळ',
      'langAvailable': 'भाषा उपलब्ध',
      'langDesc':
          'निवडलेल्या भाषेत संपूर्ण अ‍ॅप आणि स्तोत्र शीर्षके दाखवली जातील.',
      'scriptOriginal': 'मूळ लिपी (पारंपरिक)',
      'routinePaath': 'पाठ संच',
      'minuteShort': 'मि.',
      'worksCount': 'पाठ',
      'totalDeities': 'Deities',
      'apiActive': 'API कनेक्शन: सक्रिय (MongoDB Atlas Live Sync • 8 Locales)',
      'offlineMode': 'ऑफलाइन मोड: १६ पॅक जतन',
      'serverError': 'सर्व्हर कनेक्शन त्रुटी',
      'cacheError': 'ऑफलाइन डेटा उपलब्ध नाही',
      'notFoundError': 'तपशील सापडला नाही',
      'workNotFound': 'रचना सापडली नाही',
      'deityNotFound': 'इष्टदेव सापडले नाहीत',
      'loadError': 'काहीतरी त्रुटी झाली',
      'retry': 'पुन्हा प्रयत्न करा',
      'unableToLoadWork': 'रचना लोड होऊ शकली नाही',
      'familyShaiva': 'शैव कुल',
      'familyVaishnava': 'वैष्णव कुल',
      'familyShakta': 'शाक्त / देवी',
      'familyNavgrah': 'नवग्रह',
      'familyOther': 'इतर',
      'formStotra': 'स्तोत्र',
      'formAshtak': 'अष्टक',
      'formAarti': 'आरती',
      'formChalisa': 'चालीसा',
      'formStuti': 'स्तुती',
      'formKavach': 'कवच',
      'formSahastranama': 'सहस्रनाम',
      'formMantra': 'मंत्र',
      'formBhajan': 'भजन',
      'categoryAartiSub': 'संध्या व प्रातः प्रार्थना',
      'categoryChalisaSub': '४० चौपाई पाठ संग्रह',
      'categoryAshtakSub': 'आठ पावन श्लोकावली',
      'categoryStotraSub': 'शास्त्रोक्त महास्तोत्र संग्रह',
      'privacyPolicyTitle': 'गोपनीयता धोरण आणि सुरक्षा',
      'privacyPolicySub': 'गुगल प्ले स्टोअर डेटा सुरक्षा प्रमाणित',
      'playCertifiedBadge': 'Play प्रमाणित',
      'devoteePrivacyPledge': 'भक्त गोपनीयता संकल्प',
      'privacyPledgeDesc':
          'ANVAY गुगल प्ले स्टोअरच्या कडक सुरक्षा नियमांनुसार पूर्णपणे प्रमाणित आहे. तुमची कोणतीही वैयक्तिक पूजा किंवा साधना माहिती कधीही गोळा किंवा विकली जात नाही.',
      'zeroAds': 'शून्य जाहिराती (Zero Ads)',
      'offlineCapable': '१००% ऑफलाइन सक्षम',
      'noTracking': 'कोणत्याही ट्रॅकिंग कुकीज नाहीत',
      'secureStorage': 'स्थानिक स्टोरेज सुरक्षित',
      'dataSafetyHeader': 'गुगल प्ले डेटा सुरक्षा (Data Safety)',
      'noAccountRequired': 'कोणत्याही खात्याची आवश्यकता नाही',
      'noAccountDesc':
          'तुम्ही कोणताही ईमेल किंवा फोन नंबर न देता सर्व स्तोत्रे, मंत्र आणि आरत्या वाचू शकता.',
      'encryptedInTransit':
          'ट्रान्झिटमध्ये एन्क्रिप्ट केलेले (TLS 1.3 / HTTPS)',
      'encryptedDesc':
          'सर्व्हरसोबत होणाऱ्या सर्व API विनंत्या HTTPS / TLS सुरक्षेने संरक्षित आहेत.',
      'dataDeletionRight': 'डेटा डिलीट करण्याचा पूर्ण अधिकार',
      'dataDeletionDesc':
          'तुमचे स्थानिक नित्य नियम आणि वाचन प्राधान्ये तुम्ही हवी तेव्हा साफ करू शकता.',
      'permissionsHeader': 'अँड्रॉइड परवानग्या (Permissions)',
      'wakeLockPerm': 'स्क्रीन वेक-लॉक (WAKE_LOCK)',
      'wakeLockPermDesc':
          'पूजा किंवा पठण करताना स्क्रीन बंद होऊ नये म्हणून वापरले जाते.',
      'negativePermissionCard':
          'पूर्णपणे सुरक्षित रचना: हे ॲप कधीही तुमचे स्थान, कॅमेरा, मायक्रोफोन किंवा संपर्क वाचण्याची परवानगी मागत नाही.',
      'legalHeader': 'कायदेशीर दस्तऐवज आणि स्रोत',
      'canonicalAttribution': 'शास्त्रोक्त स्रोत (Canonical Sources)',
      'canonicalAttributionDesc':
          'महर्षी वेदव्यास, आदि शंकराचार्य, गोस्वामी तुलसीदासजी प्रमाणित पाठ',
      'contactHeader': 'संपर्क आणि तक्रार निवारण (Grievance Redressal)',
      'contactOfficerDesc':
          'गोपनीयतेबाबत काही प्रश्न असल्यास आमच्या Data Protection Officer शी संपर्क साधा:',
      'copyEmail': 'कॉपी करा',
      'copied': 'ईमेल कॉपी केला',
      'termsOfUse': 'वापराच्या अटी (Terms of Use)',
      'termsOfUseSub': 'गैर-व्यावसायिक धार्मिक सेवा परवाना',
      'openSourceSoftware': 'मुक्त स्रोत सॉफ्टवेअर (Open Source Software)',
      'openSourceSoftwareSub': 'Flutter, Noto Sans, MongoDB Atlas',
      'dataManagementHeader': 'डेटा व्यवस्थापन आणि अधिकार (User Control)',
      'dataManagementSub': 'GDPR & Digital Personal Data Protection (DPDP)',
      'exportDataBtn': 'डेटा निर्यात करा',
      'exportDataSub': 'नित्य नियम JSON बॅकअप',
      'clearDataBtn': 'डेटा साफ करा',
      'clearDataSub': 'सर्व स्थानिक सेटिंग्ज रीसेट करा',
      'confirmClearTitle': 'तुम्हाला स्थानिक डेटा साफ करायचा आहे का?',
      'confirmClearDesc':
          'यामुळे तुमची जतन केलेली वाचन सेटिंग्ज आणि नित्य नियम रीसेट होतील.',
      'cancel': 'रद्द करा',
      'confirm': 'साफ करा',
      'dataClearedSuccess': 'सर्व स्थानिक डेटा यशस्वीरित्या साफ केला गेला.',
      'dataExportSuccess': 'डेटा बॅकअप JSON यशस्वीरित्या तयार झाला.',
      'notificationPerm': 'संध्या आणि सकाळ स्मरणपत्रे (Notifications)',
      'notificationPermDesc': 'नित्य नियम वेळ आणि तिथीच्या सूचनांसाठी आवश्यक.',
      'foregroundAudioPerm': 'पार्श्वभूमी ऑडिओ सेवा (Foreground Audio)',
      'foregroundAudioPermDesc':
          'अ‍ॅप बॅकग्राउंडमध्ये असतानाही स्तोत्र ऑडिओ ऐकण्यासाठी.',
      // Semantics Labels & Action Hints
      'semanticsTabHome': 'गृह पृष्ठ',
      'semanticsTabDeities': 'सर्व देव दर्शन',
      'semanticsTabLibrary': 'संपूर्ण संग्रह',
      'semanticsTabNiyam': 'दैनिक नित्य नियम',
      'semanticsTabSearch': 'शोध पृष्ठ',
      'semanticsTabSettings': 'सेटिंग्ज',
      'readWorkHint': 'संपूर्ण पाठ वाचण्यासाठी',
      'openReaderHint': 'पूर्ण वाचन मोड उघडण्यासाठी',
      'pauseRecitation': 'पाठ थांबवा',
      'playRecitation': 'पाठ सुरू करा',
      'clearOngoingLabel': 'पाठ समाप्त करा',
      'clearOngoingHint': 'सुरू असलेला पाठ काढण्यासाठी',
      'selectLanguageHint': 'भाषा निवडण्यासाठी',
      'viewDeityWorksHint': 'रचना पाहण्यासाठी',
      'semanticsAutoScrollPlay': 'ऑटो-स्क्रोल सुरू करा',
      'semanticsAutoScrollPause': 'ऑटो-स्क्रोल थांबवा',
      'semanticsFontDecrease': 'फॉन्ट आकार कमी करा',
      'semanticsFontIncrease': 'फॉन्ट आकार वाढवा',
      'semanticsBack': 'मागे जा',
      'semanticsSelectScript': 'लिपी निवडा',
    },
    'bn': {
      'appName': 'অন্বয়',
      'appNameSub': 'ANVAY',
      'appTagline': 'শাশ্বত মন্ত্র, স্তোত্র এবং আরতি ভান্ডার',
      'tabHome': 'হোম',
      'tabDeities': 'দেব দর্শন',
      'tabLibrary': 'সংগ্রহ',
      'tabNiyam': 'নিত্য নিয়ম',
      'tabSearch': 'অনুসন্ধান',
      'tabSettings': 'সেটিংস',
      'startChanting': 'পাঠ শুরু করুন',
      'recite': 'পাঠ করুন',
      'offlineReady': '৪৫টি স্তোত্র অফলাইন',
      'viewAll': 'সব দেখুন',
      'categories': 'প্রকার অনুযায়ী সংগ্রহ',
      'allWorks': 'সম্পূর্ণ গ্রন্থাগার',
      'masterStotras': 'জনপ্রিয় মহাস্তোত্র',
      'dualScript': 'দ্বৈত লিপি',
      'morningRoutine': 'প্রাতঃকালীন নিত্য নিয়ম',
      'eveningRoutine': 'সান্ধ্য নিত্য নিয়ম',
      'offlineStatus': 'অফলাইন প্যাক স্থিতি',
      'searchHint': 'লিখুন: শিব তাণ্ডব, Shiv, Hanuman, অষ্টক...',
      'noResults': 'কোনো ফলাফল পাওয়া যায়নি।',
      'languageSettings': 'ভাষা এবং পাঠ পছন্দসমূহ',
      'interfaceLanguage': 'অ্যাপ ইন্টারফেস ভাষা (7 Indian + English)',
      'scriptDisplay': 'পূজা পাঠক লিপি প্রদর্শন',
      'keepAwake': 'স্ক্রিন সর্বদা সক্রিয় রাখুন',
      'keepAwakeDesc': 'পূজা পাঠ চলাকালীন স্ক্রিন বন্ধ হবে না',
      'autoScroll': 'স্বয়ংক্রিয় স্ক্রোল (Auto-Scroll)',
      'autoScrollDesc': 'পাঠ খোলার সাথে সাথেই ধীর গতিতে স্ক্রোল করুন',
      'autoSync': '১৬টি পবিত্র প্যাক অটো-সিঙ্ক',
      'autoSyncDesc': 'নতুন স্তোত্রগুলি স্বয়ংক্রিয়ভাবে ডিভাইসে সংরক্ষণ করুন',
      'poojaMode': 'পূজা মোড',
      'back': 'ফিরে যান',
      'clear': 'মুছুন',
      'durationMin': 'মিনিট',
      'deitySectionHeader': 'প্রধান কুল পরম্পরা দর্শন',
      'deitySectionSubtitle': 'ইষ্টদেব বেছে রচনা পান',
      'deityDarshanHeader': '🌺 দেব দর্শন (Deity Darshan)',
      'categoriesSectionHeader': 'প্রকার অনুযায়ী সংগ্রহ (Categories)',
      'masterStotrasSectionHeader': 'জনপ্রিয় মহাস্তোত্র (Master Stotras)',
      'dualScriptBadge': 'দ্বৈত লিপি (Dual-Script)',
      'libraryTitle': 'সংগ্রহ ভান্ডার (Library)',
      'libraryTagline': 'শাশ্বত মন্ত্র, স্তোত্র এবং আরতি ভান্ডার',
      'searchTitle': 'অনুসন্ধান (Search)',
      'searchSubtitle': 'গুজরাটি বা English উচ্চারণে অনুসন্ধান করুন',
      'nityaNiyamTitle': 'দৈনিক নিত্য নিয়ম ও সাধনা',
      'nityaNiyamSubtitle':
          'আপনার দৈনিক সকাল-সন্ধ্যা পাঠের ক্রম ও অফলাইন সংগ্রহ',
      'morningRoutineSection': '🌅 প্রাতঃকালীন নিত্য নিয়ম (Morning Routine)',
      'eveningRoutineSection': '🪔 সান্ধ্য নিত্য নিয়ম (Evening Routine)',
      'offlinePackStatus': '💾 অফলাইন প্যাক স্থিতি',
      'allStored': '১০০% সংরক্ষিত',
      'noWorks': 'কোনো রচনা পাওয়া যায়নি।',
      'noStotra': 'কোনো স্তোত্র উপলব্ধ নেই।',
      'pathProgress': 'পাঠ অগ্রগতি:',
      'shlok': 'শ্লোক',
      'autoScrollBtn': 'অটো-স্ক্রোল',
      'pauseBtn': 'বিরতি',
      'newDeity': 'নতুন দেব',
      'pathActive': 'পাঠ চলছে',
      'deityWorks': 'রচনা',
      'viewDeity': 'দর্শন করুন →',
      'sacredQuote': '॥ মন পবিত্র রাখাই সর্বোত্তম পূজা ॥',
      'sacredQuoteSub': 'যেখানে ভক্তি সেখানে পরমাত্মার বাস',
      'sadhanaSections': 'সাধনা ও পাঠক সেটিংস',
      'noPoojaSelected': 'কোনো রচনা নির্বাচিত নয়।',
      'wakeLock': 'ওয়েক-লক: ',
      'wakeLockOn': 'চালু ●',
      'scriptSelect': 'গুজরাটি',
      'scriptDual': 'উভয় (Dual)',
      'scriptEnglish': 'English',
      'primaryLang': 'মূল',
      'langAvailable': 'ভাষা উপলব্ধ',
      'langDesc':
          'নির্বাচিত ভাষায় সম্পূর্ণ অ্যাপ ও স্তোত্র শিরোনাম প্রদর্শিত হবে।',
      'scriptOriginal': 'মূল লিপি (ঐতিহ্যবাহী)',
      'routinePaath': 'পাঠ সেট',
      'minuteShort': 'মি.',
      'worksCount': 'পাঠ',
      'totalDeities': 'Deities',
      'apiActive': 'API সংযোগ: সক্রিয় (MongoDB Atlas Live Sync • 8 Locales)',
      'offlineMode': 'অফলাইন মোড: ১৬টি প্যাক সংরক্ষিত',
      'serverError': 'সার্ভার সংযোগে ত্রুটি',
      'cacheError': 'অফলাইন ডেটা অনুপলব্ধ',
      'notFoundError': 'অনুরোধ করা তথ্য পাওয়া যায়নি',
      'workNotFound': 'রচনা পাওয়া যায়নি',
      'deityNotFound': 'ইষ্টদেব পাওয়া যায়নি',
      'loadError': 'একটি ত্রুটি ঘটেছে',
      'retry': 'আবার চেষ্টা করুন',
      'unableToLoadWork': 'রচনা লোড করা যায়নি',
      'familyShaiva': 'শৈব পরিবার',
      'familyVaishnava': 'বৈষ্ণব পরিবার',
      'familyShakta': 'শাক্ত / দেবী',
      'familyNavgrah': 'নবগ্রহ',
      'familyOther': 'অন্যান্য',
      'formStotra': 'স্তোত্র',
      'formAshtak': 'অষ্টক',
      'formAarti': 'আরতি',
      'formChalisa': 'চালীসা',
      'formStuti': 'স্তুতি',
      'formKavach': 'কবচ',
      'formSahastranama': 'সহস্রনাম',
      'formMantra': 'মন্ত্র',
      'formBhajan': 'ভজন',
      'categoryAartiSub': 'সন্ধ্যা ও প্রাতঃকালীন প্রার্থনা',
      'categoryChalisaSub': '৪০ চৌপাই স্তোত্র সংগ্রহ',
      'categoryAshtakSub': 'আটটি স্তোত্রের শ্লোকাবলী',
      'categoryStotraSub': 'শাস্ত্রীয় মূল স্তোত্র ভাণ্ডার',
      'privacyPolicyTitle': 'গোপনীয়তা নীতি ও নিরাপত্তা',
      'privacyPolicySub': 'গুগল প্লে স্টোর ডেটা নিরাপত্তা প্রত্যয়িত',
      'playCertifiedBadge': 'Play প্রত্যয়িত',
      'devoteePrivacyPledge': 'ভক্ত গোপনীয়তা সংকল্প',
      'privacyPledgeDesc':
          'ANVAY গুগল প্লে স্টোরের কঠোর নিরাপত্তা নির্দেশিকা অনুসারে সম্পূর্ণ প্রত্যয়িত। আপনার কোনো ব্যক্তিগত পূজা বা সাধনার তথ্য কখনো সংগ্রহ বা বিক্রি করা হয় না।',
      'zeroAds': 'শূন্য বিজ্ঞাপন (Zero Ads)',
      'offlineCapable': '১০০% অফলাইন সক্ষম',
      'noTracking': 'কোনো ট্র্যাকিং কুকিজ নেই',
      'secureStorage': 'স্থানীয় স্টোরেজ সুরক্ষিত',
      'dataSafetyHeader': 'গুগল প্লে ডেটা সুরক্ষা (Data Safety)',
      'noAccountRequired': 'কোনো অ্যাকাউন্টের প্রয়োজন নেই',
      'noAccountDesc':
          'আপনি কোনো ইমেল বা ফোন নম্বর ছাড়াই সমস্ত স্তোত্র, মন্ত্র এবং আরতি পড়তে পারেন।',
      'encryptedInTransit': 'ট্রানজিটে এনক্রিপ্ট করা (TLS 1.3 / HTTPS)',
      'encryptedDesc':
          'সার্ভারের সাথে সমস্ত API অনুরোধ HTTPS / TLS নিরাপত্তা দ্বারা সুরক্ষিত।',
      'dataDeletionRight': 'ডেটা মুছে ফেলার সম্পূর্ণ অধিকার',
      'dataDeletionDesc':
          'আপনার স্থানীয় পছন্দগুলি এবং সংরক্ষিত নিয়ম আপনি যেকোনো সময় মুছে ফেলতে পারেন।',
      'permissionsHeader': 'অ্যান্ড্রয়েড অনুমতি নিয়ন্ত্রণ (Permissions)',
      'wakeLockPerm': 'স্ক্রিন ওয়েক-লক (WAKE_LOCK)',
      'wakeLockPermDesc':
          'পূজা বা পাঠের সময় স্ক্রিন বন্ধ হওয়া রোধ করতে ব্যবহৃত হয়।',
      'negativePermissionCard':
          'সম্পূর্ণ সুরক্ষিত কাঠামো: এই অ্যাপটি কখনোই আপনার অবস্থান, ক্যামেরা, মাইক্রোফোন বা পরিচিতি পড়ার অনুমতি চায় না।',
      'legalHeader': 'আইনি নথি এবং উৎস',
      'canonicalAttribution': 'শাস্ত্রীয় উৎস (Canonical Sources)',
      'canonicalAttributionDesc':
          'মহর্ষি বেদব্যাস, আদি শঙ্করাচার্য, গোস্বামী তুলসীদাসজী অনুমোদিত পাঠ',
      'contactHeader': 'যোগাযোগ ও অভিযোগ নিষ্পত্তি (Grievance Redressal)',
      'contactOfficerDesc':
          'গোপনীয়তা সম্পর্কে কোনো প্রশ্ন থাকলে আমাদের Data Protection Officer এর সাথে যোগাযোগ করুন:',
      'copyEmail': 'কপি করুন',
      'copied': 'ইমেল কপি করা হয়েছে',
      'termsOfUse': 'ব্যবহারের শর্তাবলী (Terms of Use)',
      'termsOfUseSub': 'অ-বাণিজ্যিক ধর্মীয় সেবা লাইসেন্স',
      'openSourceSoftware': 'ওপেন সোর্স সফটওয়্যার (Open Source Software)',
      'openSourceSoftwareSub': 'Flutter, Noto Sans, MongoDB Atlas',
      'dataManagementHeader': 'ডেটা ব্যবস্থাপনা ও অধিকার (User Control)',
      'dataManagementSub': 'GDPR & Digital Personal Data Protection (DPDP)',
      'exportDataBtn': 'ডেটা রপ্তানি করুন',
      'exportDataSub': 'নিত্য নিয়ম JSON ব্যাকআপ',
      'clearDataBtn': 'ডেটা মুছুন',
      'clearDataSub': 'সমস্ত স্থানীয় সেটিংস রিসেট করুন',
      'confirmClearTitle': 'আপনি কি স্থানীয় ডেটা মুছে ফেলতে চান?',
      'confirmClearDesc':
          'এটি আপনার সংরক্ষিত পড়ার সেটিংস এবং নিত্য নিয়ম রিসেট করবে।',
      'cancel': 'বাতিল করুন',
      'confirm': 'মুছুন',
      'dataClearedSuccess': 'সমস্ত স্থানীয় ডেটা সফলভাবে মুছে ফেলা হয়েছে।',
      'dataExportSuccess': 'ডেটা ব্যাকআপ JSON সফলভাবে তৈরি হয়েছে।',
      'notificationPerm': 'সন্ধ্যা ও প্রাতঃকালীন অনুস্মারক (Notifications)',
      'notificationPermDesc':
          'নিত্য নিয়ম সময় ও তিথির বিজ্ঞপ্তির জন্য প্রয়োজনীয়।',
      'foregroundAudioPerm': 'ব্যাকগ্রাউন্ড অডিও সেবা (Foreground Audio)',
      'foregroundAudioPermDesc':
          'অ্যাপ ব্যাকগ্রাউন্ডে থাকলেও স্তোত্র অডিও নিরবচ্ছিন্ন শোনার জন্য।',
      // Semantics Labels & Action Hints
      'semanticsTabHome': 'হোম পেজ',
      'semanticsTabDeities': 'সর্ব দেব দর্শন',
      'semanticsTabLibrary': 'সম্পূর্ণ সংগ্রহ',
      'semanticsTabNiyam': 'দৈনিক নিত্য নিয়ম',
      'semanticsTabSearch': 'অনুসন্ধান পেজ',
      'semanticsTabSettings': 'সেটিংস',
      'readWorkHint': 'সম্পূর্ণ পাঠ পড়ার জন্য',
      'openReaderHint': 'সম্পূর্ণ পঠন মোড খোলার জন্য',
      'pauseRecitation': 'পাঠ থামান',
      'playRecitation': 'পাঠ শুরু করুন',
      'clearOngoingLabel': 'পাঠ সমাপ্ত করুন',
      'clearOngoingHint': 'চলমান পাঠ সরানোর জন্য',
      'selectLanguageHint': 'ভাষা নির্বাচন করার জন্য',
      'viewDeityWorksHint': 'রচনা দেখার জন্য',
      'semanticsAutoScrollPlay': 'অটো-স্ক্রোল শুরু করুন',
      'semanticsAutoScrollPause': 'অটো-স্ক্রোল থামান',
      'semanticsFontDecrease': 'হরফের আকার ছোট করুন',
      'semanticsFontIncrease': 'হরফের আকার বড় করুন',
      'semanticsBack': 'ফিরে যান',
      'semanticsSelectScript': 'লিপি নির্বাচন করুন',
    },
    'ta': {
      'appName': 'அன்வய',
      'appNameSub': 'ANVAY',
      'appTagline':
          'புனித மந்திரங்கள், ஸ்தோத்திரங்கள் மற்றும் ஆரத்தி களஞ்சியம்',
      'tabHome': 'முகப்பு',
      'tabDeities': 'தெய்வ தரிசனம்',
      'tabLibrary': 'தொகுப்பு',
      'tabNiyam': 'நித்ய நியமம்',
      'tabSearch': 'தேடுக',
      'tabSettings': 'அமைப்புகள்',
      'startChanting': 'பாராயணம் தொடங்கவும்',
      'recite': 'படிக்கவும்',
      'offlineReady': '45 படைப்புகள் ஆஃப்லைன்',
      'viewAll': 'அனைத்தும் காண்க',
      'categories': 'வகை வாரியாக தொகுப்பு',
      'allWorks': 'முழுமையான நூலகம்',
      'masterStotras': 'பிரபலமான மகாஸ்தோத்திரங்கள்',
      'dualScript': 'இரட்டை எழுத்துரு',
      'morningRoutine': 'காலை நித்ய நியமம்',
      'eveningRoutine': 'மாலை நித்ய நியமம்',
      'offlineStatus': 'ஆஃப்லைன் தொகுப்பு நிலை',
      'searchHint': 'எழுதுக: சிவ தாண்டவம், Shiv, Hanuman, அஷ்டகம்...',
      'noResults': 'முடிவுகள் எதுவும் கிடைக்கவில்லை.',
      'languageSettings': 'மொழி மற்றும் வாசிப்பு விருப்பங்கள்',
      'interfaceLanguage': 'பயன்பாட்டு மொழி (7 Indian + English)',
      'scriptDisplay': 'பூஜை வாசிப்பு எழுத்துரு',
      'keepAwake': 'திரையை விழிப்பில் வைக்கவும்',
      'keepAwakeDesc': 'பூஜையின் போது திரை அணையாது',
      'autoScroll': 'தானியங்கி உருளல் (Auto-Scroll)',
      'autoScrollDesc': 'வாசிப்பைத் தொடங்கியதும் சீராக உருளச் செய்யவும்',
      'autoSync': '16 புனித பேக்குகள் தானியங்கி ஒத்திசைவு',
      'autoSyncDesc': 'புதிய படைப்புகளை தானாகவே சேமிக்கவும்',
      'poojaMode': 'பூஜை முறை',
      'back': 'பின்செல்',
      'clear': 'அழிக்கவும்',
      'durationMin': 'நிமிடம்',
      'deitySectionHeader': 'முக்கிய குல மரபு தரிசனம்',
      'deitySectionSubtitle': 'இஷ்டதேவனை தேர்வுசெய்து படைப்புகள் பெறுங்கள்',
      'deityDarshanHeader': '🌺 தெய்வ தரிசனம் (Deity Darshan)',
      'categoriesSectionHeader': 'வகை வாரியாக தொகுப்பு (Categories)',
      'masterStotrasSectionHeader':
          'பிரபலமான மகாஸ்தோத்திரங்கள் (Master Stotras)',
      'dualScriptBadge': 'இரட்டை எழுத்துரு (Dual-Script)',
      'libraryTitle': 'தொகுப்பு களஞ்சியம் (Library)',
      'libraryTagline':
          'புனித மந்திரங்கள், ஸ்தோத்திரங்கள் மற்றும் ஆரத்தி களஞ்சியம்',
      'searchTitle': 'தேடுக (Search)',
      'searchSubtitle': 'குஜராத்தி அல்லது English உச்சரிப்பில் தேடுங்கள்',
      'nityaNiyamTitle': 'தினசரி நித்ய நியமம் மற்றும் சாதனை',
      'nityaNiyamSubtitle':
          'உங்கள் தினசரி காலை-மாலை பாராயண வரிசை மற்றும் ஆஃப்லைன் தொகுப்பு',
      'morningRoutineSection': '🌅 காலை நித்ய நியமம் (Morning Routine)',
      'eveningRoutineSection': '🪔 மாலை நித்ய நியமம் (Evening Routine)',
      'offlinePackStatus': '💾 ஆஃப்லைன் தொகுப்பு நிலை',
      'allStored': '100% சேமிக்கப்பட்டது',
      'noWorks': 'படைப்புகள் எதுவும் கிடைக்கவில்லை.',
      'noStotra': 'ஸ்தோத்திரம் எதுவும் கிடைக்கவில்லை.',
      'pathProgress': 'பாராயண முன்னேற்றம்:',
      'shlok': 'ஸ்லோகம்',
      'autoScrollBtn': 'ஆட்டோ-உருளல்',
      'pauseBtn': 'இடைநிறுத்து',
      'newDeity': 'புதிய தெய்வம்',
      'pathActive': 'பாராயணம் நடக்கிறது',
      'deityWorks': 'படைப்புகள்',
      'viewDeity': 'தரிசிக்கவும் →',
      'sacredQuote': '॥ மனதை தூய்மையாக வைத்திருப்பதே சிறந்த பூஜை ॥',
      'sacredQuoteSub': 'பக்தி இருக்கும் இடத்தில் பரமாத்மா வசிக்கிறார்',
      'sadhanaSections': 'சாதனை மற்றும் வாசகர் அமைப்புகள்',
      'noPoojaSelected': 'படைப்பு எதுவும் தேர்ந்தெடுக்கவில்லை.',
      'wakeLock': 'வேக்-லாக்: ',
      'wakeLockOn': 'இயங்குகிறது ●',
      'scriptSelect': 'குஜராத்தி',
      'scriptDual': 'இரண்டும் (Dual)',
      'scriptEnglish': 'English',
      'primaryLang': 'மூல',
      'langAvailable': 'மொழிகள் கிடைக்கும்',
      'langDesc':
          'தேர்ந்தெடுத்த மொழியில் முழு ஆப்பும் ஸ்தோத்திர தலைப்புகளும் காட்டப்படும்.',
      'scriptOriginal': 'மூல எழுத்துரு (பாரம்பரியம்)',
      'routinePaath': 'பாராயண தொகுப்பு',
      'minuteShort': 'நி.',
      'worksCount': 'பாராயணம்',
      'totalDeities': 'Deities',
      'apiActive': 'API இணைப்பு: செயலில் (MongoDB Atlas Live Sync • 8 Locales)',
      'offlineMode': 'ஆஃப்லைன் முறை: 16 தொகுப்புகள் சேமிக்கப்பட்டன',
      'serverError': 'சர்வர் இணைப்பு பிழை',
      'cacheError': 'ஆஃப்லைன் தரவு கிடைக்கவில்லை',
      'notFoundError': 'கோரப்பட்ட விவரம் கிடைக்கவில்லை',
      'workNotFound': 'படைப்பு கிடைக்கவில்லை',
      'deityNotFound': 'இஷ்டதெய்வம் கிடைக்கவில்லை',
      'loadError': 'ஒரு பிழை ஏற்பட்டது',
      'retry': 'மீண்டும் முயற்சிக்கவும்',
      'unableToLoadWork': 'படைப்பை ஏற்ற முடியவில்லை',
      'familyShaiva': 'சைவ குடும்பம்',
      'familyVaishnava': 'வைணவ குடும்பம்',
      'familyShakta': 'சாக்த / தேவி',
      'familyNavgrah': 'நவக்கிரகம்',
      'familyOther': 'பிற',
      'formStotra': 'ஸ்தோத்திரம்',
      'formAshtak': 'அஷ்டகம்',
      'formAarti': 'ஆரத்தி',
      'formChalisa': 'சாலிசா',
      'formStuti': 'துதி',
      'formKavach': 'கவசம்',
      'formSahastranama': 'சகஸ்ரநாமம்',
      'formMantra': 'மந்திரம்',
      'formBhajan': 'பஜனை',
      'categoryAartiSub': 'மாலை & காலை பிரார்த்தனைகள்',
      'categoryChalisaSub': '40-வரிகள் கொண்ட புனித பாடல்கள்',
      'categoryAshtakSub': '8-சுலோக பக்திப் பாடல்கள்',
      'categoryStotraSub': 'சாஸ்திர முதன்மை ஸ்தோத்திரங்கள்',
      'privacyPolicyTitle': 'தனியுரிமைக் கொள்கை & பாதுகாப்பு',
      'privacyPolicySub':
          'கூகிள் பிளே ஸ்டோர் தரவு பாதுகாப்பு சான்றளிக்கப்பட்டது',
      'playCertifiedBadge': 'Play சான்றளிக்கப்பட்டது',
      'devoteePrivacyPledge': 'பக்தர் தனியுரிமை உறுதிமொழி',
      'privacyPledgeDesc':
          'ANVAY கூகிள் பிளே ஸ்டோரின் கடுமையான பாதுகாப்பு வழிகாட்டுதல்களின்படி முழுமையாக சான்றளிக்கப்பட்டது. உங்கள் தனிப்பட்ட பூஜை அல்லது ஆன்மீகத் தகவல்கள் சேகரிக்கப்படுவதோ விற்கப்படுவதோ இல்லை.',
      'zeroAds': 'விளம்பரங்கள் இல்லை (Zero Ads)',
      'offlineCapable': '100% ஆஃப்லைனில் செயல்படும்',
      'noTracking': 'கண்காணிப்பு குக்கீகள் இல்லை',
      'secureStorage': 'உள்ளூர் சேமிப்பகம் பாதுகாப்பானது',
      'dataSafetyHeader': 'கூகிள் பிளே தரவு பாதுகாப்பு (Data Safety)',
      'noAccountRequired': 'கணக்கு தேவையில்லை',
      'noAccountDesc':
          'எந்தவொரு மின்னஞ்சல் அல்லது தொலைபேசி எண்ணும் இன்றி அனைத்து ஸ்தோத்திரங்களையும் படிக்கலாம்.',
      'encryptedInTransit':
          'பரிமாற்றத்தில் குறியாக்கம் செய்யப்பட்டது (TLS 1.3 / HTTPS)',
      'encryptedDesc':
          'சேவையகத்துடனான அனைத்து API கோரிக்கைகளும் HTTPS / TLS மூலம் பாதுகாக்கப்படுகின்றன.',
      'dataDeletionRight': 'தரவை நீக்கும் முழு உரிமை',
      'dataDeletionDesc':
          'உங்கள் விருப்பத்தேர்வுகளை எப்போது வேண்டுமானாலும் உங்கள் சாதனத்திலிருந்து அழிக்கலாம்.',
      'permissionsHeader': 'ஆண்ட்ராய்டு அனுமதிகள் (Permissions)',
      'wakeLockPerm': 'திரை விழிப்பு நிலை (WAKE_LOCK)',
      'wakeLockPermDesc':
          'பூஜை அல்லது வாசிப்பின் போது திரை அணையாமல் இருக்கப் பயன்படுகிறது.',
      'negativePermissionCard':
          'முழுமையான பாதுகாப்பு: இந்தச் செயலி இருப்பிடம், கேமரா, மைக்ரோஃபோன் அல்லது தொடர்புகளுக்கான அனுமதியை ஒருபோதும் கோருவதில்லை.',
      'legalHeader': 'சட்ட ஆவணங்கள் மற்றும் ஆதாரங்கள்',
      'canonicalAttribution': 'சாஸ்திர ஆதாரங்கள் (Canonical Sources)',
      'canonicalAttributionDesc':
          'வேதவியாசர், ஆதி சங்கராச்சாரியார், துளசிதாசர் அங்கீகரித்த புனித நூல்கள்',
      'contactHeader': 'தொடர்பு மற்றும் குறைதீர்ப்பு (Grievance Redressal)',
      'contactOfficerDesc':
          'தனியுரிமை குறித்து ஏதேனும் கேள்விகள் இருந்தால், எங்களின் Data Protection Officer ஐத் தொடர்பு கொள்ளவும்:',
      'copyEmail': 'நகலெடு',
      'copied': 'மின்னஞ்சல் நகலெடுக்கப்பட்டது',
      'termsOfUse': 'பயன்பாட்டு விதிமுறைகள் (Terms of Use)',
      'termsOfUseSub': 'வணிக நோக்கற்ற ஆன்மீக சேவை உரிமம்',
      'openSourceSoftware': 'திறந்த மூல மென்பொருள் (Open Source Software)',
      'openSourceSoftwareSub': 'Flutter, Noto Sans, MongoDB Atlas',
      'dataManagementHeader':
          'தரவு மேலாண்மை மற்றும் பயனர் கட்டுப்பாடு (User Control)',
      'dataManagementSub': 'GDPR & Digital Personal Data Protection (DPDP)',
      'exportDataBtn': 'தரவை ஏற்றுமதி செய்',
      'exportDataSub': 'நித்ய நியம JSON காப்புநகல்',
      'clearDataBtn': 'தரவை நீக்கு',
      'clearDataSub': 'அனைத்து உள்ளமை அமைப்புகளையும் மீட்டமைக்கவும்',
      'confirmClearTitle': 'உள்ளமை தரவை அழிக்க விரும்புகிறீர்களா?',
      'confirmClearDesc':
          'இது உங்கள் சேமிக்கப்பட்ட வாசிப்பு அமைப்புகளையும் நித்ய நியமங்களையும் மீட்டமைக்கும்.',
      'cancel': 'ரத்துசெய்',
      'confirm': 'அழி',
      'dataClearedSuccess': 'அனைத்து உள்ளமை தரவும் வெற்றிகரமாக அழிக்கப்பட்டது.',
      'dataExportSuccess': 'தரவு காப்புநகல் JSON வெற்றிகரமாக உருவாக்கப்பட்டது.',
      'notificationPerm': 'காலை மற்றும் மாலை நினைவூட்டல்கள் (Notifications)',
      'notificationPermDesc':
          'நித்ய நியம நேரம் மற்றும் திதி அறிவிப்புகளுக்கு தேவைப்படுகிறது.',
      'foregroundAudioPerm': 'பின்னணி ஆடியோ சேவை (Foreground Audio)',
      'foregroundAudioPermDesc':
          'பயன்பாடு பின்னணியில் இருக்கும்போதும் ஸ்தோத்திர ஆடியோவைக் கேட்க.',
      // Semantics Labels & Action Hints
      'semanticsTabHome': 'முகப்புப் பக்கம்',
      'semanticsTabDeities': 'அனைத்து தெய்வ தரிசனம்',
      'semanticsTabLibrary': 'முழுமையான தொகுப்பு',
      'semanticsTabNiyam': 'தினசரி நித்ய நியமம்',
      'semanticsTabSearch': 'தேடல் பக்கம்',
      'semanticsTabSettings': 'அமைப்புகள்',
      'readWorkHint': 'முழுப் பாராயணத்தைப் படிக்க',
      'openReaderHint': 'முழு வாசிப்பு பயன்முறையைத் திறக்க',
      'pauseRecitation': 'பாராயணத்தை இடைநிறுத்துக',
      'playRecitation': 'பாராயணத்தைத் தொடங்கு',
      'clearOngoingLabel': 'பாராயணத்தை முடிக்கவும்',
      'clearOngoingHint': 'நடப்பு பாராயணத்தை அகற்ற',
      'selectLanguageHint': 'மொழியைத் தேர்ந்தெடுக்க',
      'viewDeityWorksHint': 'படைப்புகளைப் பார்க்க',
      'semanticsAutoScrollPlay': 'தானியங்கி உருளலைத் தொடங்கு',
      'semanticsAutoScrollPause': 'தானியங்கி உருளலை இடைநிறுத்துக',
      'semanticsFontDecrease': 'எழுத்து அளவைக் குறைக்கவும்',
      'semanticsFontIncrease': 'எழுத்து அளவை அதிகரிக்கவும்',
      'semanticsBack': 'பின்செல்க',
      'semanticsSelectScript': 'எழுத்துமுறையைத் தேர்ந்தெடுக்கவும்',
    },
    'te': {
      'appName': 'అన్వయ',
      'appNameSub': 'ANVAY',
      'appTagline': 'శాశ్వత మంత్రాలు, స్తోత్రాలు మరియు ఆరతుల భాండాగారం',
      'tabHome': 'హోమ్',
      'tabDeities': 'దైవ దర్శనం',
      'tabLibrary': 'సేకరణ',
      'tabNiyam': 'నిత్య నియమం',
      'tabSearch': 'వెతకండి',
      'tabSettings': 'సెట్టింగ్‌లు',
      'startChanting': 'పారాయణం ప్రారంభించండి',
      'recite': 'చదవండి',
      'offlineReady': '45 రచనలు ఆఫ్‌లైన్',
      'viewAll': 'అన్నీ చూడండి',
      'categories': 'రకం ప్రకారం సేకరణ',
      'allWorks': 'పూర్తి గ్రంథాలయం',
      'masterStotras': 'ప్రముఖ మహాస్తోత్రాలు',
      'dualScript': 'ద్వి-లిపి',
      'morningRoutine': 'ఉదయ నిత్య నియమం',
      'eveningRoutine': 'సాయంత్ర నిత్య నియమం',
      'offlineStatus': 'ఆఫ్‌లైన్ ప్యాక్ స్థితి',
      'searchHint': 'రాయండి: శివ తాండవ, Shiv, Hanuman, అష్టకం...',
      'noResults': 'ఫలితాలు ఏవీ దొరకలేదు.',
      'languageSettings': 'భాష మరియు పఠన ప్రాధాన్యతలు',
      'interfaceLanguage': 'యాప్ ఇంటర్‌ఫేస్ భాష (7 Indian + English)',
      'scriptDisplay': 'పూజా వాచక లిపి ప్రదర్శన',
      'keepAwake': 'స్క్రీన్ ఎల్లప్పుడూ ఆన్‌లో ఉంచండి',
      'keepAwakeDesc': 'పూజా పారాయణ సమయంలో స్క్రీన్ ఆఫ్ అవ్వదు',
      'autoScroll': 'ఆటో-స్క్రోల్ (Auto-Scroll)',
      'autoScrollDesc': 'చదవడం ప్రారంభించగానే నెమ్మదిగా స్క్రోల్ చేయండి',
      'autoSync': '16 పవిత్ర ప్యాక్‌ల ఆటో-సింక్',
      'autoSyncDesc': 'కొత్త స్తోత్రాలను స్వయంచాలకంగా భద్రపరచండి',
      'poojaMode': 'పూజా మోడ్',
      'back': 'వెనుకకు',
      'clear': 'క్లియర్ చేయండి',
      'durationMin': 'నిమిషాలు',
      'deitySectionHeader': 'ప్రధాన కుల సంప్రదాయ దర్శనం',
      'deitySectionSubtitle': 'ఇష్టదేవుడిని ఎంచుకుని రచనలు పొందండి',
      'deityDarshanHeader': '🌺 దైవ దర్శనం (Deity Darshan)',
      'categoriesSectionHeader': 'రకం ప్రకారం సేకరణ (Categories)',
      'masterStotrasSectionHeader': 'ప్రముఖ మహాస్తోత్రాలు (Master Stotras)',
      'dualScriptBadge': 'ద్వి-లిపి (Dual-Script)',
      'libraryTitle': 'సేకరణ నిధి (Library)',
      'libraryTagline': 'శాశ్వత మంత్రాలు, స్తోత్రాలు మరియు ఆరతుల భాండాగారం',
      'searchTitle': 'వెతకండి (Search)',
      'searchSubtitle': 'గుజరాతీ లేదా English ఉచ్చారణతో వెతకండి',
      'nityaNiyamTitle': 'దైనిక నిత్య నియమం మరియు సాధన',
      'nityaNiyamSubtitle':
          'మీ దైనిక ఉదయం-సాయంత్రం పారాయణ క్రమం మరియు ఆఫ్‌లైన్ సేకరణ',
      'morningRoutineSection': '🌅 ఉదయ నిత్య నియమం (Morning Routine)',
      'eveningRoutineSection': '🪔 సాయంత్ర నిత్య నియమం (Evening Routine)',
      'offlinePackStatus': '💾 ఆఫ్‌లైన్ ప్యాక్ స్థితి',
      'allStored': '100% సంరక్షించబడింది',
      'noWorks': 'రచనలు ఏవీ దొరకలేదు.',
      'noStotra': 'స్తోత్రాలు ఏవీ అందుబాటులో లేవు.',
      'pathProgress': 'పారాయణ పురోగతి:',
      'shlok': 'శ్లోకం',
      'autoScrollBtn': 'ఆటో-స్క్రోల్',
      'pauseBtn': 'నిలిపివేయండి',
      'newDeity': 'కొత్త దేవుడు',
      'pathActive': 'పారాయణం జరుగుతోంది',
      'deityWorks': 'రచనలు',
      'viewDeity': 'దర్శించండి →',
      'sacredQuote': '॥ మనసు పవిత్రంగా ఉంచడమే అత్యుత్తమ పూజ ॥',
      'sacredQuoteSub': 'భక్తి ఉన్న చోట పరమాత్మ వసిస్తారు',
      'sadhanaSections': 'సాధన మరియు పాఠక సెట్టింగ్‌లు',
      'noPoojaSelected': 'రచన ఏదీ ఎంచుకోలేదు.',
      'wakeLock': 'వేక్-లాక్: ',
      'wakeLockOn': 'ఆన్ ●',
      'scriptSelect': 'గుజరాతీ',
      'scriptDual': 'రెండూ (Dual)',
      'scriptEnglish': 'English',
      'primaryLang': 'మూల',
      'langAvailable': 'భాషలు అందుబాటులో',
      'langDesc':
          'ఎంచుకున్న భాషలో మొత్తం యాప్ మరియు స్తోత్ర శీర్షికలు చూపబడతాయి.',
      'scriptOriginal': 'మూల లిపి (సాంప్రదాయ)',
      'routinePaath': 'పారాయణ సెట్',
      'minuteShort': 'నిమి.',
      'worksCount': 'పారాయణం',
      'totalDeities': 'Deities',
      'apiActive':
          'API కనెక్షన్: చురుకుగా (MongoDB Atlas Live Sync • 8 Locales)',
      'offlineMode': 'ఆఫ్‌లైన్ మోడ్: 16 ప్యాక్‌లు సంరక్షించబడ్డాయి',
      'serverError': 'సర్వర్ కనెక్షన్ లోపం',
      'cacheError': 'ఆఫ్‌లైన్ డేటా అందుబాటులో లేదు',
      'notFoundError': 'కోరిన వివరాలు కనుగొనబడలేదు',
      'workNotFound': 'రచన కనుగొనబడలేదు',
      'deityNotFound': 'ఇష్టదైవం కనుగొనబడలేదు',
      'loadError': 'ఒక లోపం సంభవించింది',
      'retry': 'మళ్ళీ ప్రయత్నించండి',
      'unableToLoadWork': 'రచనను లోడ్ చేయలేకపోయాము',
      'familyShaiva': 'శైవ కుటుంబం',
      'familyVaishnava': 'వైష్ణవ కుటుంబం',
      'familyShakta': 'శాక్త / దేవి',
      'familyNavgrah': 'నవగ్రహాలు',
      'familyOther': 'ఇతర',
      'formStotra': 'స్తోత్రం',
      'formAshtak': 'అష్టకం',
      'formAarti': 'హారతి',
      'formChalisa': 'చాలీసా',
      'formStuti': 'స్తుతి',
      'formKavach': 'కవచం',
      'formSahastranama': 'సహస్రనామం',
      'formMantra': 'మంత్రం',
      'formBhajan': 'భజన',
      'categoryAartiSub': 'సాయంత్రం & ఉదయం ప్రార్థనలు',
      'categoryChalisaSub': '40 చౌపాయీల పవిత్ర స్తోత్రాలు',
      'categoryAshtakSub': '8 శ్లోకాల భక్తి స్తోత్రాలు',
      'categoryStotraSub': 'శాస్త్రోక్త దివ్య స్తోత్రాలు',
      'privacyPolicyTitle': 'గోప్యతా విధానం & భద్రత',
      'privacyPolicySub': 'గూగుల్ ప్లే స్టోర్ డేటా భద్రత ధృవీకరించబడింది',
      'playCertifiedBadge': 'Play సర్టిఫైడ్',
      'devoteePrivacyPledge': 'భక్త గోప్యతా ప్రతిజ్ఞ',
      'privacyPledgeDesc':
          'ANVAY గూగుల్ ప్లే స్టోర్ కఠినమైన భద్రతా మార్గదర్శకాల ప్రకారం పూర్తిగా ధృవీకరించబడింది. మీ వ్యక్తిగత పూజ లేదా ఆధ్యాత్మిక సమాచారం ఎప్పుడూ సేకరించబడదు లేదా విక్రయించబడదు.',
      'zeroAds': 'ప్రకటనలు లేవు (Zero Ads)',
      'offlineCapable': '100% ఆఫ్‌లైన్ సామర్థ్యం',
      'noTracking': 'ఎటువంటి ట్రాకింగ్ కుకీలు లేవు',
      'secureStorage': 'స్థానిక నిల్వ సురక్షితం',
      'dataSafetyHeader': 'గూగుల్ ప్లే డేటా భద్రత (Data Safety)',
      'noAccountRequired': 'ఖాతా అవసరం లేదు',
      'noAccountDesc':
          'ఎలాంటి ఇమెయిల్ లేదా ఫోన్ నంబర్ లేకుండానే అన్ని స్తోత్రాలు మరియు ఆర్తులను చదువుకోవచ్చు.',
      'encryptedInTransit':
          'ట్రాన్సిట్‌లో ఎన్‌క్రిప్ట్ చేయబడింది (TLS 1.3 / HTTPS)',
      'encryptedDesc':
          'సర్వర్‌తో జరిగే అన్ని API అభ్యర్థనలు HTTPS / TLS ద్వారా సురక్షితం.',
      'dataDeletionRight': 'డేటాను తొలగించే పూర్తి హక్కు',
      'dataDeletionDesc':
          'మీ స్థానిక ప్రాధాన్యతలు ఎప్పుడైనా మీ పరికరం నుండి తొలగించవచ్చు.',
      'permissionsHeader': 'ఆండ్రాయిడ్ అనుమతులు (Permissions)',
      'wakeLockPerm': 'స్క్రీన్ వేక్-లాక్ (WAKE_LOCK)',
      'wakeLockPermDesc':
          'పూజ లేదా పఠనం సమయంలో స్క్రీన్ ఆపివేయబడకుండా ఉంచడానికి ఉపయోగపడుతుంది.',
      'negativePermissionCard':
          'పూర్తిగా సురక్షితం: ఈ యాప్ మీ లొకేషన్, కెమెరా, మైక్రోఫోన్ లేదా కాంటాక్ట్‌ల అనుమతిని ఎప్పుడూ అడగదు.',
      'legalHeader': 'చట్టపరమైన పత్రాలు & మూలాలు',
      'canonicalAttribution': 'శాస్త్రోక్త మూలాలు (Canonical Sources)',
      'canonicalAttributionDesc':
          'వేదవ్యాస, ఆది శంకరాచార్య, తులసీదాస్ ప్రామాణిక గ్రంథాలు',
      'contactHeader': 'సంప్రదింపు & ఫిర్యాదుల పరిష్కారం (Grievance Redressal)',
      'contactOfficerDesc':
          'గోప్యతకు సంబంధించి ఏవైనా సందేహాలుంటే మా Data Protection Officer ను సంప్రదించండి:',
      'copyEmail': 'కాపీ చేయండి',
      'copied': 'ఇమెయిల్ కాపీ చేయబడింది',
      'termsOfUse': 'వినియోగ నిబంధనలు (Terms of Use)',
      'termsOfUseSub': 'వాణిజ్యేతర ధార్మిక సేవా లైసెన్స్',
      'openSourceSoftware': 'ఓపెన్ సోర్స్ సాఫ్ట్‌వేర్ (Open Source Software)',
      'openSourceSoftwareSub': 'Flutter, Noto Sans, MongoDB Atlas',
      'dataManagementHeader': 'డేటా నిర్వహణ మరియు హక్కులు (User Control)',
      'dataManagementSub': 'GDPR & Digital Personal Data Protection (DPDP)',
      'exportDataBtn': 'డేటాను ఎగుమతి చేయండి',
      'exportDataSub': 'నిత్య నియమ JSON బ్యాకప్',
      'clearDataBtn': 'డేటాను తొలగించండి',
      'clearDataSub': 'అన్ని స్థానిక సెట్టింగ్‌లను రీసెట్ చేయండి',
      'confirmClearTitle': 'మీరు స్థానిక డేటాను తొలగించాలనుకుంటున్నారా?',
      'confirmClearDesc':
          'ఇది మీ సేవ్ చేసిన పఠన సెట్టింగ్‌లు మరియు నిత్య నియమాలను రీసెట్ చేస్తుంది.',
      'cancel': 'రద్దు చేయండి',
      'confirm': 'తొలగించండి',
      'dataClearedSuccess': 'స్థానిక డేటా అంతా విజయవంతంగా తొలగించబడింది.',
      'dataExportSuccess': 'డేటా బ్యాకప్ JSON విజయవంతంగా సిద్ధమైంది.',
      'notificationPerm': 'ఉదయం మరియు సాయంత్రం రిమైండర్‌లు (Notifications)',
      'notificationPermDesc':
          'నిత్య నియమ సమయం మరియు తిథి నోటిఫికేషన్‌ల కోసం అవసరం.',
      'foregroundAudioPerm': 'బ్యాక్‌గ్రౌండ్ ఆడియో సేవ (Foreground Audio)',
      'foregroundAudioPermDesc':
          'యాప్ బ్యాక్‌గ్రౌండ్‌లో ఉన్నప్పుడు కూడా స్తోత్ర ఆడియో వినడానికి.',
      // Semantics Labels & Action Hints
      'semanticsTabHome': 'హోమ్ పేజీ',
      'semanticsTabDeities': 'సర్వ దైవ దర్శనం',
      'semanticsTabLibrary': 'పూర్తి సేకరణ',
      'semanticsTabNiyam': 'రోజువారీ నిత్య నియమం',
      'semanticsTabSearch': 'శోధన పేజీ',
      'semanticsTabSettings': 'సెట్టింగ్‌లు',
      'readWorkHint': 'పూర్తి పాఠం చదవడానికి',
      'openReaderHint': 'పూర్తి పఠన మోడ్‌ను తెరవడానికి',
      'pauseRecitation': 'పారాయణాన్ని పాజ్ చేయండి',
      'playRecitation': 'పారాయణాన్ని ప్రారంభించండి',
      'clearOngoingLabel': 'పారాయణాన్ని ముగించండి',
      'clearOngoingHint': 'కొనసాగుతున్న పారాయణాన్ని తీసివేయడానికి',
      'selectLanguageHint': 'భాషను ఎంచుకోవడానికి',
      'viewDeityWorksHint': 'రచనలను చూడటానికి',
      'semanticsAutoScrollPlay': 'ఆటో-స్క్రోల్ ప్రారంభించండి',
      'semanticsAutoScrollPause': 'ఆటో-స్క్రోల్ పాజ్ చేయండి',
      'semanticsFontDecrease': 'ఫాంట్ పరిమాణాన్ని తగ్గించండి',
      'semanticsFontIncrease': 'ఫాంట్ పరిమాణాన్ని పెంచండి',
      'semanticsBack': 'వెనుకకు వెళ్లండి',
      'semanticsSelectScript': 'లిపిని ఎంచుకోండి',
    },
    'en': {
      'appName': 'ANVAY',
      'appNameSub': 'अन्वय',
      'appTagline': 'Illustrated Indian Story World',
      'tabHome': 'Home',
      'tabWorlds': 'Explore',
      'tabDeities': 'Deities',
      'tabLibrary': 'Library',
      'tabNiyam': 'Nitya Niyam',
      'tabSearch': 'Search',
      'tabSaved': 'Saved',
      'tabSettings': 'Settings',
      'startChanting': 'Start Chanting',
      'recite': 'Recite',
      'offlineReady': '75+ Stories Offline',
      'viewAll': 'View All',
      'categories': 'Sacred Categories',
      'allWorks': 'Complete Library',
      'masterStotras': 'Master Stotras',
      'dualScript': 'Dual Script',
      'morningRoutine': 'Morning Routine',
      'eveningRoutine': 'Evening Routine',
      'offlineStatus': 'Offline Packs Status',
      'searchHint': 'Search: Shiv Tandav, Hanuman Chalisa, Ashtak...',
      'noResults': 'No results found.',
      'languageSettings': 'Language & Reading Preferences',
      'interfaceLanguage': 'App Interface Language (7 Indian + English)',
      'scriptDisplay': 'Sacred Reader Script Display',
      'keepAwake': 'Keep Screen Awake',
      'keepAwakeDesc': 'Screen stays on while reading stories',
      'autoScroll': 'Auto-Scroll Chanting',
      'autoScrollDesc': 'Smooth hands-free scrolling when opening reader',
      'autoSync': 'Auto-Sync 16 Bundled Packs',
      'autoSyncDesc': 'Automatically keep offline devotional packs up to date',
      'poojaMode': 'Pooja Mode',
      'back': 'Back',
      'clear': 'Clear',
      'durationMin': 'min',
      'deitySectionHeader': 'Principal Tradition Deity Explorer',
      'deitySectionSubtitle': 'Choose your deity to find devotional works',
      'deityDarshanHeader': '🌺 Deity Darshan',
      'categoriesSectionHeader': 'Sacred Categories',
      'masterStotrasSectionHeader': 'Popular Master Stotras',
      'dualScriptBadge': 'Dual-Script',
      'libraryTitle': 'Sacred Library',
      'libraryTagline': 'Eternal Mantras, Stotras and Aarti Treasury',
      'searchTitle': 'Search',
      'searchSubtitle': 'Search in Gujarati or English phonetics',
      'nityaNiyamTitle': 'Daily Nitya Niyam & Sadhana',
      'nityaNiyamSubtitle':
          'Your daily morning & evening prayer schedule and offline collection',
      'morningRoutineSection': '🌅 Morning Nitya Niyam (Morning Routine)',
      'eveningRoutineSection': '🪔 Evening Nitya Niyam (Evening Routine)',
      'offlinePackStatus': '💾 Offline Packs Status',
      'allStored': '100% Stored',
      'noWorks': 'No works found.',
      'noStotra': 'No stotra available.',
      'pathProgress': 'Recitation Progress:',
      'shlok': 'Shlok',
      'autoScrollBtn': 'Auto-Scroll',
      'pauseBtn': 'Pause',
      'newDeity': 'New Deity',
      'pathActive': 'Reciting',
      'deityWorks': 'Works',
      'viewDeity': 'View →',
      'sacredQuote': '॥ A pure mind is the highest form of worship ॥',
      'sacredQuoteSub': 'Where there is devotion, the Divine dwells',
      'sadhanaSections': 'Reading Preferences',
      'noPoojaSelected': 'No work selected.',
      'wakeLock': 'Wake-Lock: ',
      'wakeLockOn': 'ON ●',
      'scriptSelect': 'Gujarati',
      'scriptDual': 'Both (Dual)',
      'scriptEnglish': 'English',
      'primaryLang': 'Primary',
      'langAvailable': 'Languages Available',
      'langDesc':
          'The entire app and stotra titles will be shown in the selected language.',
      'scriptOriginal': 'Original Script (Traditional)',
      'routinePaath': 'Prayer Set',
      'minuteShort': 'min',
      'worksCount': 'Works',
      'totalDeities': 'Deities',
      'apiActive':
          'API Connection: Active (MongoDB Atlas Live Sync • 8 Locales)',
      'offlineMode': 'Offline Mode: 16 Packs Stored',
      'serverError': 'Server connection error',
      'cacheError': 'Offline cache unavailable',
      'notFoundError': 'Requested item not found',
      'workNotFound': 'Work not found',
      'deityNotFound': 'Deity not found',
      'loadError': 'Something went wrong',
      'retry': 'Retry',
      'unableToLoadWork': 'Unable to load work',
      'familyShaiva': 'Shaiva Family',
      'familyVaishnava': 'Vaishnava Family',
      'familyShakta': 'Shakta / Devi',
      'familyNavgrah': 'Navgrah',
      'familyOther': 'Other',
      'formStotra': 'Stotra',
      'formAshtak': 'Ashtak',
      'formAarti': 'Aarti',
      'formChalisa': 'Chalisa',
      'formStuti': 'Stuti',
      'formKavach': 'Kavach',
      'formSahastranama': 'Sahasranama',
      'formMantra': 'Mantra',
      'formBhajan': 'Bhajan',
      'categoryAartiSub': 'Evening & morning prayers',
      'categoryChalisaSub': '40-verse sacred hymns',
      'categoryAshtakSub': '8-stanza devotional verses',
      'categoryStotraSub': 'Scriptural master hymns',
      'privacyPolicyTitle': 'Privacy Policy & Data Safety',
      'privacyPolicySub': 'Google Play Store Data Safety Certified',
      'playCertifiedBadge': 'Play Certified',
      'devoteePrivacyPledge': 'Devotee Privacy Pledge',
      'privacyPledgeDesc':
          'ANVAY is fully certified under Google Play Store Data Safety guidelines (Target API 34+). Your sacred chanting and worship data is never collected or sold.',
      'zeroAds': 'Zero Advertisements (Zero Ads)',
      'offlineCapable': '100% Offline Capable',
      'noTracking': 'No Tracking Cookies',
      'secureStorage': 'Secure Local Storage',
      'dataSafetyHeader': 'Google Play Data Safety',
      'noAccountRequired': 'No Account Required',
      'noAccountDesc':
          'Recite all stotras, mantras, and aartis freely without providing any email, password, or phone number.',
      'encryptedInTransit': 'Encrypted in Transit (TLS 1.3 / HTTPS)',
      'encryptedDesc':
          'All requests to our verified endpoints are transmitted using strict HTTPS/TLS cryptographic protection.',
      'dataDeletionRight': 'Complete Data Deletion Right',
      'dataDeletionDesc':
          'Your local preferences and daily niyam routines remain on your device and can be erased anytime.',
      'permissionsHeader': 'Android Permissions Control',
      'wakeLockPerm': 'Screen Wake-Lock (WAKE_LOCK)',
      'wakeLockPermDesc':
          'Used optionally to keep the display illuminated during continuous stotra recitation.',
      'negativePermissionCard':
          'Guaranteed Safe: This app never requests Location, Camera, Microphone, or Contacts access.',
      'legalHeader': 'Legal Documents & Attribution',
      'canonicalAttribution': 'Canonical Sources',
      'canonicalAttributionDesc':
          'Certified scriptures from Maharshi Ved Vyas, Adi Shankaracharya, and Goswami Tulsidas.',
      'contactHeader': 'Contact & Grievance Redressal',
      'contactOfficerDesc':
          'For questions regarding data privacy or canonical scriptural authenticity, contact our Data Protection Officer:',
      'copyEmail': 'Copy Email',
      'copied': 'Email Copied',
      'termsOfUse': 'Terms of Use',
      'termsOfUseSub': 'Non-commercial spiritual service license',
      'openSourceSoftware': 'Open Source Software',
      'openSourceSoftwareSub': 'Flutter, Noto Sans, MongoDB Atlas',
      'dataManagementHeader': 'Data Management & User Rights',
      'dataManagementSub': 'GDPR & Digital Personal Data Protection (DPDP)',
      'exportDataBtn': 'Export Data',
      'exportDataSub': 'Nitya Niyam JSON Backup',
      'clearDataBtn': 'Clear Data',
      'clearDataSub': 'Reset all local preferences',
      'confirmClearTitle': 'Clear Local Data?',
      'confirmClearDesc':
          'This will reset your saved reading settings, bookmarks, and nitya niyam routines.',
      'cancel': 'Cancel',
      'confirm': 'Clear',
      'dataClearedSuccess': 'All local data cleared successfully.',
      'dataExportSuccess': 'Data backup JSON generated successfully.',
      'notificationPerm': 'Morning & Evening Reminders',
      'notificationPermDesc':
          'Used strictly for scheduled prayers and nitya niyam routine alerts.',
      'foregroundAudioPerm': 'Background Audio Service',
      'foregroundAudioPermDesc':
          'Keeps stotra playback alive when the app is minimized or the screen is off.',
      // Semantics Labels & Action Hints
      'semanticsTabHome': 'Home screen',
      'semanticsTabWorlds': 'Story Worlds',
      'semanticsTabDeities': 'Deity Explorer',
      'semanticsTabLibrary': 'Library and Works',
      'semanticsTabNiyam': 'Daily Prayer Routine',
      'semanticsTabSearch': 'Search',
      'semanticsTabSaved': 'Saved stories',
      'semanticsTabSettings': 'Settings',
      'readWorkHint': 'To read full work',
      'openReaderHint': 'To open full reader',
      'pauseRecitation': 'Pause recitation',
      'playRecitation': 'Play recitation',
      'clearOngoingLabel': 'Clear ongoing recitation',
      'clearOngoingHint': 'To dismiss ongoing recitation',
      'selectLanguageHint': 'To select language',
      'viewDeityWorksHint': 'To view works',
      'semanticsAutoScrollPlay': 'Start auto-scroll',
      'semanticsAutoScrollPause': 'Pause auto-scroll',
      'semanticsFontDecrease': 'Decrease font size',
      'semanticsFontIncrease': 'Increase font size',
      'semanticsBack': 'Go back',
      'semanticsSelectScript': 'Select script',
      // KATHA Embedded Storytelling
      'kathaTitle': 'Katha',
      'kathaSubtitle': 'Sacred Indian Storytelling',
      'kathaBannerTitle': 'Katha Arena — Epics, Puranas & Jataka Tales',
      'kathaBannerSubtitle': 'Authentic continuous vertical reading feed',
      'kathaBannerTag': 'Sacred Lore',
      'kathaExploreByUniverse': 'Explore by Universe',
      'kathaExploreSubtitle': 'Authentic epics, puranas and folklore',
      'kathaContinueReading': 'Continue Reading',
      'kathaPercentCompleted': 'completed',
      'kathaKeepReading': 'Keep Reading',
      'kathaReadNext': 'Read Next',
      'kathaStoriesCount': 'Stories',
      'kathaMajorStories': 'Major Stories',
      'kathaComingSoon': 'Coming Soon',
      'kathaVerifiedSource': 'Verified Source',
      'kathaRetellingApproach': 'Retelling Approach & Tradition',
      'kathaBeginReading': 'Begin Reading',
      'kathaFailedToLoad': 'Failed to load story',
      'kathaRetry': 'Retry',
      'kathaSourcesAndFidelity': 'Sources & Fidelity',
      'kathaBookmarks': 'Saved Bookmarks',
      'kathaBookmarksSubtitle': 'Saved stories and excerpts',
      'kathaTabStories': 'Stories',
      'kathaTabExcerpts': 'Excerpts',
      'kathaNoBookmarksYet': 'No stories bookmarked yet.',
      'kathaNoExcerptsYet': 'No excerpts bookmarked yet.',
      'kathaSearchTitle': 'Search Katha',
      'kathaSearchHint': 'Search story title, character or theme...',
      'kathaSemanticsStoryCard': 'Tap to open this sacred story',
      'kathaSemanticsUniverseCard': 'Tap to view stories in this collection',
      'kathaSemanticsBanner':
          'Tap to explore sacred stories from Ramayana, Mahabharata and folklore',
      'kathaSemanticsUnavailable': 'Currently unavailable',
      // KATHA Reader Overhaul Keys
      'kathaReaderSwipeToContinue': 'Swipe up to continue',
      'kathaReaderSwipeForNextStory': 'Swipe up for next story',
      'kathaReaderNextUp': 'NEXT UP',
      'kathaReaderReadNextStory': 'Read Next Story',
      'kathaReaderWisdomUnlocked': 'Wisdom Unlocked!',
      'kathaReaderCompleted': 'Completed',
      'kathaReaderScenesRead': 'Scenes Read',
      'kathaReaderReadAgain': 'Read Again',
      'kathaReaderAllStories': 'All Stories',
      'kathaReaderShareCard': 'Share Story Card',
      'kathaReaderSharing': 'Sharing story...',
      'kathaReaderShareReady': 'Story card is ready to share!',
      'kathaReaderSaveScene': 'Save',
      'kathaReaderBookmarkScene': 'Bookmark scene',
      'kathaReaderRemoveBookmark': 'Remove bookmark',
      'kathaReaderShare': 'Share',
      'kathaReaderAdjustFont': 'Adjust font size',
      'kathaReaderReport': 'Report',
      'kathaReaderReportIssue': 'Report issue',
      'kathaReaderClose': 'Close reader',
      'kathaReaderCloseCompletion': 'Close completion',
    },
  };

  static String getLocalizedString(String key, [String? languageCode]) {
    final code = languageCode ?? 'en';
    final langMap =
        _bundledValues[code] ?? _bundledValues['en'] ?? _bundledValues['gu']!;
    return langMap[key] ??
        _bundledValues['en']?[key] ??
        _bundledValues['gu']?[key] ??
        key;
  }

  String translate(String key) {
    if (_customOverrides.containsKey(key)) {
      return _customOverrides[key]!;
    }
    final langMap =
        _bundledValues[locale.languageCode] ??
        _bundledValues['en'] ??
        _bundledValues['gu']!;
    return langMap[key] ??
        storyStrings[locale.languageCode]?[key] ??
        _bundledValues['en']?[key] ??
        storyStrings['en']?[key] ??
        _bundledValues['gu']?[key] ??
        key;
  }

  /// A story-screen string from [storyStrings], with `{name}` filled in.
  String story(String key, [Map<String, Object> args = const {}]) {
    var text = translate(key);
    for (final entry in args.entries) {
      text = text.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return text;
  }

  // Strongly typed convenience accessors
  String get appName => translate('appName');
  String get appNameSub => translate('appNameSub');
  String get appTagline => translate('appTagline');
  String get tabHome => translate('tabHome');
  String get tabWorlds => translate('tabWorlds');
  String get tabDeities => translate('tabDeities');
  String get tabLibrary => translate('tabLibrary');
  String get tabNiyam => translate('tabNiyam');
  String get tabSearch => translate('tabSearch');
  String get tabSaved => translate('tabSaved');
  String get tabSettings => translate('tabSettings');
  String get startChanting => translate('startChanting');
  String get recite => translate('recite');
  String get offlineReady => translate('offlineReady');
  String get viewAll => translate('viewAll');
  String get categories => translate('categories');
  String get allWorks => translate('allWorks');
  String get masterStotras => translate('masterStotras');
  String get dualScript => translate('dualScript');
  String get morningRoutine => translate('morningRoutine');
  String get eveningRoutine => translate('eveningRoutine');
  String get offlineStatus => translate('offlineStatus');
  String get searchHint => translate('searchHint');
  String get noResults => translate('noResults');
  String get languageSettings => translate('languageSettings');
  String get interfaceLanguage => translate('interfaceLanguage');
  String get scriptDisplay => translate('scriptDisplay');
  String get keepAwake => translate('keepAwake');
  String get keepAwakeDesc => translate('keepAwakeDesc');
  String get autoScroll => translate('autoScroll');
  String get autoScrollDesc => translate('autoScrollDesc');
  String get autoSync => translate('autoSync');
  String get autoSyncDesc => translate('autoSyncDesc');
  String get poojaMode => translate('poojaMode');
  String get back => translate('back');
  String get clear => translate('clear');
  String get durationMin => translate('durationMin');
  // Section headers & new UI keys
  String get deitySectionHeader => translate('deitySectionHeader');
  String get deitySectionSubtitle => translate('deitySectionSubtitle');
  String get deityDarshanHeader => translate('deityDarshanHeader');
  String get categoriesSectionHeader => translate('categoriesSectionHeader');
  String get masterStotrasSectionHeader =>
      translate('masterStotrasSectionHeader');
  String get dualScriptBadge => translate('dualScriptBadge');
  String get libraryTitle => translate('libraryTitle');
  String get libraryTagline => translate('libraryTagline');
  String get searchTitle => translate('searchTitle');
  String get searchSubtitle => translate('searchSubtitle');
  String get nityaNiyamTitle => translate('nityaNiyamTitle');
  String get nityaNiyamSubtitle => translate('nityaNiyamSubtitle');
  String get morningRoutineSection => translate('morningRoutineSection');
  String get eveningRoutineSection => translate('eveningRoutineSection');
  String get offlinePackStatus => translate('offlinePackStatus');
  String get allStored => translate('allStored');
  String get noWorks => translate('noWorks');
  String get noStotra => translate('noStotra');
  String get pathProgress => translate('pathProgress');
  String get shlok => translate('shlok');
  String get autoScrollBtn => translate('autoScrollBtn');
  String get pauseBtn => translate('pauseBtn');
  String get newDeity => translate('newDeity');
  String get pathActive => translate('pathActive');
  String get deityWorks => translate('deityWorks');
  String get viewDeity => translate('viewDeity');
  String get sacredQuote => translate('sacredQuote');
  String get sacredQuoteSub => translate('sacredQuoteSub');
  String get sadhanaSections => translate('sadhanaSections');
  String get noPoojaSelected => translate('noPoojaSelected');
  String get wakeLock => translate('wakeLock');
  String get wakeLockOn => translate('wakeLockOn');
  String get scriptSelect => translate('scriptSelect');
  String get scriptDual => translate('scriptDual');
  String get scriptEnglish => translate('scriptEnglish');
  String get primaryLang => translate('primaryLang');
  String get langAvailable => translate('langAvailable');
  String get langDesc => translate('langDesc');
  String get scriptOriginal => translate('scriptOriginal');
  String get routinePaath => translate('routinePaath');
  String get minuteShort => translate('minuteShort');
  String get worksCount => translate('worksCount');
  String get totalDeities => translate('totalDeities');
  String get apiActive => translate('apiActive');
  String get offlineMode => translate('offlineMode');
  String get serverError => translate('serverError');
  String get cacheError => translate('cacheError');
  String get notFoundError => translate('notFoundError');
  String get workNotFound => translate('workNotFound');
  String get deityNotFound => translate('deityNotFound');
  String get loadError => translate('loadError');
  String get retry => translate('retry');
  String get unableToLoadWork => translate('unableToLoadWork');

  String get familyShaiva => translate('familyShaiva');
  String get familyVaishnava => translate('familyVaishnava');
  String get familyShakta => translate('familyShakta');
  String get familyNavgrah => translate('familyNavgrah');
  String get familyOther => translate('familyOther');

  String familyName(String family) {
    switch (family.toLowerCase()) {
      case 'shaiva':
        return familyShaiva;
      case 'vaishnava':
        return familyVaishnava;
      case 'shakta':
        return familyShakta;
      case 'navgrah':
        return familyNavgrah;
      case 'other':
      default:
        return familyOther;
    }
  }

  String get formStotra => translate('formStotra');
  String get formAshtak => translate('formAshtak');
  String get formAarti => translate('formAarti');
  String get formChalisa => translate('formChalisa');
  String get formStuti => translate('formStuti');
  String get formKavach => translate('formKavach');
  String get formSahastranama => translate('formSahastranama');
  String get formMantra => translate('formMantra');
  String get formBhajan => translate('formBhajan');

  String get categoryAartiSub => translate('categoryAartiSub');
  String get categoryChalisaSub => translate('categoryChalisaSub');
  String get categoryAshtakSub => translate('categoryAshtakSub');
  String get categoryStotraSub => translate('categoryStotraSub');

  String formName(String formId) {
    switch (formId.toLowerCase()) {
      case 'stotra':
        return formStotra;
      case 'ashtak':
        return formAshtak;
      case 'aarti':
        return formAarti;
      case 'chalisa':
        return formChalisa;
      case 'stuti':
        return formStuti;
      case 'kavach':
        return formKavach;
      case 'sahastranama':
        return formSahastranama;
      case 'mantra':
        return formMantra;
      case 'bhajan':
        return formBhajan;
      default:
        return formId;
    }
  }

  String get privacyPolicyTitle => translate('privacyPolicyTitle');
  String get privacyPolicySub => translate('privacyPolicySub');
  String get playCertifiedBadge => translate('playCertifiedBadge');
  String get devoteePrivacyPledge => translate('devoteePrivacyPledge');
  String get privacyPledgeDesc => translate('privacyPledgeDesc');
  String get zeroAds => translate('zeroAds');
  String get offlineCapable => translate('offlineCapable');
  String get noTracking => translate('noTracking');
  String get secureStorage => translate('secureStorage');
  String get dataSafetyHeader => translate('dataSafetyHeader');
  String get noAccountRequired => translate('noAccountRequired');
  String get noAccountDesc => translate('noAccountDesc');
  String get encryptedInTransit => translate('encryptedInTransit');
  String get encryptedDesc => translate('encryptedDesc');
  String get dataDeletionRight => translate('dataDeletionRight');
  String get dataDeletionDesc => translate('dataDeletionDesc');
  String get permissionsHeader => translate('permissionsHeader');
  String get wakeLockPerm => translate('wakeLockPerm');
  String get wakeLockPermDesc => translate('wakeLockPermDesc');
  String get negativePermissionCard => translate('negativePermissionCard');
  String get legalHeader => translate('legalHeader');
  String get canonicalAttribution => translate('canonicalAttribution');
  String get canonicalAttributionDesc => translate('canonicalAttributionDesc');
  String get contactHeader => translate('contactHeader');
  String get contactOfficerDesc => translate('contactOfficerDesc');
  String get copyEmail => translate('copyEmail');
  String get copied => translate('copied');
  String get termsOfUse => translate('termsOfUse');
  String get termsOfUseSub => translate('termsOfUseSub');
  String get openSourceSoftware => translate('openSourceSoftware');
  String get openSourceSoftwareSub => translate('openSourceSoftwareSub');
  String get dataManagementHeader => translate('dataManagementHeader');
  String get dataManagementSub => translate('dataManagementSub');
  String get exportDataBtn => translate('exportDataBtn');
  String get exportDataSub => translate('exportDataSub');
  String get clearDataBtn => translate('clearDataBtn');
  String get clearDataSub => translate('clearDataSub');
  String get confirmClearTitle => translate('confirmClearTitle');
  String get confirmClearDesc => translate('confirmClearDesc');
  String get cancel => translate('cancel');
  String get confirm => translate('confirm');
  String get dataClearedSuccess => translate('dataClearedSuccess');
  String get dataExportSuccess => translate('dataExportSuccess');
  String get notificationPerm => translate('notificationPerm');
  String get notificationPermDesc => translate('notificationPermDesc');
  String get foregroundAudioPerm => translate('foregroundAudioPerm');
  String get foregroundAudioPermDesc => translate('foregroundAudioPermDesc');

  // Semantics & Accessibility
  String get semanticsTabHome => translate('semanticsTabHome');
  String get semanticsTabWorlds => translate('semanticsTabWorlds');
  String get semanticsTabDeities => translate('semanticsTabDeities');
  String get semanticsTabLibrary => translate('semanticsTabLibrary');
  String get semanticsTabNiyam => translate('semanticsTabNiyam');
  String get semanticsTabSearch => translate('semanticsTabSearch');
  String get semanticsTabSaved => translate('semanticsTabSaved');
  String get semanticsTabSettings => translate('semanticsTabSettings');
  String get readWorkHint => translate('readWorkHint');
  String get openReaderHint => translate('openReaderHint');
  String get pauseRecitation => translate('pauseRecitation');
  String get playRecitation => translate('playRecitation');
  String get clearOngoingLabel => translate('clearOngoingLabel');
  String get clearOngoingHint => translate('clearOngoingHint');
  String get selectLanguageHint => translate('selectLanguageHint');
  String get viewDeityWorksHint => translate('viewDeityWorksHint');
  String get semanticsAutoScrollPlay => translate('semanticsAutoScrollPlay');
  String get semanticsAutoScrollPause => translate('semanticsAutoScrollPause');
  String get semanticsFontDecrease => translate('semanticsFontDecrease');
  String get semanticsFontIncrease => translate('semanticsFontIncrease');
  String get semanticsBack => translate('semanticsBack');
  String get semanticsSelectScript => translate('semanticsSelectScript');

  // KATHA Embedded Storytelling
  String get kathaTitle => translate('kathaTitle');
  String get kathaSubtitle => translate('kathaSubtitle');
  String get kathaBannerTitle => translate('kathaBannerTitle');
  String get kathaBannerSubtitle => translate('kathaBannerSubtitle');
  String get kathaBannerTag => translate('kathaBannerTag');
  String get kathaExploreByUniverse => translate('kathaExploreByUniverse');
  String get kathaExploreSubtitle => translate('kathaExploreSubtitle');
  String get kathaContinueReading => translate('kathaContinueReading');
  String get kathaPercentCompleted => translate('kathaPercentCompleted');
  String get kathaKeepReading => translate('kathaKeepReading');
  String get kathaReadNext => translate('kathaReadNext');
  String get kathaStoriesCount => translate('kathaStoriesCount');
  String get kathaMajorStories => translate('kathaMajorStories');
  String get kathaComingSoon => translate('kathaComingSoon');
  String get kathaVerifiedSource => translate('kathaVerifiedSource');
  String get kathaRetellingApproach => translate('kathaRetellingApproach');
  String get kathaBeginReading => translate('kathaBeginReading');
  String get kathaFailedToLoad => translate('kathaFailedToLoad');
  String get kathaRetry => translate('kathaRetry');
  String get kathaSourcesAndFidelity => translate('kathaSourcesAndFidelity');
  String get kathaBookmarks => translate('kathaBookmarks');
  String get kathaBookmarksSubtitle => translate('kathaBookmarksSubtitle');
  String get kathaTabStories => translate('kathaTabStories');
  String get kathaTabExcerpts => translate('kathaTabExcerpts');
  String get kathaNoBookmarksYet => translate('kathaNoBookmarksYet');
  String get kathaNoExcerptsYet => translate('kathaNoExcerptsYet');
  String get kathaSearchTitle => translate('kathaSearchTitle');
  String get kathaSearchHint => translate('kathaSearchHint');
  String get kathaSemanticsStoryCard => translate('kathaSemanticsStoryCard');
  String get kathaSemanticsUniverseCard =>
      translate('kathaSemanticsUniverseCard');
  String get kathaSemanticsBanner => translate('kathaSemanticsBanner');
  String get kathaSemanticsUnavailable =>
      translate('kathaSemanticsUnavailable');

  // KATHA Reader Overhaul Getters
  String get kathaReaderSwipeToContinue =>
      translate('kathaReaderSwipeToContinue');
  String get kathaReaderSwipeForNextStory =>
      translate('kathaReaderSwipeForNextStory');
  String get kathaReaderNextUp => translate('kathaReaderNextUp');
  String get kathaReaderReadNextStory => translate('kathaReaderReadNextStory');
  String get kathaReaderWisdomUnlocked =>
      translate('kathaReaderWisdomUnlocked');
  String get kathaReaderCompleted => translate('kathaReaderCompleted');
  String get kathaReaderScenesRead => translate('kathaReaderScenesRead');
  String get kathaReaderReadAgain => translate('kathaReaderReadAgain');
  String get kathaReaderAllStories => translate('kathaReaderAllStories');
  String get kathaReaderShareCard => translate('kathaReaderShareCard');
  String get kathaReaderSharing => translate('kathaReaderSharing');
  String get kathaReaderShareReady => translate('kathaReaderShareReady');
  String get kathaReaderSaveScene => translate('kathaReaderSaveScene');
  String get kathaReaderSavedScene => translate('kathaReaderSavedScene');
  String get kathaReaderBookmarkScene => translate('kathaReaderBookmarkScene');
  String get kathaReaderRemoveBookmark =>
      translate('kathaReaderRemoveBookmark');
  String get kathaReaderShare => translate('kathaReaderShare');
  String get kathaReaderAdjustFont => translate('kathaReaderAdjustFont');
  String get kathaReaderReport => translate('kathaReaderReport');
  String get kathaReaderReportIssue => translate('kathaReaderReportIssue');
  String get kathaReaderClose => translate('kathaReaderClose');
  String get kathaReaderCloseCompletion =>
      translate('kathaReaderCloseCompletion');
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocale.supportedLocales.any(
      (l) => l.languageCode == locale.languageCode,
    );
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
