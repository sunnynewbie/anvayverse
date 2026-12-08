import 'package:bhaktivaani/features/katha/domain/entities/content_block.dart';
import 'package:bhaktivaani/features/katha/domain/entities/segment.dart';
import 'package:bhaktivaani/features/katha/domain/entities/source.dart';
import 'package:bhaktivaani/features/katha/domain/entities/story.dart';
import 'package:bhaktivaani/features/katha/domain/entities/universe.dart';

abstract final class KathaMockData {
  static const List<KathaSource> valmikiRamayanaSources = [
    KathaSource(
      id: 'src-valmiki-1',
      workTitle: 'Valmiki Ramayana (વાલ્મીકિ રામાયણ)',
      traditionOrVersion: 'Valmiki Sanskrit Tradition',
      edition: 'Critical Edition, Oriental Institute Baroda',
      translator: 'Traditional recension / Shrimad Valmikiya Ramayanam',
      publisherOrRepository: 'Gita Press Gorakhpur / Oriental Institute Baroda',
      publicationYear: 1960,
      licenceName: 'Public Domain',
      publicDomainStatus: true,
      notes: 'Standard Classical Valmiki Ramayana text with authentic sargas.',
      passageReference: 'Bala Kanda, Sarga 18-19',
      relevanceNote: 'Covers the sacred descent and early virtues of Shri Rama.',
    ),
    KathaSource(
      id: 'src-ramcharitmanas-1',
      workTitle: 'Ramcharitmanas (રામચરિતમાનસ)',
      traditionOrVersion: 'Goswami Tulsidas Avadhi Tradition',
      edition: 'Kalyan Edition',
      translator: 'Gita Press editorial board',
      publisherOrRepository: 'Gita Press Gorakhpur',
      publicationYear: 1938,
      licenceName: 'Public Domain',
      publicDomainStatus: true,
      notes: 'Bhakti tradition emphasizing divine compassion and leela.',
      passageReference: 'Bala Kanda, Chaupai 190-205',
      relevanceNote: 'Bala Charitra and divine presence of Prabhu Shri Ram.',
    ),
  ];

  static const List<KathaUniverse> universes = [
    KathaUniverse(
      id: 'u-ramayana',
      slug: 'ramayana',
      titleEn: 'Ramayana',
      titleGu: 'રામાયણ',
      titleHi: 'रामायण',
      shortDescriptionEn: 'The sacred journey of Dharma, Shri Rama, Devi Sita, and Shri Hanuman.',
      shortDescriptionGu: 'ધર્મ, મર્યાદા પુરુષોત્તમ શ્રી રામ, સીતા માતા અને હનુમાનજીની અમૃતમય ગાથા.',
      shortDescriptionHi: 'धर्म, मर्यादा पुरुषोत्तम श्री राम, माता सीता और श्री हनुमान की पावन गाथा।',
      longDescriptionEn:
          'Composed by Maharshi Valmiki, Ramayana is the ancient epic reflecting the victory of righteous conduct over ignorance, duty towards parents and society, and unwavering devotion.',
      longDescriptionGu:
          'મહર્ષિ વાલ્મીકિ દ્વારા રચિત રામાયણ એ આદિકાવ્ય છે જે માનવ જીવનમાં ધર્મ, કર્તવ્ય, ભક્તિ અને સત્યના વિજયનો અખંડ સંદેશ આપે છે.',
      longDescriptionHi:
          'महर्षि वाल्मीकि द्वारा रचित रामायण आदिकाव्य है, जो धर्म, कर्तव्य, मर्यादा और सत्य की विजय का शाश्वत संदेश देता है।',
      coverAssetUrl: 'assets/images/deities/d04_ram.png',
      displayOrder: 1,
      status: KathaContentStatus.published,
      storiesCount: 3,
    ),
    KathaUniverse(
      id: 'u-mahabharata',
      slug: 'mahabharata',
      titleEn: 'Mahabharata',
      titleGu: 'મહાભારત',
      titleHi: 'महाभारत',
      shortDescriptionEn: 'The supreme epic of truth, karma, Kurukshetra, and Shrimad Bhagavad Gita.',
      shortDescriptionGu: 'કુરુક્ષેત્રનું મહાસંગ્રામ, કર્મનો સિદ્ધાંત અને શ્રીકૃષ્ણનું ગીતા જ્ઞાન.',
      shortDescriptionHi: 'कुरुक्षेत्र का महासंग्राम, कर्म का सिद्धांत और भगवान श्रीकृष्ण का गीता ज्ञान।',
      longDescriptionEn:
          'Composed by Maharshi Ved Vyasa, the Mahabharata explores the depths of dharma, human dilemmas, and the divine wisdom of Shri Krishna on the battlefield of Kurukshetra.',
      longDescriptionGu:
          'મહર્ષિ વેદવ્યાસ રચિત મહાભારત એ જીવન, કર્મ અને મોક્ષનું ગહન દર્શન છે. કુરુક્ષેત્રની રણભૂમિ પર ભગવાન શ્રીકૃષ્ણ દ્વારા અર્જુનને આપવામાં આવેલ ગીતાબોધ સમગ્ર જગત માટે અમૃત સમાન છે.',
      longDescriptionHi:
          'महर्षि वेदव्यास रचित महाभारत जीवन, कर्म और मुक्ति का शाश्वत दर्शन है। श्रीकृष्ण का पावन गीता उपदेश आज भी मानव जाति का मार्गदर्शन करता है।',
      coverAssetUrl: 'assets/images/deities/d05_krishna.png',
      displayOrder: 2,
      status: KathaContentStatus.published,
      storiesCount: 2,
    ),
    KathaUniverse(
      id: 'u-puranas',
      slug: 'puranas',
      titleEn: 'Puranas & Shiv Leela',
      titleGu: 'પુરાણો અને શિવ લીલા',
      titleHi: 'पुराण एवं शिव लीला',
      shortDescriptionEn: 'Divine chronicles of Mahadev, Devi Shakti, and ancient sages.',
      shortDescriptionGu: 'દેવાધિદેવ મહાદેવ, જગદંબા આદ્યશક્તિ અને પવિત્ર ઋષિમુનિઓની અમૃત ગાથાઓ.',
      shortDescriptionHi: 'देवाधिदेव महादेव, भगवती शक्ति और ऋषियों की पावन लीलाएं।',
      longDescriptionEn:
          'Sacred narratives from Shiva Purana, Devi Bhagavata, and Vishnu Purana narrating the cosmic balance and eternal devotion.',
      longDescriptionGu:
          'શિવ પુરાણ અને દેવી ભાગવતમાંથી સંકલિત પવિત્ર પ્રસંગો, જે શ્રદ્ધા, તપસ્યા અને ભક્તિના સાચા મર્મનું દર્શન કરાવે છે.',
      longDescriptionHi:
          'शिव पुराण और देवी भागवत से संकलित पावन कथाएं, जो तप, भक्ति और सत्य का दर्शन कराती हैं।',
      coverAssetUrl: 'assets/images/heroes/hero_somvar_sandhya_shiv_tandav.png',
      displayOrder: 3,
      status: KathaContentStatus.published,
      storiesCount: 1,
    ),
    KathaUniverse(
      id: 'u-ancient-wisdom',
      slug: 'ancient-wisdom',
      titleEn: 'Ancient Wisdom & Folklore',
      titleGu: 'પંચતંત્ર અને લોકકથાઓ',
      titleHi: 'पंचतंत्र एवं लोककथाएं',
      shortDescriptionEn: 'Timeless moral lessons, Panchatantra allegories, and Indian cultural folklore.',
      shortDescriptionGu: 'પંચતંત્રની નીતિકથાઓ, વિદુર નીતિ અને પ્રાચીન ભારતીય સંસ્કાર કથાઓ.',
      shortDescriptionHi: 'पंचतंत्र की नीतिकथाएं, विदुर नीति और प्राचीन प्रेरक गाथाएं।',
      coverAssetUrl: 'assets/images/deities/d01_ganesh.png',
      displayOrder: 4,
      status: KathaContentStatus.published,
      storiesCount: 1,
    ),
  ];

  static const List<KathaStory> stories = [
    KathaStory(
      id: 'story-ram-balakanda',
      universeId: 'u-ramayana',
      slug: 'ram-janma-balya-charitra',
      titleEn: 'Birth and Childhood of Shri Rama',
      titleGu: 'શ્રી રામ જન્મ અને બાલ્ય ચરિત્ર',
      titleHi: 'श्री राम जन्म और बाल्य चरित्र',
      introductionEn:
          'In the prosperous city of Ayodhya on the sacred banks of Sarayu, King Dasharatha performs the Putrakameshti Yajna, leading to the divine advent of Shri Rama and his brothers.',
      introductionGu:
          'સરયૂ નદીના પવિત્ર તટે વસેલી સમૃદ્ધ અયોધ્યા નગરીમાં મહારાજા દશરથના પુત્રકામેષ્ટિ યજ્ઞ બાદ ચારેય રાજકુમારોનો પાવન આવિર્ભાવ અને તેમનું સંસ્કારમય બાલ્યકાળ.',
      introductionHi:
          'सरयू के पावन तट पर स्थित अयोध्या में महाराज दशरथ के पुत्रकामेष्टि यज्ञ के उपरांत प्रभु श्री राम और उनके भाइयों का पावन प्राकट्य।',
      retellingNoteEn:
          'This retelling harmonizes the historical sequence of Maharshi Valmiki Ramayana (Bala Kanda) with the devotional grace of Goswami Tulsidas Ramcharitmanas, preserving authentic events and character virtues.',
      retellingNoteGu:
          'આ સંકલન મહર્ષિ વાલ્મીકિ રામાયણના બાલકાંડ અને ગોસ્વામી તુલસીદાસજીના રામચરિતમાનસના આધારે સત્ય ઘટનાક્રમ અને મર્યાદાને અક્ષુણ્ણ રાખીને સરળ ભાષામાં પ્રસ્તુત કરવામાં આવ્યું છે.',
      retellingNoteHi:
          'यह प्रस्तुति वाल्मीकि रामायण एवं रामचरितमानस के आधार पर प्रामाणिक घटनाओं और मर्यादा को सुरक्षित रखते हुए सरल भाषा में प्रस्तुत की गई है।',
      coverAssetUrl: 'assets/images/deities/d04_ram.png',
      displayOrder: 1,
      status: KathaContentStatus.published,
      contentVersion: 1,
      totalSegments: 3,
      sources: valmikiRamayanaSources,
    ),
    KathaStory(
      id: 'story-sita-swayamvar',
      universeId: 'u-ramayana',
      slug: 'sita-swayamvar-dhanush-bhang',
      titleEn: 'Sita Swayamvar & The Pinaka Bow',
      titleGu: 'સીતા સ્વયંવર અને ધનુર્ભંગ',
      titleHi: 'सीता स्वयंवर एवं धनुर्भंग',
      introductionEn:
          'Accompanying Brahmarshi Vishwamitra to protect the sacred yajnas, Rama and Lakshmana arrive in Mithila, where King Janaka has placed the formidable Shiva Dhanush for Sita’s swayamvar.',
      introductionGu:
          'બ્રહ્મર્ષિ વિશ્વામિત્ર સાથે યજ્ઞરક્ષા બાદ શ્રી રામ અને લક્ષ્મણ જનકપુર પધારે છે, જ્યાં શિવજીના ત્રિપુરાંતક પિનાક ધનુષની પ્રત્યંચા ચઢાવી શ્રી રામ વૈદેહીનું પાણિગ્રહણ કરે છે.',
      introductionHi:
          'महर्षि विश्वामित्र के साथ मिथिला पधारे श्री राम द्वारा भगवान शिव के पिनाक धनुष का संधान और जानकी जी का वरण।',
      retellingNoteEn:
          'Follows the Valmiki Ramayana Bala Kanda sargas 66-67 and Ramcharitmanas.',
      retellingNoteGu:
          'વાલ્મીકિ રામાયણ બાલકાંડ સર્ગ ૬૬-૬૭ અને તુલસીદાસજીના રામચરિતમાનસ પર આધારિત પ્રમાણિત કથા.',
      retellingNoteHi:
          'वाल्मीकि रामायण बालकाण्ड एवं रामचरितमानस पर आधारित प्रामाणिक कथा।',
      coverAssetUrl: 'assets/images/deities/d04_ram.png',
      displayOrder: 2,
      status: KathaContentStatus.published,
      contentVersion: 1,
      totalSegments: 2,
      sources: valmikiRamayanaSources,
    ),
    KathaStory(
      id: 'story-hanuman-milan',
      universeId: 'u-ramayana',
      slug: 'shri-ram-hanuman-milan',
      titleEn: 'The Meeting at Rishyamukha',
      titleGu: 'શ્રી રામ અને હનુમાનજીનું પાવન મિલન',
      titleHi: 'श्री राम एवं हनुमान जी का पावन मिलन',
      introductionEn:
          'On the slopes of Mount Rishyamukha, Shri Hanuman approaches the two radiant brothers disguised as a learned Brahmin, marking the eternal bond of Master and Devotee.',
      introductionGu:
          'ઋષ્યમૂક પર્વતની તળેટીમાં બ્રાહ્મણ વેશ ધરીને હનુમાનજી ભગવાન શ્રી રામ અને લક્ષ્મણજીની ઓળખ મેળવવા પહોંચે છે, જ્યાં ભક્ત અને ભગવાનનું અમર મિલન થાય છે.',
      introductionHi:
          'ऋष्यमूक पर्वत के समीप विप्र रूप में हनुमान जी का प्रभु श्री राम से पावन साक्षात्कार।',
      retellingNoteEn:
          'Grounded in Kishkindha Kanda, preserving the precise dialogues and mutual reverence.',
      retellingNoteGu:
          'કિષ્કિંધા કાંડ સર્ગ ૨-૪ ના આધાર પર નિર્મિત.',
      retellingNoteHi:
          'किष्किंधा काण्ड के आधार पर प्रस्तुत।',
      coverAssetUrl: 'assets/images/deities/d06_hanuman.png',
      displayOrder: 3,
      status: KathaContentStatus.published,
      contentVersion: 1,
      totalSegments: 2,
      sources: valmikiRamayanaSources,
    ),
    KathaStory(
      id: 'story-gita-upadesh',
      universeId: 'u-mahabharata',
      slug: 'geeta-updesh-kurukshetra',
      titleEn: 'The Song Divine: Gita on Kurukshetra',
      titleGu: 'કુરુક્ષેત્રમાં ગીતા જ્ઞાન - કર્મયોગ',
      titleHi: 'कुरुक्षेत्र में पावन गीता उपदेश',
      introductionEn:
          'Between the two massive armies at Kurukshetra, Arjuna sinks into sorrow. Yogeshwar Shri Krishna reveals the eternal truth of the soul, duty, and detachment.',
      introductionGu:
          'કુરુક્ષેત્રના સંગ્રામમાં સ્વજનોના મોહથી વ્યાકુળ થયેલા ધનંજય અર્જુનને યોગેશ્વર શ્રીકૃષ્ણ અમર આત્મા, નિષ્કામ કર્મ અને પરમ ધર્મનું રહસ્ય પ્રગટ કરે છે.',
      introductionHi:
          'कुरुक्षेत्र में मोहग्रस्त अर्जुन को योगेश्वर श्रीकृष्ण द्वारा निष्काम कर्म और आत्मज्ञान का पावन उपदेश।',
      retellingNoteEn:
          'Drawn directly from Mahabharata Bhishma Parva chapters 23 to 40.',
      retellingNoteGu:
          'મહાભારતના ભીષ્મ પર્વના અધ્યાય ૨૩ થી ૪૦ પર આધારિત.',
      retellingNoteHi:
          'महाभारत भीष्म पर्व के आधार पर प्रस्तुत।',
      coverAssetUrl: 'assets/images/deities/d05_krishna.png',
      displayOrder: 1,
      status: KathaContentStatus.published,
      contentVersion: 1,
      totalSegments: 2,
      sources: valmikiRamayanaSources,
    ),
  ];

  static const Map<String, List<KathaSegment>> segmentsByStoryId = {
    'story-ram-balakanda': [
      KathaSegment(
        id: 'seg-ram-bala-1',
        storyId: 'story-ram-balakanda',
        canonicalSegmentKey: 'ayodhya-putrakameshti-yajna',
        displayOrder: 1,
        titleEn: '1. The Putrakameshti Yajna of King Dasharatha',
        titleGu: '૧. મહારાજા દશરથનો પુત્રકામેષ્ટિ યજ્ઞ',
        titleHi: '१. महाराज दशरथ का पुत्रकामेष्टि यज्ञ',
        localizedBlocks: {
          'gu': [
            KathaContentBlock(
              id: 'blk-g-1',
              type: ContentBlockType.heading,
              text: 'અયોધ્યાપુરીમાં ચિંતા અને યજ્ઞ સંકલ્પ',
            ),
            KathaContentBlock(
              id: 'blk-g-2',
              type: ContentBlockType.paragraph,
              text:
                  'સરયૂ નદીના તટે વસેલી અયોધ્યા નગરી સમસ્ત ગુણો અને ઐશ્વર્યથી પરિપૂર્ણ હતી. ઈક્ષ્વાકુ વંશના રાજા દશરથ સદા પ્રજાપાલક અને ધર્મનિષ્ઠ હતા. પરંતુ તેમના અંતરમાં એક માત્ર દુઃખ વંશને આગળ વધારનાર પુત્રરત્ન ન હોવાનું હતું.',
            ),
            KathaContentBlock(
              id: 'blk-g-3',
              type: ContentBlockType.illustration,
              assetUrl: 'assets/images/deities/d04_ram.png',
              altText: 'અયોધ્યાના મહારાજા દશરથ અને મહર્ષિ વસિષ્ઠ પુત્રકામેષ્ટિ યજ્ઞની મંત્રણા કરતા.',
              caption: 'અયોધ્યાના રાજદરબારમાં યજ્ઞનો શુભ સંકલ્પ',
            ),
            KathaContentBlock(
              id: 'blk-g-4',
              type: ContentBlockType.paragraph,
              text:
                  'રાજગુરુ મહર્ષિ વસિષ્ઠની સલાહથી, તપોનિધિ ઋષ્યશૃંગ મુનિના આચાર્યપદે પુત્રકામેષ્ટિ મહાયજ્ઞ સંપન્ન કરવામાં આવ્યો. અગ્નિદેવે સ્વયં પ્રગટ થઈને દિવ્ય પાયસ (ખીર) આપ્યું, જેને રાણી કૌશલ્યા, સુમિત્રા અને કૈકેયીએ શ્રદ્ધાપૂર્વક ગ્રહણ કર્યું.',
            ),
            KathaContentBlock(
              id: 'blk-g-5',
              type: ContentBlockType.quote,
              text: 'તતો યજ્ઞે સમાપ્તે તુ ઋતૂનાં ષટ્ સમત્યયુઃ। તતશ્ચ દ્વાદશે માસે ચૈત્રે નાવમિકે તિથૌ॥',
              attribution: 'વાલ્મીકિ રામાયણ, બાલકાંડ ૧૮.૮',
            ),
          ],
          'en': [
            KathaContentBlock(
              id: 'blk-e-1',
              type: ContentBlockType.heading,
              text: 'Sorrow in Ayodhya and the Divine Resolution',
            ),
            KathaContentBlock(
              id: 'blk-e-2',
              type: ContentBlockType.paragraph,
              text:
                  'On the holy banks of Sarayu stood Ayodhya, an epitome of virtue and splendor. King Dasharatha ruled with profound wisdom and care for his subjects. Yet, one sorrow lingered in his heart: the lack of an heir to carry forward the noble Ikshvaku lineage.',
            ),
            KathaContentBlock(
              id: 'blk-e-3',
              type: ContentBlockType.illustration,
              assetUrl: 'assets/images/deities/d04_ram.png',
              altText: 'King Dasharatha consulting Sage Vasishtha for the Putrakameshti Yajna.',
              caption: 'Consultation with Royal Preceptor Vasishtha',
            ),
            KathaContentBlock(
              id: 'blk-e-4',
              type: ContentBlockType.paragraph,
              text:
                  'Guided by Maharshi Vasishtha, the King invited the austere Sage Rishyashringa to officiate the Putrakameshti Yajna. From the sacred fire emerged the Lord of Fire presenting divine celestial payasam, which was devoutly shared among Queens Kausalya, Kaikeyi, and Sumitra.',
            ),
            KathaContentBlock(
              id: 'blk-e-5',
              type: ContentBlockType.quote,
              text: 'After the completion of the sacred rites, on the auspicious ninth day of the bright fortnight of Chaitra, the divine manifestation approached.',
              attribution: 'Valmiki Ramayana, Bala Kanda 18.8',
            ),
          ],
          'hi': [
            KathaContentBlock(
              id: 'blk-h-1',
              type: ContentBlockType.heading,
              text: 'अयोध्या में विचार और महायज्ञ का संकल्प',
            ),
            KathaContentBlock(
              id: 'blk-h-2',
              type: ContentBlockType.paragraph,
              text:
                  'सरयू तट पर स्थित परम पावन अयोध्या नगरी में महाराज दशरथ धर्मपूर्वक राज्य कर रहे थे। समस्त संपदा होने पर भी संतान न होने की चिंता उन्हें सताती थी।',
            ),
            KathaContentBlock(
              id: 'blk-h-3',
              type: ContentBlockType.illustration,
              assetUrl: 'assets/images/deities/d04_ram.png',
              altText: 'अयोध्या में पुत्रकामेष्टि यज्ञ की पावन अग्नि।',
              caption: 'पुत्रकामेष्टि यज्ञ का शुभारंभ',
            ),
            KathaContentBlock(
              id: 'blk-h-4',
              type: ContentBlockType.paragraph,
              text:
                  'गुरु वसिष्ठ की आज्ञा से महर्षि ऋष्यश्रृंग द्वारा पुत्रकामेष्टि यज्ञ संपन्न हुआ और अग्निदेव ने साक्षात प्रकट होकर दिव्य खीर प्रदान की।',
            ),
          ],
        },
        sources: valmikiRamayanaSources,
      ),
      KathaSegment(
        id: 'seg-ram-bala-2',
        storyId: 'story-ram-balakanda',
        canonicalSegmentKey: 'chaitra-navami-shri-ram-janma',
        displayOrder: 2,
        titleEn: '2. The Divine Manifestation on Chaitra Navami',
        titleGu: '૨. ચૈત્ર સુદ નોમ અને શ્રી રામનો પાવન આવિર્ભાવ',
        titleHi: '२. चैत्र नवमी एवं श्री राम का पावन प्राकट्य',
        localizedBlocks: {
          'gu': [
            KathaContentBlock(
              id: 'blk-g-6',
              type: ContentBlockType.heading,
              text: 'ચૈત્ર માસની શુભ ઘડી અને દિવ્ય આનંદ',
            ),
            KathaContentBlock(
              id: 'blk-g-7',
              type: ContentBlockType.paragraph,
              text:
                  'વસંત ઋતુનો મનોહર સમય હતો. ચૈત્ર માસના શુક્લ પક્ષની નવમી તિથિએ, પુનર્વસુ નક્ષત્ર અને કર્ક લગ્નમાં માતા કૌશલ્યાના ઉદરેથી પરબ્રહ્મ શ્રી રામચંદ્રજીનું પ્રાગટ્ય થયું. સમસ્ત પ્રકૃતિ પુલકિત થઈ ઊઠી, મંદ સુગંધિત પવન વહેવા લાગ્યો અને આકાશમાંથી દેવતાઓએ પુષ્પવૃષ્ટિ કરી.',
            ),
            KathaContentBlock(
              id: 'blk-g-8',
              type: ContentBlockType.illustration,
              assetUrl: 'assets/images/deities/d04_ram.png',
              altText: 'માતા કૌશલ્યાના ખોળામાં બાળપ્રભુ શ્રી રામનું રમણીય સ્વરૂપ.',
              caption: 'અયોધ્યામાં મંગળ ગાન અને બાળ રામનું દર્શન',
            ),
            KathaContentBlock(
              id: 'blk-g-9',
              type: ContentBlockType.paragraph,
              text:
                  'ત્યારબાદ કૈકેયીના ઉદરેથી ભરતજી તથા સુમિત્રાના ઉદરેથી લક્ષ્મણ અને શત્રુઘ્નજીનો જન્મ થયો. સમગ્ર અયોધ્યાપુરી આનંદના સાગરમાં લીન થઈ ગઈ. ઘર-ઘરે તોરણો બંધાયા અને મહારાજા દશરથે અઢળક દાન આપ્યું.',
            ),
            KathaContentBlock(
              id: 'blk-g-10',
              type: ContentBlockType.quote,
              text: 'ભયે પ્રગટ કૃપાલા દીનદયાલા કૌસલ્યા હિતકારી। હરષિત મહતારી મુનિ મન હારી અદ્ભુત રૂપ બિચારી॥',
              attribution: 'ગોસ્વામી તુલસીદાસ, રામચરિતમાનસ બાલકાંડ',
            ),
          ],
          'en': [
            KathaContentBlock(
              id: 'blk-e-6',
              type: ContentBlockType.heading,
              text: 'The Blessed Auspicious Hour of Descent',
            ),
            KathaContentBlock(
              id: 'blk-e-7',
              type: ContentBlockType.paragraph,
              text:
                  'On the sacred ninth day of the bright fortnight of Chaitra, when the sun was radiant in the noon sky and Punarvasu constellation held sway, Queen Kausalya gave birth to the embodiment of righteousness, Shri Rama. Fragrant breezes whispered through Ayodhya as celestial beings showered lotus petals from the skies.',
            ),
            KathaContentBlock(
              id: 'blk-e-8',
              type: ContentBlockType.illustration,
              assetUrl: 'assets/images/deities/d04_ram.png',
              altText: 'Baby Rama in Queen Kausalyas palace.',
              caption: 'Divine joy across the palaces of Ayodhya',
            ),
            KathaContentBlock(
              id: 'blk-e-9',
              type: ContentBlockType.paragraph,
              text:
                  'Subsequently, Queen Kaikeyi gave birth to Bharata, and Queen Sumitra was blessed with Lakshmana and Shatrughna. The entire kingdom danced in unceasing festive jubilation, as generous alms were bestowed upon all people.',
            ),
          ],
          'hi': [
            KathaContentBlock(
              id: 'blk-h-5',
              type: ContentBlockType.paragraph,
              text:
                  'चैत्र शुक्ल नवमी के परम पावन दिन माता कौशल्या की गोद में मर्यादा पुरुषोत्तम श्री राम का प्राकट्य हुआ। संपूर्ण ब्रह्मांड में मंगलमय आनंद छा गया।',
            ),
          ],
        },
        sources: valmikiRamayanaSources,
      ),
      KathaSegment(
        id: 'seg-ram-bala-3',
        storyId: 'story-ram-balakanda',
        canonicalSegmentKey: 'gurukula-shiksha-maryada',
        displayOrder: 3,
        titleEn: '3. Gurukula Education and Early Virtues',
        titleGu: '૩. ગુરુકુળ શિક્ષણ અને ભ્રાતૃપ્રેમ',
        titleHi: '३. गुरुकुल शिक्षा एवं भ्रातृप्रेम',
        localizedBlocks: {
          'gu': [
            KathaContentBlock(
              id: 'blk-g-11',
              type: ContentBlockType.heading,
              text: 'વિદ્યાભ્યાસ અને અદ્ભુત સંસ્કાર',
            ),
            KathaContentBlock(
              id: 'blk-g-12',
              type: ContentBlockType.paragraph,
              text:
                  'ચારેય રાજકુમારો બાળપણથી જ એકબીજા પ્રત્યે અતૂટ પ્રેમ રાખતા હતા. લક્ષ્મણજી સદા શ્રી રામની સેવામાં તત્પર રહેતા, અને શત્રુઘ્નજી ભરતજીની સાથે. યોગ્ય ઉંમરે મહર્ષિ વસિષ્ઠના આશ્રમમાં તેમનો યજ્ઞોપવીત સંસ્કાર થયો અને વેદો, ધનુર્વેદ તથા નીતિશાસ્ત્રનું અધ્યયન આરંભાયું.',
            ),
            KathaContentBlock(
              id: 'blk-g-13',
              type: ContentBlockType.paragraph,
              text:
                  'અલ્પ સમયમાં જ શ્રી રામે સર્વ શાસ્ત્રોમાં નિપુણતા પ્રાપ્ત કરી. તેમની વિનમ્રતા, સદ્ગુણો અને ગુરુભક્તિ જોઈ ગુરુ વસિષ્ઠ તથા પ્રજાજનો અત્યંત પ્રસન્ન થયા. આમ, મર્યાદાના સૂર્ય શ્રી રામ અયોધ્યાના પ્રાણરૂપ બન્યા.',
            ),
          ],
          'en': [
            KathaContentBlock(
              id: 'blk-e-10',
              type: ContentBlockType.paragraph,
              text:
                  'The four princes grew in deep mutual affection. Lakshmana remained ever dedicated to Rama, while Shatrughna accompanied Bharata. Under Sage Vasishtha, they mastered the Vedic scriptures, diplomacy, and the science of archery, conducting themselves with peerless humility.',
            ),
          ],
          'hi': [
            KathaContentBlock(
              id: 'blk-h-6',
              type: ContentBlockType.paragraph,
              text:
                  'गुरु वसिष्ठ के आश्रम में चारों राजकुमारों ने वेद, नीति और धनुर्विद्या की संपूर्ण शिक्षा प्राप्त की। श्री राम का भ्रातृप्रेम और विनय समस्त संसार के लिए आदर्श बना।',
            ),
          ],
        },
        sources: valmikiRamayanaSources,
      ),
    ],
  };

  static List<KathaSegment> getSegmentsForStory(String storyId) {
    if (segmentsByStoryId.containsKey(storyId)) {
      return segmentsByStoryId[storyId]!;
    }
    // Return default story segments as graceful fallback for other mock stories
    return segmentsByStoryId['story-ram-balakanda'] ?? [];
  }
}
