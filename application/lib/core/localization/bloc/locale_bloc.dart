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
  final DioClient? dioClient;

  LocaleBloc({this.dioClient}) : super(LocaleState(locale: const Locale('en'))) {
    on<LoadSavedLocaleEvent>((event, emit) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final savedCode = prefs.getString(_kPrefLocaleKey);
        if (savedCode != null && savedCode.isNotEmpty) {
          final item = AppLocale.findByCode(savedCode);
          dioClient?.setLanguage(item.code);
          emit(LocaleState(locale: item.locale));
          return;
        }
      } catch (_) {}
      dioClient?.setLanguage('en');
      emit(LocaleState(locale: const Locale('en')));
    });

    on<ChangeLocaleEvent>((event, emit) async {
      dioClient?.setLanguage(event.locale.languageCode);
      emit(LocaleState(locale: event.locale));
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_kPrefLocaleKey, event.locale.languageCode);
      } catch (_) {}
    });
  }
}

