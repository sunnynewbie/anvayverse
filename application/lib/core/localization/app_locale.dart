import 'package:material_ui/material_ui.dart';

/// Representation of a supported devotional language in ANVAY
class AppLocaleItem {
  final String code;
  final String nativeName;
  final String englishName;
  final String script;
  final bool isIndian;
  final bool isPrimary;
  final Locale locale;

  const AppLocaleItem({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.script,
    required this.isIndian,
    this.isPrimary = false,
    required this.locale,
  });
}

/// Registry of 7 Indian Languages + English (Total 8 Languages)
abstract final class AppLocale {
  static const AppLocaleItem gujarati = AppLocaleItem(
    code: 'gu',
    nativeName: 'ગુજરાતી',
    englishName: 'Gujarati',
    script: 'gu',
    isIndian: true,
    isPrimary: false,
    locale: Locale('gu'),
  );

  static const AppLocaleItem hindi = AppLocaleItem(
    code: 'hi',
    nativeName: 'हिन्दी',
    englishName: 'Hindi',
    script: 'deva',
    isIndian: true,
    locale: Locale('hi'),
  );

  static const AppLocaleItem sanskrit = AppLocaleItem(
    code: 'sa',
    nativeName: 'संस्कृतम्',
    englishName: 'Sanskrit',
    script: 'deva',
    isIndian: true,
    locale: Locale('sa'),
  );

  static const AppLocaleItem marathi = AppLocaleItem(
    code: 'mr',
    nativeName: 'मराठी',
    englishName: 'Marathi',
    script: 'deva',
    isIndian: true,
    locale: Locale('mr'),
  );

  static const AppLocaleItem bengali = AppLocaleItem(
    code: 'bn',
    nativeName: 'বাংলা',
    englishName: 'Bengali',
    script: 'beng',
    isIndian: true,
    locale: Locale('bn'),
  );

  static const AppLocaleItem tamil = AppLocaleItem(
    code: 'ta',
    nativeName: 'தமிழ்',
    englishName: 'Tamil',
    script: 'tamld',
    isIndian: true,
    locale: Locale('ta'),
  );

  static const AppLocaleItem telugu = AppLocaleItem(
    code: 'te',
    nativeName: 'తెలుగు',
    englishName: 'Telugu',
    script: 'telu',
    isIndian: true,
    locale: Locale('te'),
  );

  static const AppLocaleItem english = AppLocaleItem(
    code: 'en',
    nativeName: 'English',
    englishName: 'English',
    script: 'latn',
    isIndian: false,
    isPrimary: true,
    locale: Locale('en'),
  );

  /// All 8 supported languages (English + 7 Indian)
  static const List<AppLocaleItem> all = [
    english,
    gujarati,
    hindi,
    sanskrit,
    marathi,
    bengali,
    tamil,
    telugu,
  ];

  /// List of Locales for MaterialApp supportedLocales
  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('sa'),
    Locale('mr'),
    Locale('bn'),
    Locale('ta'),
    Locale('te'),
  ];

  static AppLocaleItem findByCode(String code) {
    return all.firstWhere(
      (item) => item.code.toLowerCase() == code.toLowerCase(),
      orElse: () => english,
    );
  }

  static AppLocaleItem findByLocale(Locale locale) {
    return findByCode(locale.languageCode);
  }
}

