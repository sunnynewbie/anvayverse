import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../app_locale.dart';

class LocaleState extends Equatable {
  final Locale locale;
  final AppLocaleItem currentItem;

  LocaleState({required this.locale})
      : currentItem = AppLocale.findByLocale(locale);

  @override
  List<Object?> get props => [locale];
}

