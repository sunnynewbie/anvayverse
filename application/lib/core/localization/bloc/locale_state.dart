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
  String get storyLanguage =>
      storyChoice ??
      switch (locale.languageCode) {
        'gu' || 'hi' || 'en' => locale.languageCode,
        'sa' || 'mr' => 'hi',
        _ => 'gu',
      };

  @override
  List<Object?> get props => [locale, storyChoice];
}

