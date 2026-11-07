import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Fallback MaterialLocalizations delegate for Sanskrit ('sa') and other
/// Indic locales that Flutter's GlobalMaterialLocalizations does not natively ship.
///
/// Sanskrit uses Devanagari script, so falling back to Hindi ('hi') provides
/// natural script-appropriate labels for Material widgets (OK, Cancel, pickers, etc.).
class FallbackMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate();

  static const Set<String> _unsupportedLocales = {'sa'};

  @override
  bool isSupported(Locale locale) =>
      _unsupportedLocales.contains(locale.languageCode);

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    return GlobalMaterialLocalizations.delegate.load(const Locale('hi'));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<MaterialLocalizations> old) =>
      false;
}

/// Fallback CupertinoLocalizations delegate for Sanskrit ('sa') and other
/// Indic locales that Flutter's GlobalCupertinoLocalizations does not natively ship.
class FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  static const Set<String> _unsupportedLocales = {'sa'};

  @override
  bool isSupported(Locale locale) =>
      _unsupportedLocales.contains(locale.languageCode);

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    return GlobalCupertinoLocalizations.delegate.load(const Locale('hi'));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<CupertinoLocalizations> old) =>
      false;
}

