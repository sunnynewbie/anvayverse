import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

abstract class LocaleEvent extends Equatable {
  const LocaleEvent();

  @override
  List<Object?> get props => [];
}

class LoadSavedLocaleEvent extends LocaleEvent {
  const LoadSavedLocaleEvent();
}

class ChangeLocaleEvent extends LocaleEvent {
  final Locale locale;

  const ChangeLocaleEvent(this.locale);

  @override
  List<Object?> get props => [locale];
}

class ChangeStoryLanguageEvent extends LocaleEvent {
  final String languageCode;

  const ChangeStoryLanguageEvent(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}
