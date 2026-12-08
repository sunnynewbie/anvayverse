import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktivaani/core/localization/app_locale.dart';
import 'package:bhaktivaani/core/localization/app_localizations.dart';
import 'package:bhaktivaani/core/localization/fallback_localizations_delegate.dart';

void main() {
  group('AppLocalizations across all 8 supported languages', () {
    final supportedCodes = ['en', 'gu', 'hi', 'sa', 'mr', 'bn', 'ta', 'te'];

    test('All 8 locales are registered in AppLocale', () {
      expect(AppLocale.supportedLocales.length, 8);
      for (final code in supportedCodes) {
        final found = AppLocale.findByCode(code);
        expect(found.code, code);
      }
    });

    for (final code in supportedCodes) {
      test('Language [$code] provides all core navigation & app strings', () {
        final l10n = AppLocalizations(Locale(code));
        expect(l10n.appName.isNotEmpty, isTrue);
        expect(l10n.tabHome.isNotEmpty, isTrue);
        expect(l10n.tabDeities.isNotEmpty, isTrue);
        expect(l10n.tabLibrary.isNotEmpty, isTrue);
        expect(l10n.tabNiyam.isNotEmpty, isTrue);
        expect(l10n.tabSearch.isNotEmpty, isTrue);
        expect(l10n.startChanting.isNotEmpty, isTrue);
        expect(l10n.recite.isNotEmpty, isTrue);
        expect(l10n.allWorks.isNotEmpty, isTrue);
      });

      test('Language [$code] provides complete localized error messages', () {
        final l10n = AppLocalizations(Locale(code));
        expect(l10n.serverError.isNotEmpty, isTrue);
        expect(l10n.cacheError.isNotEmpty, isTrue);
        expect(l10n.notFoundError.isNotEmpty, isTrue);
        expect(l10n.workNotFound.isNotEmpty, isTrue);
        expect(l10n.deityNotFound.isNotEmpty, isTrue);
        expect(l10n.loadError.isNotEmpty, isTrue);
        expect(l10n.retry.isNotEmpty, isTrue);
        expect(l10n.unableToLoadWork.isNotEmpty, isTrue);
      });

      test('Language [$code] provides localized semantics labels and hints', () {
        final l10n = AppLocalizations(Locale(code));
        expect(l10n.semanticsTabHome.isNotEmpty, isTrue);
        expect(l10n.semanticsTabDeities.isNotEmpty, isTrue);
        expect(l10n.semanticsTabLibrary.isNotEmpty, isTrue);
        expect(l10n.semanticsTabNiyam.isNotEmpty, isTrue);
        expect(l10n.semanticsTabSearch.isNotEmpty, isTrue);
        expect(l10n.semanticsTabSettings.isNotEmpty, isTrue);
        expect(l10n.readWorkHint.isNotEmpty, isTrue);
        expect(l10n.openReaderHint.isNotEmpty, isTrue);
        expect(l10n.pauseRecitation.isNotEmpty, isTrue);
        expect(l10n.playRecitation.isNotEmpty, isTrue);
        expect(l10n.clearOngoingLabel.isNotEmpty, isTrue);
        expect(l10n.clearOngoingHint.isNotEmpty, isTrue);
        expect(l10n.selectLanguageHint.isNotEmpty, isTrue);
        expect(l10n.viewDeityWorksHint.isNotEmpty, isTrue);
        expect(l10n.semanticsAutoScrollPlay.isNotEmpty, isTrue);
        expect(l10n.semanticsAutoScrollPause.isNotEmpty, isTrue);
        expect(l10n.semanticsFontDecrease.isNotEmpty, isTrue);
        expect(l10n.semanticsFontIncrease.isNotEmpty, isTrue);
        expect(l10n.semanticsBack.isNotEmpty, isTrue);
        expect(l10n.semanticsSelectScript.isNotEmpty, isTrue);
      });
    }

    test('AppLocalizations.getLocalizedString returns translation for given locale', () {
      expect(AppLocalizations.getLocalizedString('serverError', 'en'), 'Server connection error');
      expect(AppLocalizations.getLocalizedString('serverError', 'gu'), 'સર્વર જોડાણમાં ક્ષતિ આવી છે');
      expect(AppLocalizations.getLocalizedString('serverError', 'hi'), 'सर्वर कनेक्शन त्रुटि');
      expect(AppLocalizations.getLocalizedString('workNotFound', 'en'), 'Work not found');
      expect(AppLocalizations.getLocalizedString('workNotFound', 'gu'), 'રચના મળી નથી');
      expect(AppLocalizations.getLocalizedString('retry', 'ta'), 'மீண்டும் முயற்சிக்கவும்');
      expect(AppLocalizations.getLocalizedString('retry', 'te'), 'మళ్ళీ ప్రయత్నించండి');
      expect(AppLocalizations.getLocalizedString('retry', 'bn'), 'আবার চেষ্টা করুন');
      expect(AppLocalizations.getLocalizedString('retry', 'mr'), 'पुन्हा प्रयत्न करा');
      expect(AppLocalizations.getLocalizedString('retry', 'sa'), 'पुनः प्रयतताम्');
    });

    test('AppLocalizations falls back cleanly for unknown keys', () {
      final l10n = AppLocalizations(const Locale('gu'));
      expect(l10n.translate('non_existent_key_12345'), 'non_existent_key_12345');
    });
  });

  group('Fallback Delegates for Sanskrit (sa)', () {
    test('FallbackMaterialLocalizationsDelegate supports sa and falls back to hi', () async {
      const delegate = FallbackMaterialLocalizationsDelegate();
      expect(delegate.isSupported(const Locale('sa')), isTrue);
      expect(delegate.isSupported(const Locale('en')), isFalse);

      final materialLoc = await delegate.load(const Locale('sa'));
      expect(materialLoc, isNotNull);
      // Hindi fallback provides valid Material button labels
      expect(materialLoc.okButtonLabel, isNotEmpty);
      expect(materialLoc.cancelButtonLabel, isNotEmpty);
    });

    test('FallbackCupertinoLocalizationsDelegate supports sa', () async {
      const delegate = FallbackCupertinoLocalizationsDelegate();
      expect(delegate.isSupported(const Locale('sa')), isTrue);
      expect(delegate.isSupported(const Locale('gu')), isFalse);

      final cupertinoLoc = await delegate.load(const Locale('sa'));
      expect(cupertinoLoc, isNotNull);
      expect(cupertinoLoc.todayLabel, isNotEmpty);
    });
  });
}
