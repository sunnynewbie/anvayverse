import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktivaani/core/utils/indic_transliterator.dart';

void main() {
  group('IndicTransliterator', () {
    const gujaratiVerse = 'જય આદ્યાશક્તિ મા જય આદ્યાશક્તિ ।';
    const hanumanVerse = 'આરતી કીજે હનુમાન લલા કી,';

    test('returns original text for Gujarati and English', () {
      expect(IndicTransliterator.transliterate(gujaratiVerse, 'gu'), equals(gujaratiVerse));
      expect(IndicTransliterator.transliterate(gujaratiVerse, 'en'), equals(gujaratiVerse));
    });

    test('transliterates Gujarati to Devanagari for Hindi, Sanskrit, Marathi', () {
      final hindiDeva = IndicTransliterator.transliterate(gujaratiVerse, 'hi');
      expect(hindiDeva, equals('जय आद्याशक्ति मा जय आद्याशक्ति ।'));

      final sanskritDeva = IndicTransliterator.transliterate(gujaratiVerse, 'sa');
      expect(sanskritDeva, equals('जय आद्याशक्ति मा जय आद्याशक्ति ।'));

      final marathiDeva = IndicTransliterator.transliterate(hanumanVerse, 'mr');
      expect(marathiDeva, equals('आरती कीजे हनुमान लला की,'));
    });

    test('transliterates Gujarati to Bengali', () {
      final bengali = IndicTransliterator.transliterate(hanumanVerse, 'bn');
      expect(bengali, contains('হনুমান'));
    });

    test('transliterates Gujarati to Telugu', () {
      final telugu = IndicTransliterator.transliterate(gujaratiVerse, 'te');
      expect(telugu, equals('జయ ఆద్యాశక్తి మా జయ ఆద్యాశక్తి ।'));
    });

    test('handles empty strings gracefully', () {
      expect(IndicTransliterator.transliterate('', 'hi'), isEmpty);
    });
  });
}
