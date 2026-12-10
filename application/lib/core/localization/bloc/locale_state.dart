import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import '../app_locale.dart';

class LocaleState extends Equatable {
  final Locale locale;
  final AppLocaleItem currentItem;

  /// The story language the reader picked; null while stories follow the app.
  final String? storyChoice;

  LocaleState({required this.locale, this.storyChoice})
      : currentItem = AppLocale.findByLocale(locale);

  /// The language stories are shown in. Stories are told in Gujarati, Hindi and
  /// English; other app languages borrow the closest of these.
  String get storyLanguage => storyChoice ?? storyLanguageFor(locale);

  static String storyLanguageFor(Locale locale) => switch (locale.languageCode) {
        'gu' || 'hi' || 'en' => locale.languageCode,
        'sa' || 'mr' => 'hi',
        _ => 'gu',
      };

  /// Whether stories come in this language or a close one, rather than being
  /// a stand-in chosen for it.
  static bool hasStories(Locale locale) =>
      const {'gu', 'hi', 'en', 'sa', 'mr'}.contains(locale.languageCode);

  @override
  List<Object?> get props => [locale, storyChoice];
}

