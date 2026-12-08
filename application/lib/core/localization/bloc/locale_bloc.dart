import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../network/dio_client.dart';
import '../app_locale.dart';
import 'locale_event.dart';
import 'locale_state.dart';

export 'locale_event.dart';
export 'locale_state.dart';

class LocaleBloc extends Bloc<LocaleEvent, LocaleState> {
  static const String _kPrefLocaleKey = 'app_language_code';
  static const String _kPrefStoryKey = 'story_language_code';
  final DioClient? dioClient;

  LocaleBloc({this.dioClient}) : super(LocaleState(locale: const Locale('en'))) {
    on<LoadSavedLocaleEvent>((event, emit) async {
      var next = LocaleState(locale: const Locale('en'));
      try {
        final prefs = await SharedPreferences.getInstance();
        final savedCode = prefs.getString(_kPrefLocaleKey);
        next = LocaleState(
          locale: savedCode != null && savedCode.isNotEmpty
              ? AppLocale.findByCode(savedCode).locale
              : const Locale('en'),
          storyChoice: prefs.getString(_kPrefStoryKey),
        );
      } catch (_) {}
      _apply(next, emit);
    });

    on<ChangeLocaleEvent>((event, emit) async {
      _apply(LocaleState(locale: event.locale, storyChoice: state.storyChoice), emit);
      await _save(_kPrefLocaleKey, event.locale.languageCode);
    });

    on<ChangeStoryLanguageEvent>((event, emit) async {
      _apply(LocaleState(locale: state.locale, storyChoice: event.languageCode), emit);
      await _save(_kPrefStoryKey, event.languageCode);
    });
  }

  /// The server answers in the language stories are read in.
  void _apply(LocaleState next, Emitter<LocaleState> emit) {
    dioClient?.setLanguage(next.storyLanguage);
    emit(next);
  }

  Future<void> _save(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {}
  }
}

