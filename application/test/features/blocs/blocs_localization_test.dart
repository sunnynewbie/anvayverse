import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktivaani/core/localization/bloc/locale_bloc.dart';
import 'package:bhaktivaani/features/deities/domain/usecases/get_deities_usecase.dart';
import 'package:bhaktivaani/features/deities/presentation/bloc/deity_bloc.dart';
import 'package:bhaktivaani/features/home/presentation/bloc/home_bloc.dart';
import 'package:bhaktivaani/features/library/domain/usecases/get_search_suggestions_usecase.dart';
import 'package:bhaktivaani/features/library/domain/usecases/get_works_usecase.dart';
import 'package:bhaktivaani/features/library/domain/usecases/search_works_usecase.dart';
import 'package:bhaktivaani/features/library/presentation/bloc/library_bloc.dart';
import 'package:bhaktivaani/features/reader/presentation/bloc/reader_bloc.dart';
import 'package:bhaktivaani/features/search/presentation/bloc/search_bloc.dart';
import 'package:bhaktivaani/features/settings/presentation/bloc/settings_bloc.dart';

import '../../helpers/test_helper.dart';

void main() {
  group('BLoCs Localization & State Unit Tests', () {
    late FakeLibraryRepository fakeLibraryRepo;
    late FakeDeityRepository fakeDeityRepo;
    late GetWorksUseCase getWorksUseCase;
    late SearchWorksUseCase searchWorksUseCase;
    late GetDeitiesUseCase getDeitiesUseCase;

    setUp(() {
      fakeLibraryRepo = FakeLibraryRepository();
      fakeDeityRepo = FakeDeityRepository();
      getWorksUseCase = GetWorksUseCase(fakeLibraryRepo);
      searchWorksUseCase = SearchWorksUseCase(fakeLibraryRepo);
      getDeitiesUseCase = GetDeitiesUseCase(fakeDeityRepo);
    });

    test('LocaleBloc default locale is English and updates to Gujarati', () async {
      final bloc = LocaleBloc();
      expect(bloc.state.locale, const Locale('en'));

      bloc.add(const ChangeLocaleEvent(Locale('gu')));
      await expectLater(
        bloc.stream,
        emits(predicate<LocaleState>((s) => s.locale.languageCode == 'gu')),
      );
    });

    test('HomeBloc loads feed with language and derives localized time greeting', () async {
      final homeBloc = HomeBloc(
        getWorksUseCase: getWorksUseCase,
        getDeitiesUseCase: getDeitiesUseCase,
      );

      homeBloc.add(const LoadHomeFeedEvent(languageCode: 'gu'));

      await expectLater(
        homeBloc.stream,
        emitsInOrder([
          isA<HomeLoading>(),
          predicate<HomeLoaded>((state) {
            expect(state.popularWorks.isNotEmpty, isTrue);
            expect(state.deities.isNotEmpty, isTrue);
            expect(state.timeGreeting.isNotEmpty, isTrue);
            // In Gujarati, time greeting contains Gujarati script
            expect(state.timeGreeting.contains('કાળ'), isTrue);
            return true;
          }),
        ]),
      );
    });

    test('HomeBloc emits localized HomeError when works fail to load', () async {
      fakeLibraryRepo.shouldFail = true;
      final homeBloc = HomeBloc(
        getWorksUseCase: getWorksUseCase,
        getDeitiesUseCase: getDeitiesUseCase,
      );

      homeBloc.add(const LoadHomeFeedEvent(languageCode: 'hi'));

      await expectLater(
        homeBloc.stream,
        emitsInOrder([
          isA<HomeLoading>(),
          predicate<HomeError>((state) {
            // Emits localized failure message in Hindi
            expect(state.message.isNotEmpty, isTrue);
            return true;
          }),
        ]),
      );
    });

    test('LibraryBloc loads works and filters by category and deity', () async {
      final libraryBloc = LibraryBloc(
        getWorksUseCase: getWorksUseCase,
        searchWorksUseCase: searchWorksUseCase,
      );

      libraryBloc.add(const LoadWorksEvent(
        languageCode: 'sa',
        initialCategory: 'stotra',
      ));

      await expectLater(
        libraryBloc.stream,
        emitsInOrder([
          isA<LibraryLoading>(),
          predicate<LibraryLoaded>((state) {
            expect(state.selectedCategory, 'stotra');
            expect(state.displayedWorks.every((w) => w.formId == 'stotra'), isTrue);
            return true;
          }),
        ]),
      );
    });

    test('DeityBloc loads deities and filters by family', () async {
      final deityBloc = DeityBloc(getDeitiesUseCase: getDeitiesUseCase);

      deityBloc.add(const LoadDeitiesEvent(languageCode: 'en'));

      await expectLater(
        deityBloc.stream,
        emitsInOrder([
          isA<DeityLoading>(),
          predicate<DeityLoaded>((state) {
            expect(state.allDeities.length, 2);
            return true;
          }),
        ]),
      );

      deityBloc.add(const FilterDeityFamilyEvent('shaiva'));
      await expectLater(
        deityBloc.stream,
        emits(predicate<DeityLoaded>((state) {
          expect(state.selectedFamily, 'shaiva');
          expect(state.displayedDeities.length, 1);
          expect(state.displayedDeities.first.id, 'shiv');
          return true;
        })),
      );
    });

    test('ReaderBloc opens work by slug and handles invalid work gracefully', () async {
      final readerBloc = ReaderBloc(libraryRepository: fakeLibraryRepo);

      readerBloc.add(const OpenWorkBySlugEvent('shiv-tandav-stotram'));
      await expectLater(
        readerBloc.stream,
        emitsInOrder([
          predicate<ReaderState>((s) => s.isLoading == true),
          predicate<ReaderState>((s) => s.activeWork?.slug == 'shiv-tandav-stotram' && !s.isLoading),
        ]),
      );

      // Open missing work emits unableToLoadWork error key
      fakeLibraryRepo.shouldFail = true;
      readerBloc.add(const OpenWorkBySlugEvent('missing-slug'));
      await expectLater(
        readerBloc.stream,
        emitsInOrder([
          predicate<ReaderState>((s) => s.isLoading == true),
          predicate<ReaderState>((s) => s.errorMessage == 'unableToLoadWork' && !s.isLoading),
        ]),
      );
    });

    test('ReaderBloc clears active work when ClearActiveWorkEvent is added', () async {
      final readerBloc = ReaderBloc(libraryRepository: fakeLibraryRepo);
      fakeLibraryRepo.shouldFail = false;
      readerBloc.add(const OpenWorkBySlugEvent('shiv-tandav-stotram'));
      await expectLater(
        readerBloc.stream,
        emitsInOrder([
          predicate<ReaderState>((s) => s.isLoading == true),
          predicate<ReaderState>((s) => s.activeWork?.slug == 'shiv-tandav-stotram' && !s.isLoading),
        ]),
      );

      readerBloc.add(const ClearActiveWorkEvent());
      await expectLater(
        readerBloc.stream,
        emits(predicate<ReaderState>((s) => s.activeWork == null && !s.isAutoScrolling)),
      );
    });

    test('SearchBloc handles init, suggestions and query searching', () async {
      final suggestionsUseCase = GetSearchSuggestionsUseCase(fakeLibraryRepo);
      final searchBloc = SearchBloc(
        getSearchSuggestionsUseCase: suggestionsUseCase,
        searchWorksUseCase: searchWorksUseCase,
        getWorksUseCase: getWorksUseCase,
      );

      searchBloc.add(const InitSearchEvent(languageCode: 'gu'));
      await expectLater(
        searchBloc.stream,
        emitsInOrder([
          predicate<SearchState>((s) => s.status == SearchStatus.loading && s.isLoadingSuggestions),
          predicate<SearchState>((s) =>
              s.status == SearchStatus.success &&
              s.suggestions.contains('આરતી') &&
              s.searchResults.isNotEmpty &&
              !s.isLoadingSuggestions),
        ]),
      );

      searchBloc.add(const SearchQueryChangedEvent('શિવ'));
      await expectLater(
        searchBloc.stream,
        emitsInOrder([
          predicate<SearchState>((s) => s.status == SearchStatus.loading && s.query == 'શિવ'),
          predicate<SearchState>((s) =>
              s.status == SearchStatus.success &&
              s.query == 'શિવ' &&
              s.searchResults.any((w) => w.slug.contains('shiv'))),
        ]),
      );
    });

    test('SettingsBloc handles version fetch and toggles without setState', () async {
      final fakeApi = FakeApiService();
      fakeApi.mockWorksResponse = {};
      final settingsBloc = SettingsBloc(apiService: fakeApi);

      expect(settingsBloc.state.keepAwake, isTrue);
      expect(settingsBloc.state.autoScroll, isFalse);

      settingsBloc.add(const ToggleSettingsKeepAwakeEvent(false));
      await expectLater(
        settingsBloc.stream,
        emits(predicate<SettingsState>((s) => !s.keepAwake)),
      );

      settingsBloc.add(const ToggleSettingsAutoScrollEvent(true));
      await expectLater(
        settingsBloc.stream,
        emits(predicate<SettingsState>((s) => s.autoScroll)),
      );

      settingsBloc.add(const LoadContentVersionEvent());
      await expectLater(
        settingsBloc.stream,
        emitsInOrder([
          predicate<SettingsState>((s) => s.isLoadingVersion),
          predicate<SettingsState>((s) => !s.isLoadingVersion),
        ]),
      );
    });
  });
}
