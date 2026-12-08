import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
