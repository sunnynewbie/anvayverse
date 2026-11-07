import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktivaani/features/deities/domain/entities/deity_entity.dart';
import 'package:bhaktivaani/features/library/domain/entities/label_entity.dart';

void main() {
  group('Multilingual Entity Localization Tests', () {
    const fullLabel = LabelEntity(
      gu: 'હનુમાન ચાલીસા',
      gujlish: 'Hanuman Chalisa',
      hi: 'हनुमान चालीसा',
      sa: 'हनुमच्चालीसा',
      mr: 'हनुमान चालीसा',
      bn: 'হনুমান চালিসা',
      ta: 'ஹனுமான் சாலிசா',
      te: 'హనుమాన్ చాలీసా',
      en: 'Hanuman Chalisa',
    );

    test('LabelEntity returns specific language text when available', () {
      expect(fullLabel.forLocale('gu'), 'હનુમાન ચાલીસા');
      expect(fullLabel.forLocale('hi'), 'हनुमान चालीसा');
      expect(fullLabel.forLocale('sa'), 'हनुमच्चालीसा');
      expect(fullLabel.forLocale('mr'), 'हनुमान चालीसा');
      expect(fullLabel.forLocale('bn'), 'হনুমান চালিসা');
      expect(fullLabel.forLocale('ta'), 'ஹனுமான் சாலிசா');
      expect(fullLabel.forLocale('te'), 'హనుమాన్ చాలీసా');
      expect(fullLabel.forLocale('en'), 'Hanuman Chalisa');
    });

    test('LabelEntity falls back gracefully when specific language translation is missing', () {
      const partialLabel = LabelEntity(
        gu: 'દુર્ગા આરતી',
        gujlish: 'Durga Aarti',
      );

      expect(partialLabel.forLocale('hi'), 'Durga Aarti');
      expect(partialLabel.forLocale('sa'), 'Durga Aarti');
      expect(partialLabel.forLocale('bn'), 'Durga Aarti');
      expect(partialLabel.forLocale('ta'), 'Durga Aarti');
      expect(partialLabel.forLocale('te'), 'Durga Aarti');
      expect(partialLabel.forLocale('en'), 'Durga Aarti');
      expect(partialLabel.forLocale('gu'), 'દુર્ગા આરતી');
    });

    const deity = DeityEntity(
      id: 'hanuman',
      gu: 'હનુમાનજી',
      gujlish: 'Hanuman',
      hi: 'हनुमान जी',
      sa: 'हनुमान्',
      mr: 'हनुमान',
      bn: 'হনুমান',
      ta: 'ஹனுமான்',
      te: 'హనుమంతుడు',
      en: 'Lord Hanuman',
      icon: '🚩',
      family: 'vaishnava',
    );

    test('DeityEntity returns localized name for each locale', () {
      expect(deity.nameForLocale('gu'), 'હનુમાનજી');
      expect(deity.nameForLocale('hi'), 'हनुमान जी');
      expect(deity.nameForLocale('sa'), 'हनुमान्');
      expect(deity.nameForLocale('mr'), 'हनुमान');
      expect(deity.nameForLocale('bn'), 'হনুমান');
      expect(deity.nameForLocale('ta'), 'ஹனுமான்');
      expect(deity.nameForLocale('te'), 'హనుమంతుడు');
      expect(deity.nameForLocale('en'), 'Lord Hanuman');
    });

    test('DeityEntity falls back to gujlish or gu if translation missing', () {
      const partialDeity = DeityEntity(
        id: 'surya',
        gu: 'સૂર્યદેવ',
        gujlish: 'Surya',
        icon: '☀️',
        family: 'navgrah',
      );

      expect(partialDeity.nameForLocale('en'), 'Surya');
      expect(partialDeity.nameForLocale('hi'), 'Surya');
      expect(partialDeity.nameForLocale('gu'), 'સૂર્યદેવ');
    });
  });
}

