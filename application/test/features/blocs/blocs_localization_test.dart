import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhaktivaani/core/localization/bloc/locale_bloc.dart';

void main() {
  test('LocaleBloc default locale is English and updates to Gujarati', () async {
    final bloc = LocaleBloc();
    expect(bloc.state.locale, const Locale('en'));

    bloc.add(const ChangeLocaleEvent(Locale('gu')));
    await expectLater(
      bloc.stream,
      emits(predicate<LocaleState>((s) => s.locale.languageCode == 'gu')),
    );
  });

  test('story language follows the app language until the reader picks one', () async {
    SharedPreferences.setMockInitialValues({});
    final bloc = LocaleBloc();
    Future<void> send(LocaleEvent event) async {
      bloc.add(event);
      await bloc.stream.first;
    }

    await send(const ChangeLocaleEvent(Locale('mr')));
    expect(bloc.state.storyLanguage, 'hi');

    await send(const ChangeStoryLanguageEvent('gu'));
    expect(bloc.state.locale, const Locale('mr'));
    expect(bloc.state.storyLanguage, 'gu');

    await send(const ChangeLocaleEvent(Locale('en')));
    expect(bloc.state.storyLanguage, 'gu');

    final reopened = LocaleBloc()..add(const LoadSavedLocaleEvent());
    final saved = await reopened.stream.first;
    expect(saved.locale, const Locale('en'));
    expect(saved.storyLanguage, 'gu');
  });
}
